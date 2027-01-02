# Приймає і віддає текст буфера обміну в домашній мережі (для "Команд" на iPhone/iPad)
# Вікна з текстом немає: усе видно в самій програмі, а журнал лежить у log.txt
param([switch]$Quiet, [int]$After)
$ErrorActionPreference = 'Stop'
$port = 8765
$maxSize = 40MB
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$keyFile = Join-Path $dir 'key.txt'
$utf8 = New-Object System.Text.UTF8Encoding($false)

$isNew = -not (Test-Path $keyFile)
if ($isNew) {
    $abc = 'abcdefghjkmnpqrstuvwxyz23456789'
    $bytes = New-Object byte[] 12
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $new = -join ($bytes | ForEach-Object { $abc[$_ % $abc.Length] })
    [IO.File]::WriteAllText($keyFile, $new)
}
$key = [IO.File]::ReadAllText($keyFile).Trim()

$logFile = Join-Path $dir 'log.txt'
function Write-Log($text) {
    try {
        if ([IO.File]::Exists($logFile) -and (New-Object IO.FileInfo $logFile).Length -gt 200KB) { [IO.File]::Copy($logFile, (Join-Path $dir 'log.old.txt'), $true); [IO.File]::Delete($logFile) }
        [IO.File]::AppendAllText($logFile, "$(Get-Date -Format 'dd.MM HH:mm:ss')  $text`r`n")
    } catch {}
}
. ([ScriptBlock]::Create([IO.File]::ReadAllText((Join-Path $dir 'strings.ps1'))))
function T($key) {
    $lang = $defaultLang
    try { $lang = [string]([IO.File]::ReadAllText((Join-Path $dir 'settings.json')) | ConvertFrom-Json).Lang } catch {}
    return Get-Text $key $lang
}

# Після зависання програма запускає себе знову: чекаємо, поки попередня копія зникне
if ($After) { try { Wait-Process -Id $After -Timeout 20 -ErrorAction Stop } catch {} }

# Програма має бути одна. Якщо вона вже працює, просимо її показати вікно
$first = $false
# Сигнал "покажи вікно" спільний для всіх копій, навіть якщо вони лежать у різних папках
$show = New-Object Threading.EventWaitHandle($false, 'AutoReset', 'Local\PhoneClipboard.Show')
$mutex = New-Object Threading.Mutex($true, 'Local\PhoneClipboard', [ref]$first)
if (-not $first) {
    if (-not $Quiet) { [void]$show.Set() }
    exit
}
function Send-Reply($stream, $status, $text) {
    Send-Bytes $stream $status 'text/plain; charset=utf-8' $utf8.GetBytes([string]$text)
}

function Send-Bytes($stream, $status, $type, [byte[]]$body) {
    $head = "HTTP/1.1 $status`r`nContent-Type: $type`r`nContent-Length: $($body.Length)`r`nX-Content-Type-Options: nosniff`r`nX-Frame-Options: DENY`r`nConnection: close`r`n`r`n"
    $h = [Text.Encoding]::ASCII.GetBytes($head)
    $stream.Write($h, 0, $h.Length)
    $stream.Write($body, 0, $body.Length)
    $stream.Flush()
}

Add-Type -AssemblyName System.Windows.Forms, System.Drawing, PresentationCore, WindowsBase
# iPad надсилає текст з оформленням як RTF: лишаємо тільки сам текст
function ConvertTo-PlainText($text) {
    if (-not $text.StartsWith('{\rtf')) { return $text }
    $box = New-Object System.Windows.Forms.RichTextBox
    try { $box.Rtf = $text; return ($box.Text -replace "`r?`n", "`r`n") }
    catch { return $text }
    finally { $box.Dispose() }
}
# Визначає тип фото за першими байтами; порожньо, якщо це не фото
function Get-ImageKind([byte[]]$d) {
    if ($d.Length -lt 12) { return '' }
    $hex = [BitConverter]::ToString($d, 0, 12) -replace '-'
    if ($hex.StartsWith('89504E47')) { return 'png' }
    if ($hex.StartsWith('FFD8FF')) { return 'jpeg' }
    if ($hex.StartsWith('47494638')) { return 'gif' }
    if ($hex.StartsWith('49492A00') -or $hex.StartsWith('4D4D002A')) { return 'tiff' }
    if ($hex.StartsWith('52494646') -and $hex.EndsWith('57454250')) { return 'webp' }
    if ($hex.Substring(8, 8) -eq '66747970') { return 'heic' }
    return ''
}

