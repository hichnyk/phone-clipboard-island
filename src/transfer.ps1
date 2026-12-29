# Передає один файл між телефоном і диском ПК. Працює в окремому потоці, щоб великий файл не зупиняв решту програми
param($Client, $Stream, $Method, $Path, $Headers, $Link, $Folder)
$ErrorActionPreference = 'Stop'
$ascii = [Text.Encoding]::ASCII
$mime = @{ '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.jpeg' = 'image/jpeg'; '.gif' = 'image/gif'; '.heic' = 'image/heic'; '.webp' = 'image/webp' }

function Send-Head($status, $lines) {
    $h = $ascii.GetBytes((@("HTTP/1.1 $status") + $lines + 'X-Content-Type-Options: nosniff' + 'Connection: close') -join "`r`n") + $ascii.GetBytes("`r`n`r`n")
    $Stream.Write($h, 0, $h.Length)
}
function Send-Short($status, $text) {
    $b = [Text.Encoding]::UTF8.GetBytes($text)
    Send-Head $status @('Content-Type: text/plain; charset=utf-8', "Content-Length: $($b.Length)")
    $Stream.Write($b, 0, $b.Length); $Stream.Flush()
}
# Поки файл іде, ПК не має заснути через те, що мишкою ніхто не рухає
$awake = [Diagnostics.Stopwatch]::StartNew()
function Keep-Awake { if ($awake.ElapsedMilliseconds -gt 20000) { $awake.Restart(); try { [void][IslandNative]::SetThreadExecutionState(1) } catch {} } }
function Copy-Bytes($from, $to, [long]$left) {
    $buffer = New-Object byte[] 1048576
    while ($left -gt 0) {
        $n = $from.Read($buffer, 0, [int][Math]::Min([long]$buffer.Length, $left))
        if ($n -le 0) { throw "з'єднання обірвалося" }
        $to.Write($buffer, 0, $n); $left -= $n
        Keep-Awake
    }
}
function Get-SafeName($raw) {
    $name = try { [Uri]::UnescapeDataString([string]$raw) } catch { '' }
    foreach ($c in [IO.Path]::GetInvalidFileNameChars()) { $name = $name.Replace($c, '_') }
    $name = $name.Trim(' ', '.')
    $ext = [IO.Path]::GetExtension($name); if ($ext.Length -gt 20) { $ext = '' }
    $base = $name.Substring(0, $name.Length - $ext.Length).TrimEnd(' ', '.')
    if (-not $base) { $base = 'file' }
    if ("$base$ext" -eq 'desktop.ini') { $base = '_desktop' }     # цей файл міняє вигляд папки у Windows
    if ($base -match '^(con|prn|aux|nul|com\d|lpt\d)(\.|$)') { $base = "_$base" }
    if ($base.Length -gt 120) { $base = $base.Substring(0, 120).TrimEnd(' ', '.') }
    return @($base, $ext)
}

function Receive-File {
    [long]$size = -1
    if (-not [long]::TryParse([string]$Headers['content-length'], [ref]$size) -or $size -lt 0) { Send-Short '411 Length Required' ''; return }
    [void][IO.Directory]::CreateDirectory($Folder)
    if ((New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($Folder))).AvailableFreeSpace - $size -lt 200MB) { Send-Short '507 Insufficient Storage' ''; return }
    $part = Join-Path $Folder "upload-$([Guid]::NewGuid().ToString('N')).part"
    try {
        $out = New-Object IO.FileStream($part, 'CreateNew', 'Write', 'None', 1048576)
        try { Copy-Bytes $Stream $out $size } finally { $out.Dispose() }
        $base, $ext = Get-SafeName $Headers['x-name']
        for ($i = 1; ; $i++) {
            $file = Join-Path $Folder $(if ($i -eq 1) { "$base$ext" } else { "$base ($i)$ext" })
            if ([IO.File]::Exists($file) -or [IO.Directory]::Exists($file)) { continue }
            try { [IO.File]::Move($part, $file); break } catch [IO.IOException] { if (-not [IO.File]::Exists($file)) { throw } }
        }
    } finally { if ([IO.File]::Exists($part)) { [IO.File]::Delete($part) } }
    # Позначка "з іншого пристрою": перед запуском такої програми Windows попередить. Фото, відео й музиці вона не потрібна
    if ($ext -notmatch '^\.(png|jpe?g|gif|heic|heif|webp|bmp|tiff?|mov|mp4|m4v|mp3|m4a|wav|txt)$') {
        try { Set-Content -LiteralPath $file -Stream Zone.Identifier -Value '[ZoneTransfer]', 'ZoneId=3' -Encoding Ascii } catch {}
    }
    $list = $null
    if ($Link.Batches.TryGetValue([string]$Headers['x-batch'], [ref]$list)) { $list.Enqueue($file) }
    Send-Short '200 OK' 'ok'
}

