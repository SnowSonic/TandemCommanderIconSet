param(
    [string]$Path = '.',      # папка з SVG
    [switch]$Backup           # створити копії файлів *.svg.bak
)

# ---- ПАРИ КОЛЬОРІВ ДЛЯ ОБМІНУ МІСЦЯМИ ----
$pairs = @(
    @('#C42B1C', '#FDE7E9'),
    @('#0F7B0F', '#DFF6DD'),
    @('#0070CB', '#D6E7FD'),
    @('#009BB7', '#C8F3FB'),
    @('#9900CC', '#F3D7FD'),
    @('#9D5D00', '#FFEDCE'),
    @('#EBB307', '#FFF4CE'),
    @('#EC6206', '#FFE1CE'),
    @('#242424', '#FFFFFF')
)
# --------------------------------------------

# Таблиця відповідностей: кожен колір -> його пара (в обидва боки)
$map = @{}
foreach ($p in $pairs) {
    $a = $p[0].ToLower()
    $b = $p[1].ToLower()
    if ($map.ContainsKey($a) -or $map.ContainsKey($b)) {
        throw "Колір $a або $b зустрічається в списку більше одного разу"
    }
    $map[$a] = $b
    $map[$b] = $a
}

# Один regex з усіма кольорами; (?![0-9a-f]) не дає зачепити довші коди, напр. #d6e7fd80
$alt = ($map.Keys | ForEach-Object { [regex]::Escape($_) }) -join '|'
$regex = [regex]::new("($alt)(?![0-9a-fA-F])", 'IgnoreCase')

$evaluator = [System.Text.RegularExpressions.MatchEvaluator]{
    param($m)
    $map[$m.Value.ToLower()]
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$changed = 0

foreach ($f in Get-ChildItem -Path $Path -Filter *.svg -Recurse -File) {
    $text = [IO.File]::ReadAllText($f.FullName)
    $new  = $regex.Replace($text, $evaluator)
    if ($new -ne $text) {
        if ($Backup) { Copy-Item $f.FullName "$($f.FullName).bak" }
        [IO.File]::WriteAllText($f.FullName, $new, $utf8NoBom)
        $changed++
        Write-Host "Змінено: $($f.FullName)"
    }
}

Write-Host "Готово. Змінено файлів: $changed"