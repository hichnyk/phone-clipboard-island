# Дозволяє телефону підключатися до ПК: лише порт 8765, лише приватна мережа, лише пристрої цієї мережі.
# Запускається кнопкою "Дозволити доступ" з правами адміністратора
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$name = 'PhoneClipboard 8765'
try {
    # Заборона сильніша за дозвіл. Якщо Windows колись заблокувала вхідні для цього powershell.exe, вимикаємо (не видаляємо) таку заборону
    Get-NetFirewallApplicationFilter -All -ErrorAction SilentlyContinue |
        Where-Object { $_.Program -and [Environment]::ExpandEnvironmentVariables($_.Program) -eq $exe } |
        ForEach-Object { Get-NetFirewallRule -Name $_.InstanceID -ErrorAction SilentlyContinue } |
        Where-Object { "$($_.Direction)" -eq 'Inbound' -and "$($_.Action)" -eq 'Block' -and "$($_.Enabled)" -eq 'True' } |
        Disable-NetFirewallRule
    Get-NetFirewallRule -DisplayName $name -ErrorAction SilentlyContinue | Remove-NetFirewallRule
    New-NetFirewallRule -DisplayName $name -Direction Inbound -Action Allow -Protocol TCP -LocalPort 8765 -Program $exe -Profile Private -RemoteAddress LocalSubnet -ErrorAction Stop | Out-Null
} catch {
    [IO.File]::AppendAllText((Join-Path $dir 'log.txt'), "$(Get-Date -Format 'dd.MM HH:mm:ss')  доступ не додано: $($_.Exception.Message)`r`n")
    exit 1
}