function Send-File($file, $inline) {
    $in = New-Object IO.FileStream($file, 'Open', 'Read', 'ReadWrite', 1048576)
    try {
        $name = [IO.Path]::GetFileName($file); $total = $in.Length
        $tag = '"' + $total.ToString('x') + '-' + [IO.File]::GetLastWriteTimeUtc($file).Ticks.ToString('x') + '"'
        $type = $mime[[IO.Path]::GetExtension($file).ToLower()]
        if (-not $inline -or -not $type) { $inline = $false; $type = 'application/octet-stream' }
        [long]$start = 0; [long]$end = $total - 1; $status = '200 OK'
        $extra = @("Content-Type: $type", "Content-Disposition: $(if ($inline) { 'inline' } else { 'attachment' }); filename*=UTF-8''$([Uri]::EscapeDataString($name))", 'Accept-Ranges: bytes', "ETag: $tag", 'Cache-Control: private, no-cache')
        # Телефон може продовжити обірване завантаження з того самого місця
        $m = [regex]::Match([string]$Headers['range'], '^bytes=(\d{1,18})-(\d{0,18})$')
        if ($m.Success -and (-not $Headers['if-range'] -or $Headers['if-range'] -eq $tag)) {
            $start = [long]$m.Groups[1].Value
            if ($m.Groups[2].Value) { $end = [Math]::Min($end, [long]$m.Groups[2].Value) }
            if ($start -gt $end) { Send-Head '416 Range Not Satisfiable' @("Content-Range: bytes */$total", 'Content-Length: 0'); return }
            $status = '206 Partial Content'; $extra += "Content-Range: bytes $start-$end/$total"
        }
        Send-Head $status ($extra + "Content-Length: $($end - $start + 1)")
        if ($Method -eq 'HEAD') { return }
        [void]$in.Seek($start, 'Begin')
        Copy-Bytes $in $Stream ($end - $start + 1)
        $Stream.Flush()
        if (-not $inline -and $end -eq $total - 1) { $Link.Queue.Enqueue(@{ Head = 'sent'; Sub = $name; Color = '#FF2DA44E'; Glyph = 0xE73E }) }
    } finally { $in.Dispose() }
}

function Send-Small($file) {
    Add-Type -AssemblyName System.Drawing
    $img = [Drawing.Image]::FromFile($file)
    try {
        $k = [Math]::Min(1.0, 160 / [Math]::Min($img.Width, $img.Height))
        if ($img.PropertyIdList -contains 274) { $turn = @{ 3 = 'Rotate180FlipNone'; 6 = 'Rotate90FlipNone'; 8 = 'Rotate270FlipNone' }[[int]$img.GetPropertyItem(274).Value[0]] }
        $small = New-Object Drawing.Bitmap($img, [int][Math]::Max(1.0, $img.Width * $k), [int][Math]::Max(1.0, $img.Height * $k))
        if ($turn) { $small.RotateFlip($turn) }
        $ms = New-Object IO.MemoryStream; $small.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $small.Dispose()
    } finally { $img.Dispose() }
    Send-Head '200 OK' @('Content-Type: image/png', "Content-Length: $($ms.Length)", 'Cache-Control: private, max-age=3600')
    $ms.WriteTo($Stream); $Stream.Flush()
}

# ZIP складається в тимчасовому файлі, який Windows сама видалить після закриття. Фото й відео вже стиснуті, тому кладемо їх як є
function Send-Zip($files) {
    Add-Type -AssemblyName System.IO.Compression
    $temp = New-Object IO.FileStream((Join-Path ([IO.Path]::GetTempPath()) "phone-clipboard-$([Guid]::NewGuid().ToString('N')).zip"), [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None, 1048576, [IO.FileOptions]::DeleteOnClose)
    try {
    $zip = New-Object IO.Compression.ZipArchive($temp, 'Create', $true, [Text.Encoding]::UTF8)
    $used = New-Object 'Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($file in $files) {
        $base = [IO.Path]::GetFileNameWithoutExtension($file); $ext = [IO.Path]::GetExtension($file); $name = "$base$ext"
        for ($i = 2; -not $used.Add($name); $i++) { $name = "$base ($i)$ext" }
        $in = New-Object IO.FileStream($file, 'Open', 'Read', 'ReadWrite', 1048576)
        try {
            $entry = $zip.CreateEntry($name, 'NoCompression'); $entry.LastWriteTime = [IO.File]::GetLastWriteTime($file)
            $out = $entry.Open()
            try { Copy-Bytes $in $out $in.Length } finally { $out.Dispose() }
        } finally { $in.Dispose() }
    }
    $zip.Dispose()
    Send-Head '200 OK' @('Content-Type: application/zip', "Content-Disposition: attachment; filename=`"PC $(Get-Date -Format 'yyyy-MM-dd HH-mm').zip`"", "Content-Length: $($temp.Length)")
    $temp.Position = 0; Copy-Bytes $temp $Stream $temp.Length; $Stream.Flush()
    } finally { $temp.Dispose() }
    $Link.Queue.Enqueue(@{ Head = 'sent'; Sub = "ZIP  ·  $($files.Count)"; Color = '#FF2DA44E'; Glyph = 0xE73E })
}

try {
    $Client.ReceiveTimeout = 60000; $Client.SendTimeout = 60000
    if ($Path -eq '/up') { Receive-File; return }
    $kind, $id = $Path.Split('/')[1, 2]
    $what = $Link.Shared[$id]
    if (-not $what -or ($what -is [string] -and -not [IO.File]::Exists($what))) { Send-Short '404 Not Found' '404'; return }
    switch ($kind) {
        'd' { Send-File $what $false }
        'v' { Send-File $what $true }
        't' { try { Send-Small $what } catch { Send-Short '404 Not Found' '' } }
        'z' { Send-Zip $what }
    }
}
catch { $Link.Notes.Enqueue("файл: $($_.Exception.Message)") }
finally { $Client.Close() }
