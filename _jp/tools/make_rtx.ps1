# Redguard JP: create JP.RTX (copy of ENGLISH.RTX with Japanese text) and SYSJP.INI (copy of SYSTEM.INI that points to JP.RTX).
# ENGLISH.RTX and SYSTEM.INI are never modified.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$jp = Split-Path -Parent $PSScriptRoot
$srcRtx = Join-Path $root 'ENGLISH.RTX'
$dstRtx = Join-Path $root 'JP.RTX'
$srcIni = Join-Path $root 'SYSTEM.INI'
$dstIni = Join-Path $root 'SYSJP.INI'
if (-not (Test-Path $srcRtx)) { throw "ENGLISH.RTX not found: $srcRtx" }
if (-not (Test-Path $srcIni)) { throw "SYSTEM.INI not found: $srcIni" }

# ---- SYSJP.INI
$enc = [Text.Encoding]::GetEncoding(28591)
$ini = $enc.GetString([IO.File]::ReadAllBytes($srcIni))
if ($ini -notmatch 'rtx_filename=ENGLISH\.RTX') { throw "rtx_filename=ENGLISH.RTX not found in SYSTEM.INI" }
$ini = $ini -replace 'rtx_filename=ENGLISH\.RTX', 'rtx_filename=JP.RTX'
if (Test-Path $dstIni) { Remove-Item $dstIni -Force }
[IO.File]::WriteAllBytes($dstIni, $enc.GetBytes($ini))
Write-Host "Created: $dstIni"

# ---- translation table: tag <TAB> hex bytes
$tr = @{}
foreach ($line in [IO.File]::ReadAllLines((Join-Path $jp 'data\rtx_jp.txt'))) {
    if ($line.Length -eq 0) { continue }
    $p = $line.Split("`t")
    $h = $p[1]
    $b = New-Object byte[] ($h.Length / 2)
    for ($i = 0; $i -lt $b.Length; $i++) { $b[$i] = [Convert]::ToByte($h.Substring($i * 2, 2), 16) }
    $tr[$p[0]] = $b
}
Write-Host ("Translations: " + $tr.Count)

# ---- rebuild the RTX
if (Test-Path $dstRtx) { Remove-Item $dstRtx -Force }
$in = [IO.File]::OpenRead($srcRtx)
$br = New-Object IO.BinaryReader($in)
$null = $in.Seek(-12, [IO.SeekOrigin]::End)
$foot = $br.ReadBytes(12)
if ([Text.Encoding]::ASCII.GetString($foot, 0, 4) -ne 'RNAV') { throw "Unexpected RTX layout (no RNAV footer)." }
$io = [long][BitConverter]::ToUInt32($foot, 4)
$ic = [int][BitConverter]::ToUInt32($foot, 8)
$null = $in.Seek($io, [IO.SeekOrigin]::Begin)
$idx = $br.ReadBytes(12 * $ic)
$tags = New-Object 'string[]' $ic
$offs = New-Object 'long[]' $ic
$sizes = New-Object 'long[]' $ic
$order = New-Object 'int[]' $ic
for ($k = 0; $k -lt $ic; $k++) {
    $tags[$k] = [Text.Encoding]::GetEncoding(28591).GetString($idx, $k * 12, 4)
    $offs[$k] = [long][BitConverter]::ToUInt32($idx, $k * 12 + 4)
    $sizes[$k] = [long][BitConverter]::ToUInt32($idx, $k * 12 + 8)
    $order[$k] = $k
}
$keys = $offs.Clone()
[Array]::Sort($keys, $order)
$out = [IO.File]::Create($dstRtx)
$bw = New-Object IO.BinaryWriter($out)
$newOff = New-Object 'long[]' $ic
$newSize = New-Object 'long[]' $ic
$pos = [long]0
$used = 0
foreach ($k in $order) {
    $null = $in.Seek($offs[$k] - 8, [IO.SeekOrigin]::Begin)
    $chunk = $br.ReadBytes([int]($sizes[$k] + 8))
    if ([Text.Encoding]::GetEncoding(28591).GetString($chunk, 0, 4) -ne $tags[$k]) { throw "Chunk tag mismatch at $($offs[$k])" }
    if ($tr.ContainsKey($tags[$k])) {
        $nt = $tr[$tags[$k]]
        $oldLen = [int]$chunk[10] + 256 * [int]$chunk[11]
        $restLen = $chunk.Length - (14 + $oldLen)
        $new = New-Object byte[] (14 + $nt.Length + $restLen)
        [Array]::Copy($chunk, 0, $new, 0, 14)
        [Array]::Copy($nt, 0, $new, 14, $nt.Length)
        [Array]::Copy($chunk, 14 + $oldLen, $new, 14 + $nt.Length, $restLen)
        $psz = $new.Length - 8
        $new[4] = [byte](($psz -shr 24) -band 255)
        $new[5] = [byte](($psz -shr 16) -band 255)
        $new[6] = [byte](($psz -shr 8) -band 255)
        $new[7] = [byte]($psz -band 255)
        $new[10] = [byte]($nt.Length -band 255)
        $new[11] = [byte](($nt.Length -shr 8) -band 255)
        $chunk = $new
        $used++
    }
    $bw.Write($chunk)
    $newOff[$k] = $pos + 8
    $newSize[$k] = $chunk.Length - 8
    $pos += $chunk.Length
}
$bw.Write([Text.Encoding]::ASCII.GetBytes('END '))
$pos += 4
for ($k = 0; $k -lt $ic; $k++) {
    $bw.Write([Text.Encoding]::GetEncoding(28591).GetBytes($tags[$k]))
    $bw.Write([uint32]$newOff[$k])
    $bw.Write([uint32]$newSize[$k])
}
$bw.Write([Text.Encoding]::ASCII.GetBytes('RNAV'))
$bw.Write([uint32]$pos)
$bw.Write([uint32]$ic)
$bw.Close()
$br.Close()
if ($used -ne $tr.Count) { Write-Host "Warning: $($tr.Count - $used) translation tag(s) were not found in the RTX." }
Write-Host "Created: $dstRtx ($used entries replaced)"
