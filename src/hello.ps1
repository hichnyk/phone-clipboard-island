# Нагадує телефонам, де ПК у мережі, і стежить, щоб програма не зависла. Працює в окремому потоці:
# якщо основна черга на чомусь стоїть, сигнали йдуть далі, а якщо стане цей потік, основна черга запустить новий.
param($Link, $Dir, $Id, $Port)
$ErrorActionPreference = 'Stop'
$checkEvery = 60       # с, як часто пробувати підключитися до самих себе
$stallNote = 45        # с без руху в основній черзі, після яких пишемо в журнал
$stallRestart = 120    # с без руху, після яких програма перезапускає себе

function Note($text) { $Link.Notes.Enqueue($text) }
# Коли основна черга стоїть, записати за нас нікому
function Write-Direct($text) { try { [IO.File]::AppendAllText((Join-Path $Dir 'log.txt'), "$(Get-Date -Format 'dd.MM HH:mm:ss')  $text`r`n") } catch {} }

if (-not ('PhoneArp' -as [type])) {
    Add-Type -TypeDefinition @'
using System; using System.Net; using System.Runtime.InteropServices; using System.Threading;
public static class PhoneArp {
    [DllImport("iphlpapi.dll")] static extern int SendARP(int to, int from, byte[] mac, ref int len);
    // Такий запит несе адресу ПК, тож телефон її запам'ятовує. Відповіді не чекаємо
    public static void Tell(string ip) {
        int to = BitConverter.ToInt32(IPAddress.Parse(ip).GetAddressBytes(), 0);
        ThreadPool.QueueUserWorkItem(delegate { try { byte[] mac = new byte[6]; int len = 6; SendARP(to, 0, mac, ref len); } catch { } });
    }
}
'@
}

