# Redguard JP: create MJP.INI (copy of MENU.INI with Japanese text) and copy JP fonts. MENU.INI is never modified.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$jp = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root 'MENU.INI'
$dst = Join-Path $root 'MJP.INI'
if (-not (Test-Path $src)) { throw "MENU.INI not found: $src" }
if (Test-Path $dst) { Remove-Item $dst -Force }
$enc = [Text.Encoding]::GetEncoding(28591)
$text = $enc.GetString([IO.File]::ReadAllBytes($src))
function FromHex([string]$h) { $o = New-Object byte[] ($h.Length / 2); for ($i = 0; $i -lt $o.Length; $i++) { $o[$i] = [Convert]::ToByte($h.Substring($i * 2, 2), 16) }; return $enc.GetString($o) }
$lines = $text -split "`r`n"
$map = @{}
foreach ($l in Get-Content (Join-Path $jp 'data\menu_jp.txt')) {
    $p = $l -split "`t"; if ($p.Length -eq 2) { $map[$p[0]] = FromHex $p[1] }
}
$done = 0
for ($i = 0; $i -lt $lines.Length; $i++) {
    $ln = $lines[$i]
    if ($ln -match '^(text\[\d+\]\s*=\s*)(.+?)\s*$' -and $map.ContainsKey($Matches[2])) {
        $lines[$i] = $Matches[1] + $map[$Matches[2]]; $done++
    }
    elseif ($ln -match '^(movie\d+_text\[\d+\])(\s*=\s*\d+,\d+,\d+,\d+,\d+,\d+,)(.*)$' -and $map.ContainsKey($Matches[1])) {
        $lines[$i] = $Matches[1] + $Matches[2] + $map[$Matches[1]]; $done++
    }
}
[IO.File]::WriteAllBytes($dst, $enc.GetBytes(($lines -join "`r`n")))
Write-Host "Created: $dst ($done lines replaced)"
$fd = Join-Path $root '_jp\data\FONTS'
Write-Host "Fonts are read from _jp\JPnn.FNT"
Get-ChildItem (Join-Path $jp 'data\FONTS') -Filter 'J*.FNT' | ForEach-Object { Copy-Item $_.FullName (Join-Path $jp $_.Name) -Force }

# Font palettes: copy the 256-colour palette from the matching original font (read from the user's own game files)
$palMap = @{ 'A' = 'ARIALSM'; 'B' = 'REDSEL'; 'C' = 'REDNORM'; 'D' = 'REDRED'; 'E' = 'FONTNORM' }
foreach ($f in Get-ChildItem $jp -Filter 'J*.FNT') {
    $letter = $f.Name.Substring(1, 1)
    if (-not $palMap.ContainsKey($letter)) { continue }
    $basePath = Join-Path $root ('fonts\' + $palMap[$letter] + '.FNT')
    if (-not (Test-Path $basePath)) { throw "font not found: $basePath" }
    $bb = [IO.File]::ReadAllBytes($basePath)
    if ([Text.Encoding]::ASCII.GetString($bb, 64, 4) -ne 'BPAL') { throw "unexpected font layout: $basePath" }
    $pf = [IO.File]::ReadAllBytes($f.FullName)
    [Array]::Copy($bb, 72, $pf, 72, 768)
    [IO.File]::WriteAllBytes($f.FullName, $pf)
}
Write-Host "Font palettes set."
