# Читає переклад з languages.txt. Спільний файл для server.ps1 та island.ps1
$strings = @{}; $langs = @()
foreach ($row in [IO.File]::ReadAllLines((Join-Path $Dir 'languages.txt'))) {
    if (-not $row -or $row.StartsWith('#')) { continue }
    $cells = $row.Split('|')
    if (-not $langs) { $langs = $cells[1..($cells.Count - 1)]; continue }
    $strings[$cells[0]] = $cells
}
function Get-Text($key, $lang) {
    $row = $strings[$key]
    if (-not $row) { return $key }
    $i = [Math]::Max(0, [Array]::IndexOf($langs, $lang)) + 1
    $text = if ($i -lt $row.Count -and $row[$i]) { $row[$i] } else { $row[2] }
    # {{ключ}} усередині тексту це інший рядок перекладу, наприклад назва дії в "Командах"
    return [regex]::Replace($text, '\{\{(\w+)\}\}', { param($m) Get-Text $m.Groups[1].Value $lang })
}
# Поки мову не вибрано, беремо мову Windows, а якщо такої немає, англійську
$defaultLang = [Globalization.CultureInfo]::InstalledUICulture.TwoLetterISOLanguageName
if ($langs -notcontains $defaultLang) { $defaultLang = 'en' }
function Get-PhotoFolder {
    $old = Join-Path $Dir 'Фото з телефона'
    if ([IO.Directory]::Exists($old)) { $old } else { Join-Path $Dir 'Photos' }
}