function Set-ClipboardImage([byte[]]$data, $kind) {
    $ms = New-Object IO.MemoryStream(, $data)
    if ($kind -in 'heic', 'webp') {
        # Ці формати читає сама Windows, якщо в ній є потрібний кодек
        $frame = [Windows.Media.Imaging.BitmapDecoder]::Create($ms, 'PreservePixelFormat', 'OnLoad').Frames[0]
        $enc = New-Object Windows.Media.Imaging.BmpBitmapEncoder
        $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($frame))
        $ms = New-Object IO.MemoryStream
        $enc.Save($ms); $ms.Position = 0
    }
    $img = [Drawing.Image]::FromStream($ms)
    try {
        # Фото з телефона часто лежить боком, а правильний поворот записаний окремо
        if ($img.PropertyIdList -contains 274) {
            $turn = @{ 2 = 'RotateNoneFlipX'; 3 = 'Rotate180FlipNone'; 4 = 'Rotate180FlipX'; 5 = 'Rotate90FlipX'; 6 = 'Rotate90FlipNone'; 7 = 'Rotate270FlipX'; 8 = 'Rotate270FlipNone' }[[int]$img.GetPropertyItem(274).Value[0]]
            if ($turn) { $img.RotateFlip($turn) }
        }
        $flat = New-Object Drawing.Bitmap($img.Width, $img.Height, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $g = [Drawing.Graphics]::FromImage($flat)
        $g.Clear([Drawing.Color]::White)
        $g.DrawImage($img, 0, 0, $img.Width, $img.Height)
        $g.Dispose()
        $obj = New-Object Windows.Forms.DataObject
        $obj.SetData([Windows.Forms.DataFormats]::Bitmap, $true, $flat)
        if ($kind -eq 'png') { $obj.SetData('PNG', $false, (New-Object IO.MemoryStream(, $data))) }
        [Windows.Forms.Clipboard]::SetDataObject($obj, $true, 10, 100)
        # Маленька копія для "чолки"
        $k = [Math]::Min(1.0, 260 / [Math]::Min($img.Width, $img.Height))
        $small = New-Object Drawing.Bitmap($flat, [Math]::Max(1, [int]($img.Width * $k)), [Math]::Max(1, [int]($img.Height * $k)))
        $tms = New-Object IO.MemoryStream
        $small.Save($tms, [Drawing.Imaging.ImageFormat]::Png)
        $small.Dispose(); $flat.Dispose()
        return @{ Size = "$($img.Width)x$($img.Height)"; Thumb = $tms.ToArray() }
    }
    finally { $img.Dispose() }
}

# Повертає фото з буфера ПК (або скопійований файл фото), якщо воно там є
function Get-ClipboardImage {
    $types = @{ '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.jpeg' = 'image/jpeg'; '.gif' = 'image/gif'; '.heic' = 'image/heic'; '.webp' = 'image/webp' }
    if ([Windows.Forms.Clipboard]::ContainsText()) { return $null }
    if ([Windows.Forms.Clipboard]::ContainsFileDropList()) {
        $file = @([Windows.Forms.Clipboard]::GetFileDropList())[0]
        $type = $types[[IO.Path]::GetExtension($file).ToLower()]
        if ($type -and (Get-Item -LiteralPath $file).Length -le $maxSize) { return @{ Type = $type; Data = [IO.File]::ReadAllBytes($file) } }
        return $null
    }
    if (-not [Windows.Forms.Clipboard]::ContainsImage()) { return $null }
    $img = [Windows.Forms.Clipboard]::GetImage()
    if (-not $img) { return $null }
    $ms = New-Object IO.MemoryStream
    $img.Save($ms, [Drawing.Imaging.ImageFormat]::Png)
    $img.Dispose()
    return @{ Type = 'image/png'; Data = $ms.ToArray() }
}

function Save-Photo([byte[]]$data, $kind) {
    $folder = Get-PhotoFolder
    if (-not (Test-Path $folder)) { [void](New-Item -ItemType Directory $folder) }
    $ext = if ($kind -eq 'jpeg') { 'jpg' } else { $kind }
    $file = Join-Path $folder "$(Get-Date -Format 'yyyy-MM-dd HH-mm-ss-fff').$ext"
    [IO.File]::WriteAllBytes($file, $data)
    return $file
}

