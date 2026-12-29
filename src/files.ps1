# Сторінка "Файли": великі файли й багато фото одразу. Самі файли передає transfer.ps1 в окремих потоках
$pool = [RunspaceFactory]::CreateRunspacePool(1, 8); $pool.Open()
$transfer = [IO.File]::ReadAllText((Join-Path $dir 'transfer.ps1'))
$work = New-Object Collections.ArrayList
# Недокачане з минулого разу вже нікому не потрібне
if ([IO.Directory]::Exists((Get-PhotoFolder))) { foreach ($f in [IO.Directory]::GetFiles((Get-PhotoFolder), 'upload-*.part')) { try { [IO.File]::Delete($f) } catch {} } }

function New-Token {
    $b = New-Object byte[] 12
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create(); $rng.GetBytes($b); $rng.Dispose()
    return [BitConverter]::ToString($b).Replace('-', '').ToLower()
}
function Start-Transfer($client, $stream, $method, $path, $headers) {
    $ps = [PowerShell]::Create(); $ps.RunspacePool = $pool
    [void]$ps.AddScript($transfer)
    foreach ($a in $client, $stream, $method, $path, $headers, $link, (Get-PhotoFolder)) { [void]$ps.AddArgument($a) }
    [void]$work.Add(@{ Shell = $ps; Wait = $ps.BeginInvoke() })
}
function Clear-Work {
    foreach ($w in @($work | Where-Object { $_.Wait.IsCompleted })) { $w.Shell.Dispose(); $work.Remove($w) }
    $n = $null; while ($link.Notes.TryDequeue([ref]$n)) { Write-Log $n }
}
function Get-FilesPage {
    $lang = ''
    try { $lang = [string]([IO.File]::ReadAllText((Join-Path $dir 'settings.json')) | ConvertFrom-Json).Lang } catch {}
    if ($langs -notcontains $lang) { $lang = $defaultLang }
    $t = @{}; foreach ($k in $strings.Keys) { if ($k -like 'f_*' -or $k -in 'units', 'r_key') { $t[$k] = Get-Text $k $lang } }
    return [IO.File]::ReadAllText((Join-Path $dir 'files.html')).Replace('{{lang}}', $lang).Replace('{{texts}}', ($t | ConvertTo-Json -Compress))
}
function Get-IconPng {
    if (-not $script:iconPng) {
        $all = [Windows.Media.Imaging.BitmapDecoder]::Create((New-Object IO.MemoryStream(, [IO.File]::ReadAllBytes((Join-Path $dir 'icon.ico')))), 'None', 'OnLoad')
        $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder; $enc.Frames.Add(($all.Frames | Sort-Object PixelWidth | Select-Object -Last 1))
        $ms = New-Object IO.MemoryStream; $enc.Save($ms); $script:iconPng = $ms.ToArray()
    }
    return , $script:iconPng
}
# Файли, які людина скопіювала на ПК (Ctrl+C). З папки беремо все, що в ній є. Кожен файл дістає випадкову адресу
function Get-SharedList {
    $files = New-Object 'Collections.Generic.List[string]'
    if ([Windows.Forms.Clipboard]::ContainsFileDropList()) {
        foreach ($p in [Windows.Forms.Clipboard]::GetFileDropList()) {
            if ([IO.File]::Exists($p)) { $files.Add($p) }
            elseif ([IO.Directory]::Exists($p)) { try { foreach ($f in [IO.Directory]::EnumerateFiles($p, '*', 'AllDirectories')) { if ($files.Count -ge 500) { break }; $files.Add($f) } } catch {} }
        }
    }
    $known = @{}
    foreach ($k in @($link.Shared.Keys)) { if ($link.Shared[$k] -is [string]) { $known[$link.Shared[$k]] = $k } }
    $rows = @(foreach ($f in $files) {
        if (-not $known[$f]) { $known[$f] = New-Token; $link.Shared[$known[$f]] = $f }
        @{ id = $known[$f]; name = [IO.Path]::GetFileName($f); size = (New-Object IO.FileInfo $f).Length; photo = ([IO.Path]::GetExtension($f) -in '.png', '.jpg', '.jpeg', '.gif', '.heic', '.webp') }
    })
    $zip = ''
    # Більше 2 ГБ в архів не пакуємо: довго чекати, поки він складеться. Такі файли завантажують окремо
    if ($files.Count -gt 1 -and ($rows | ForEach-Object { $_.size } | Measure-Object -Sum).Sum -le 2GB) { $zip = New-Token; $link.Shared[$zip] = $files.ToArray() }
    $free = (New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($dir))).AvailableFreeSpace
    return ConvertTo-Json -Compress -Depth 4 @{ files = $rows; zip = $zip; free = $free }
}
function Get-Thumb($file) {
    try {
        $b = New-Object Windows.Media.Imaging.BitmapImage; $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.DecodePixelWidth = 260; $b.UriSource = New-Object Uri $file; $b.EndInit()
        $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder; $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($b))
        $ms = New-Object IO.MemoryStream; $enc.Save($ms); return , $ms.ToArray()
    } catch { return $null }
}
# Усе надіслане за раз кладемо в буфер, щоб на ПК можна було вставити файли через Ctrl+V
function Complete-Batch($id) {
    $list = $null
    if (-not $link.Batches.TryRemove([string]$id, [ref]$list) -or -not $list.Count) { return }
    $files = $list.ToArray()
    $drop = New-Object Collections.Specialized.StringCollection; $drop.AddRange($files)
    $obj = New-Object Windows.Forms.DataObject; $obj.SetFileDropList($drop)
    try { [Windows.Forms.Clipboard]::SetDataObject($obj, $true, 10, 100) } catch { Write-Log 'буфер зайнятий, файли лежать у папці' }
    Write-Log "отримано файлів: $($files.Count)"
    $thumb = if ($files.Count -eq 1 -and [IO.Path]::GetExtension($files[0]) -in '.png', '.jpg', '.jpeg', '.gif') { Get-Thumb $files[0] }
    if ($thumb) { Show-Notice 'photo_in' '' 'open' '#FF1F6FEB' 0xEB9F $thumb $files[0]; return }
    # Клацання відкриває папку, а не сам файл: невідомі файли не повинні запускатися одним дотиком
    $names = ($files | ForEach-Object { [IO.Path]::GetFileName($_) }) -join ', '
    Show-Notice 'files_in' "$($files.Count)  ·  $names" $null '#FF1F6FEB' 0xE8B7 $null (Get-PhotoFolder)
}