function Get-HomeAddress {
    @([Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() |
        Where-Object { $_.OperationalStatus -eq 'Up' -and $_.GetIPProperties().GatewayAddresses.Count -gt 0 } |
        ForEach-Object { $_.GetIPProperties().UnicastAddresses } |
        Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' } |
        ForEach-Object { $_.Address.ToString() })
}
# У публічній мережі (кафе, готель) чужі пристрої не шукаємо, лише в тій, яку Windows вважає приватною
function Get-PrivateAddress {
    try {
        $index = @(Get-NetConnectionProfile -ErrorAction Stop | Where-Object { "$($_.NetworkCategory)" -ne 'Public' } | ForEach-Object { $_.InterfaceIndex })
        if ($index.Count) { return @(Get-NetIPAddress -AddressFamily IPv4 -InterfaceIndex $index -ErrorAction Stop | ForEach-Object { $_.IPAddress }) }
    } catch {}
    return @()
}

$calls = New-Object Collections.ArrayList
$seen = @{}      # адреса -> коли пристрій востаннє відповів
$away = @{}      # пристрої, які давно мовчать
$sent = 0; $back = 0
function Send-Ping($to) {
    foreach ($a in $to) {
        $p = New-Object Net.NetworkInformation.Ping
        try { [void]$calls.Add([pscustomobject]@{ To = $a; Ping = $p; Task = $p.SendPingAsync($a, 1500); Born = $clock.Elapsed.TotalSeconds }); $script:sent++ } catch { $p.Dispose() }
    }
}
function Receive-Ping {
    $now = $clock.Elapsed.TotalSeconds; $lost = 0
    foreach ($c in @($calls)) {
        if ($c.Task.IsCompleted) {
            if ("$($c.Task.Status)" -eq 'RanToCompletion' -and "$($c.Task.Result.Status)" -eq 'Success') {
                $script:back++
                if ($away[$c.To]) { Note "пристрій $($c.To) знову відповідає, мовчав $([int](($now - $seen[$c.To]) / 60)) хв"; $away.Remove($c.To) }
                $seen[$c.To] = $now
                [void]$Link.Near.TryAdd($c.To, $false)
            }
            $c.Ping.Dispose(); $calls.Remove($c)
        }
        # Сигнал, який не завершився, не повинен зупиняти наступні
        elseif ($now - $c.Born -gt 15) { $lost++; $calls.Remove($c) }
    }
    if ($lost) { Note "сигнали зависли й пропущені: $lost" }
    # У журнал пишемо лише про ті пристрої, які самі підключалися
    foreach ($a in @($Link.Near.Keys)) {
        if (-not $Link.Near[$a]) { continue }
        if (-not $seen.ContainsKey($a)) { $seen[$a] = $now }
        elseif (-not $away[$a] -and $now - $seen[$a] -gt 300) { $away[$a] = $true; Note "пристрій $a не відповідає 5 хв (спить або не в мережі)" }
    }
}

# Підключаємося до себе самих: так видно, чи порт справді приймає
function Test-Door {
    $c = New-Object Net.Sockets.TcpClient
    try {
        if (-not $c.ConnectAsync('127.0.0.1', $Port).Wait(3000)) { return $false }
        $c.ReceiveTimeout = 5000
        $s = $c.GetStream(); $b = [Text.Encoding]::ASCII.GetBytes("GET /self HTTP/1.1`r`n`r`n"); $s.Write($b, 0, $b.Length)
        # Дочитуємо до кінця, інакше основна черга запише в журнал обірване з'єднання
        $first = $s.ReadByte(); while ($s.ReadByte() -ge 0) {}
        return $first -eq 72
    } catch { return $false } finally { $c.Close() }
}

function Restart-App {
    Write-Direct "програма зависла на кроці '$($Link.Step)', перезапускаю її"
    $i = New-Object Diagnostics.ProcessStartInfo (Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe')
    $i.Arguments = "-NoProfile -ExecutionPolicy Bypass -STA -File `"$(Join-Path $Dir 'server.ps1')`" -Quiet -After $PID"
    # Через оболонку Windows, бо інакше нова копія успадкувала б зайнятий порт
    $i.UseShellExecute = $true; $i.WindowStyle = 'Hidden'; $i.WorkingDirectory = $Dir
    [void][Diagnostics.Process]::Start($i)
    [Diagnostics.Process]::GetCurrentProcess().Kill()
}

$clock = [Diagnostics.Stopwatch]::StartNew()
$nextNear = $nextTell = $nextAll = 0; $nextDoor = 20; $nextSum = 3600
$beat = -1; $still = 0; $noted = $false; $last = 0; $deaf = 0
while (-not $Link.Exit -and $Link.Hello -eq $Id) {
    try {
        $Link.Pulse++
        $now = $clock.Elapsed.TotalSeconds
        # Рахуємо лише власні кроки, тому сон ПК не сплутаємо із зависанням
        if ($Link.Beat -ne $beat) { if ($noted) { Note "основна черга знову працює, стояла $([int]$still) с" }; $beat = $Link.Beat; $still = 0; $noted = $false }
        else { $still += [Math]::Min(5.0, $now - $last) }
        $last = $now
        if ($still -gt $stallNote -and -not $noted) { $noted = $true; Write-Direct "основна черга стоїть на кроці '$($Link.Step)'" }
        if ($still -gt $stallRestart -and -not @($Link.Work.ToArray() | Where-Object { -not $_.Wait.IsCompleted }).Count) { Restart-App }

        $Link.HelloStep = 'відповіді'; Receive-Ping
        $now = $clock.Elapsed.TotalSeconds
        if ($now -ge $nextNear) {
            $nextNear = $now + 10
            $Link.HelloStep = 'адреса ПК'
            $ips = @(Get-HomeAddress)
            if ("$ips" -ne "$(@($Link.Ips))") { Note "адреса ПК змінилася: $(if ($ips) { $ips -join ', ' } else { 'немає мережі' })"; $Link.Ips = $ips; $nextAll = 0; $nextTell = 0 }
            $Link.HelloStep = 'сигнали'
            $to = @($Link.Near.Keys | Where-Object { $_ -notin $ips })
            if ($ips) { Send-Ping $to }
            if ($ips -and $now -ge $nextTell) { $nextTell = $now + 60; foreach ($a in $to) { [PhoneArp]::Tell($a) } }
        }
        if ($Link.Ips -and $now -ge $nextAll) {
            $nextAll = $now + 300
            $Link.HelloStep = 'тип мережі'
            $home4 = Get-PrivateAddress
            $Link.HelloStep = 'обхід мережі'
            foreach ($ip in @($Link.Ips | Where-Object { $_ -in $home4 })) { $net = $ip -replace '\d+$', ''; Send-Ping @(1..254 | ForEach-Object { "$net$_" } | Where-Object { $_ -ne $ip }) }
        }
        if ($now -ge $nextDoor) {
            $nextDoor = $now + $checkEvery
            $Link.HelloStep = 'перевірка порту'
            # Поки основна черга зайнята, мовчання порту нічого не означає
            if (Test-Door) { $deaf = 0 } elseif ($Link.Beat -ne $beat) { $deaf++; $nextDoor = $now + 10; if ($deaf -ge 3) { $deaf = 0; $Link.Reopen = $true } }
        }
        if ($now -ge $nextSum) {
            $nextSum = $now + 3600
            Note "за годину: сигналів $sent, відповідей $back, пристроїв $($Link.Near.Count)"; $sent = 0; $back = 0
        }
    }
    catch { Note "сигнали, крок '$($Link.HelloStep)': $($_.Exception.Message)"; Start-Sleep -Seconds 5 }
    $Link.HelloStep = 'пауза'
    Start-Sleep -Milliseconds 500
}