function Get-HomeAddress {
    @([System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() |
        Where-Object { $_.OperationalStatus -eq 'Up' -and $_.GetIPProperties().GatewayAddresses.Count -gt 0 } |
        ForEach-Object { $_.GetIPProperties().UnicastAddresses } |
        Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' } |
        ForEach-Object { $_.Address.ToString() })
}

# Поки людина не дозволила доступ у програмі, нічого не слухаємо: інакше Windows показала б своє вікно
# і дала б дозвіл усьому PowerShell, а нам потрібен лише один порт
function Test-Allowed { netsh advfirewall firewall show rule name="PhoneClipboard 8765" | Out-Null; return $LASTEXITCODE -eq 0 }
$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Any, $port)
function Start-Listening {
    try { $listener.Start() } catch {
        Write-Log "не запустилася: порт $port зайнятий"
        if (-not $Quiet) { [void][Windows.Forms.MessageBox]::Show((T 'e_port'), (T 'app'), 'OK', 'Warning') }
        [Environment]::Exit(1)
    }
}
$allowed = Test-Allowed
if ($allowed) { Start-Listening }

# Спільне з вікном і "чолкою", які живуть в окремому потоці. Якщо вони не запустяться, передача все одно працює
$link = [hashtable]::Synchronized(@{ Queue = (New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'); Exit = $false; Open = -not $Quiet; Error = $null; Port = $port; Key = $key; Ips = (Get-HomeAddress); Last = $null; First = $isNew; Allowed = $allowed; Show = $show; Shared = [hashtable]::Synchronized(@{})
    # Beat рухає основна черга, Pulse рухає потік із сигналами: так вони бачать, чи живий сусід
    Beat = 0; Pulse = 0; Step = 'запуск'; HelloStep = ''; Hello = 0; Reopen = $false; Work = $null; Near = (New-Object 'System.Collections.Concurrent.ConcurrentDictionary[string,bool]')
    Notes = (New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'); Batches = (New-Object 'System.Collections.Concurrent.ConcurrentDictionary[string,System.Collections.Concurrent.ConcurrentQueue[string]]') })
. ([ScriptBlock]::Create([IO.File]::ReadAllText((Join-Path $dir 'files.ps1'))))
$link.Work = [Collections.ArrayList]::Synchronized($work); $work = $link.Work
$space = [RunspaceFactory]::CreateRunspace()
$space.ApartmentState = 'STA'; $space.ThreadOptions = 'ReuseThread'; $space.Open()
$island = [PowerShell]::Create(); $island.Runspace = $space
[void]$island.AddScript([IO.File]::ReadAllText((Join-Path $dir 'island.ps1'))).AddArgument($link).AddArgument($dir)
[void]$island.BeginInvoke()

function Show-Notice($title, $text, $subKey, $color, $glyph, $thumb, $file) {
    $line = ([string]$text -replace '\s+', ' ').Trim()
    if ($line.Length -gt 160) { $line = $line.Substring(0, 160) + '…' }
    $link.Queue.Enqueue(@{ Head = $title; Sub = $line; SubKey = $subKey; Color = $color; Glyph = $glyph; Thumb = $thumb; File = $file })
}
function Test-LocalAddress($ip) {
    if ($ip.IsIPv4MappedToIPv6) { $ip = $ip.MapToIPv4() }
    return $ip.ToString() -match '^(127\.|10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.|169\.254\.)'
}

Write-Log "версія 17 запущена$(if ($After) { ' після зависання' }), адреса: $($link.Ips -join ', ')"

# Wi-Fi-карта ПК часом не чує загальних запитів "де цей ПК?", і телефон не може його знайти.
# Тому ПК сам нагадує про себе. Це робить hello.ps1 в окремому потоці, а тут лише стежимо, чи він живий
$helloCode = [IO.File]::ReadAllText((Join-Path $dir 'hello.ps1'))
$hello = $null; $pulse = -1; $quietFor = 0; $clockMain = [Diagnostics.Stopwatch]::StartNew(); $lastMain = 0
function Start-Hello {
    $link.Hello++
    $s = [RunspaceFactory]::CreateRunspace(); $s.ApartmentState = 'STA'; $s.ThreadOptions = 'ReuseThread'; $s.Open()
    $script:hello = [PowerShell]::Create(); $hello.Runspace = $s
    [void]$hello.AddScript($helloCode).AddArgument($link).AddArgument($dir).AddArgument($link.Hello).AddArgument($port)
    [void]$hello.BeginInvoke()
    $script:quietFor = 0
}
function Watch-Hello {
    $now = $clockMain.Elapsed.TotalSeconds; $step = [Math]::Min(5.0, $now - $lastMain); $script:lastMain = $now
    if ($link.Pulse -ne $pulse) { $script:pulse = $link.Pulse; $script:quietFor = 0; return }
    $script:quietFor += $step
    if ($quietFor -gt 60) {
        $why = $hello.InvocationStateInfo.Reason
        Write-Log "сигнали зупинилися на кроці '$($link.HelloStep)', запускаю знову$(if ($why) { ': ' + $why.Message })"
        Start-Hello
    }
}
# Закриваємо й відкриваємо порт, якщо він перестав приймати
function Reset-Listener($why) {
    Write-Log "порт перестав приймати, відкриваю знову ($why)"
    try { $listener.Stop() } catch {}
    try { $script:listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Any, $port); $listener.Start() } catch { Write-Log "порт не відкрився: $($_.Exception.Message)"; Start-Sleep -Seconds 2 }
}
while (-not $link.Allowed -and -not $link.Exit) {
    if (Test-Allowed) { Start-Listening; $link.Allowed = $true; Write-Log 'доступ дозволено' } else { Start-Sleep -Milliseconds 1200 }
    if ($link.Error) { Write-Log "помилка, $($link.Error)"; $link.Error = $null }
}
$sick = $false
Start-Hello
while (-not $link.Exit) {
    $link.Beat++; $link.Step = 'очікування'
    if ($link.Reopen) { $link.Reopen = $false; Reset-Listener 'не відповідає сам собі' }
    try { $waiting = $listener.Pending() } catch { Reset-Listener $_.Exception.Message; continue }
    Watch-Hello
    if (-not $waiting) {
        if ($link.Error) { Write-Log "помилка, $($link.Error)"; $link.Error = $null }
        if (-not $sick -and "$($island.InvocationStateInfo.State)" -eq 'Failed') { $sick = $true; Write-Log "вікно не запустилося: $($island.InvocationStateInfo.Reason.Message)" }
        if ($work.Count -or -not $link.Notes.IsEmpty) { Clear-Work }
        Start-Sleep -Milliseconds 150
        continue
    }
    $client = $null
    try {
        $link.Step = 'підключення'
        $client = $listener.AcceptTcpClient()
        # Хто мовчить або шле запит по літері, не повинен тримати всю програму
        $client.ReceiveTimeout = 2000
        $clock = [Diagnostics.Stopwatch]::StartNew()
        $client.SendTimeout = 15000
        $from = $client.Client.RemoteEndPoint.Address
        if (-not (Test-LocalAddress $from)) { Write-Log "відхилено: $from не з домашньої мережі"; continue }
        $own = [Net.IPAddress]::IsLoopback($from) -or "$from" -in $link.Ips
        if (-not $own) { $link.Near["$from"] = $true }
        if (-not $own) { $link.Last = "$(Get-Date -Format 'HH:mm')  ·  $from" }
        $stream = $client.GetStream()

        $head = New-Object System.Text.StringBuilder
        while (-not $head.ToString().EndsWith("`r`n`r`n")) {
            $b = $stream.ReadByte()
            if ($b -lt 0 -or $head.Length -gt 16384 -or $clock.ElapsedMilliseconds -gt 4000) { throw "bad request" }
            [void]$head.Append([char]$b)
        }
        $client.ReceiveTimeout = 10000
        $lines = $head.ToString() -split "`r`n"
        $method, $path = ($lines[0] -split ' ')[0, 1]
        $headers = @{}
        foreach ($l in $lines[1..($lines.Length - 1)]) {
            $i = $l.IndexOf(':')
            if ($i -gt 0) { $headers[$l.Substring(0, $i).Trim().ToLower()] = $l.Substring($i + 1).Trim() }
        }

        # Програма перевіряє сама себе: чи порт приймає
        if ($path -eq '/self' -and [Net.IPAddress]::IsLoopback($from)) { Send-Reply $stream '200 OK' 'ok'; continue }
        $link.Step = "$method $($path -replace '^(/[a-z]+)/.*', '$1')"
        Write-Log "підключення з $from  $method $($path -replace '^(/[a-z]+)/.*', '$1')"
        if ($method -eq 'GET' -and $path -eq '/') { Send-Reply $stream '200 OK' (T 'r_ok'); continue }
        if ($method -eq 'GET' -and $path -eq '/files') { Send-Bytes $stream '200 OK' 'text/html; charset=utf-8' $utf8.GetBytes((Get-FilesPage)); continue }
        if ($method -eq 'GET' -and $path -eq '/icon.png') { Send-Bytes $stream '200 OK' 'image/png' (Get-IconPng); continue }
        # Ці адреси випадкові, їх знає лише той, хто вже показав ключ
        if ($method -in 'GET', 'HEAD' -and $path -match '^/[dvtz]/[0-9a-f]{24}(/|$)') { Start-Transfer $client $stream $method $path $headers; $client = $null; continue }
        if ($headers['x-key'] -cne $key) { Write-Log 'неправильний ключ'; Send-Reply $stream '403 Forbidden' (T 'r_key'); continue }

        if ($method -eq 'POST' -and $path -eq '/set') {
            $len = [int]$headers['content-length']
            if ($len -le 0 -or $len -gt $maxSize) { Send-Reply $stream '400 Bad Request' (T 'r_size'); continue }
            $data = New-Object byte[] $len
            $read = 0
            while ($read -lt $len) {
                $n = $stream.Read($data, $read, $len - $read)
                if ($n -le 0) { throw "connection closed" }
                $read += $n; $link.Beat++
            }
            $kind = Get-ImageKind $data
            if ($kind) {
                try { $photo = Set-ClipboardImage $data $kind }
                catch {
                    Write-Log "Фото $kind не відкрилося: $($_.Exception.Message)"
                    Send-Reply $stream '415 Unsupported Media Type' "$(T 'r_bad') ($kind)"
                    continue
                }
                Send-Reply $stream '200 OK' (T 'r_photo')
                Write-Log "отримано фото $kind $($photo.Size)"
                $file = $null
                try { $file = Save-Photo $data $kind } catch { Write-Log "Фото не збереглося: $($_.Exception.Message)" }
                $hint = if ($file) { 'open' } else { 'paste' }
                Show-Notice 'photo_in' '' $hint '#FF1F6FEB' 0xEB9F $photo.Thumb $file
            }
            elseif ([Array]::IndexOf($data, [byte]0) -ge 0) { Send-Reply $stream '415 Unsupported Media Type' (T 'r_only') }
            else {
                $text = ConvertTo-PlainText $utf8.GetString($data)
                Set-Clipboard -Value $text
                Send-Reply $stream '200 OK' (T 'r_text')
                Write-Log "отримано текст"
                Show-Notice 'text_in' $text $null '#FF1F6FEB' 0xE8C8
            }
        }
        elseif ($method -eq 'GET' -and $path -eq '/get') {
            $pic = Get-ClipboardImage
            if ($pic) {
                Send-Bytes $stream '200 OK' $pic.Type $pic.Data
                Show-Notice 'sent' '' 'photo' '#FF2DA44E' 0xE73E
            }
            else {
                $text = Get-Clipboard -Raw
                Send-Reply $stream '200 OK' $text
                if ($text) { Show-Notice 'sent' $text $null '#FF2DA44E' 0xE73E }
            }
            Write-Log "віддано на телефон"
        }
        elseif ($method -eq 'GET' -and $path -eq '/list') { Send-Bytes $stream '200 OK' 'application/json; charset=utf-8' $utf8.GetBytes((Get-SharedList)) }
        elseif ($method -eq 'POST' -and $path -eq '/begin') { $id = New-Token; $link.Batches[$id] = New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'; Send-Reply $stream '200 OK' $id }
        elseif ($method -eq 'POST' -and $path -eq '/up') { Start-Transfer $client $stream $method $path $headers; $client = $null }
        elseif ($method -eq 'POST' -and $path -eq '/done') { Complete-Batch $headers['x-batch']; Send-Reply $stream '200 OK' 'ok' }
        else { Send-Reply $stream '404 Not Found' (T 'r_path') }
    }
    catch { Write-Log "Помилка: $($_.Exception.Message)" }
    finally { if ($client) { $client.Close() } }
}
$listener.Stop()
Write-Log 'програму закрито'
[Environment]::Exit(0)
