# Redguard JP: create RGFX_JP.EXE (patched COPY of RGFX.EXE). RGFX.EXE is never modified.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$src = Join-Path $root 'RGFX.EXE'
$dst = Join-Path $root 'RGFX_JP.EXE'
if (-not (Test-Path $src)) { throw "RGFX.EXE not found: $src" }
if (Test-Path $dst) { Remove-Item $dst -Force }
$b = [IO.File]::ReadAllBytes($src)
if ($b.Length -ne 1899256) { throw "RGFX.EXE size differs from the expected one (1899256). Aborting." }
$sha = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($b)).Replace('-', '').ToLower()
if ($sha -ne '844a316b5f71e3c7fadf4b012ab63c5c13aa3606a4f1504f852ac1607ee4dfdf') { throw "RGFX.EXE hash differs from the expected one. Aborting. ($sha)" }
function ConvHex([string]$s) { , [byte[]]($s.Split(' ') | ForEach-Object { [Convert]::ToByte($_, 16) }) }
$patches = @(
    @(1583644, '00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00', '60 e8 af 00 00 00 8b 0b 85 c9 74 68 81 79 14 4a 50 50 47 75 06 8b 0e 89 0b eb 02 89 0e 8a 10 80 fa 80 72 50 80 fa c0 73 41 0f b6 50 01 80 fa c0 72 42 80 ea c0 50 8a 00 2c 81 d4 04 0f b6 c4 c1 e0 06 01 c2 58 e8 84 00 00 00 e8 a8 00 00 00 89 3b 8b 51 3e 89 57 3e 8b 51 46 89 57 46 0f b6 00 8b 57 40 c1 fa 10 29 d0 eb 04 31 c0 b0 ff 89 44 24 1c 61 c3 61 53 51 52 56 57 e9 7c 22 f8 ff 60 e8 30 00 00 00 8b 95 8c 95 fa ff 8b 12 89 56 04 8b 44 24 08 8b 40 f0 85 c0 74 0e 81 78 14 4a 50 50 47 74 05 e8 eb 00 00 00 61 8b 45 f0 89 ec 5d e9 35 a9 ee ff e8 00 00 00 00 5d 81 ed ba 00 00 00 8b 9d 3c 23 f8 ff 8d b3 5c 23 1a 00 c3 52 8b 51 14 33 51 1c 31 ff 3b 94 bd cb 01 00 00 74 0a 47 83 ff 06 72 f1 31 ff eb 0b 47 83 ff 05 72 05 bf 01 00 00 00 5a c3 50 52 57 c1 e7 09 01 d7 8d bc be 00 d8 ff ff 83 3f 00 75 5b 57 8d bd be 01 00 00 8a 44 24 04 04 41 88 47 05 66 8b 44 24 08 b2 1a f6 f2 66 05 41 41 88 47 06 88 67 07 8b 95 3d 37 ee ff 0f b6 02 50 8a 41 34 88 02 8b 95 8c 95 fa ff ff 32 8b 46 04 89 02 89 f8 e8 bd a2 ee ff 5a 8b bd 8c 95 fa ff 89 17 5a 8b bd 3d 37 ee ff 88 17 5f 89 07 8b 3f 83 c4 04 5a 58 c3 60 e8 41 ff ff ff e8 1b 00 00 00 61 c3 e8 ee ff ff ff e9 19 1a f2 ff e8 e4 ff ff ff 53 51 52 56 57 e9 61 a8 ee ff 8d be 00 d8 ff ff b9 00 0a 00 00 8b 07 85 c0 74 08 e8 a5 a8 ee ff 83 27 00 83 c7 04 e2 ed c3 e8 b6 ff ff ff b8 00 b0 04 00 c3 5f 4a 50 5c 4a 41 30 30 2e 46 4e 54 00 1f 15 64 73 10 08 14 6e 1f 15 64 72 48 0d 03 04 72 23 0b 29 2a 2e 70 63'),  # cave
    @(1068306, '53 51 52 56 57', 'e9 05 dd 07 00'),  # c0112 hook
    @(447488, '8b 45 f0 89 ec 5d', 'e9 96 56 11 00 90'),  # OpenFont exit hook
    @(1644518, '53 59 53 54 45 4d 2e 49 4e 49 00', '53 59 53 4a 50 2e 49 4e 49 00 00'),  # SYSTEM.INI->SYSJP.INI (rtx_filename only)
    @(1639581, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1646112, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1690082, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1692654, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1778306, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1778396, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1779199, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1779840, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1779867, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1779887, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1779909, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(1781644, '4d 45 4e 55 2e 49 4e 49 00', '4d 4a 50 2e 49 4e 49 00 00'),  # MENU.INI->MJP.INI
    @(447500, '53 51 52 56 57', 'e9 90 57 11 00'),  # close-all-fonts hook (forget cached page fonts)
    @(1007737, 'b8 00 b0 04 00', 'e8 51 cb 08 00'),  # movie start hook (free page fonts)
    @(1097771, 'e8 8a 85 f9 ff', 'e8 67 6b 07 00'),  # logbook screen: free cached page fonts
    @(1097345, '6b 55 f8 0c', '6b 55 f8 11'),  # logbook line height 12->17
    @(1098955, '83 45 e8 0c', '83 45 e8 11'),  # logbook line height 12->17
    @(1097321, 'bb 41 00 00 00', 'bb 30 00 00 00'),  # logbook wrap width 65->48 bytes
    @(1098807, 'bb 41 00 00 00', 'bb 30 00 00 00')  # logbook wrap width 65->48 bytes
)
foreach ($p in $patches) {
    $off = $p[0]; $old = ConvHex $p[1]
    for ($i = 0; $i -lt $old.Length; $i++) {
        if ($b[$off + $i] -ne $old[$i]) { throw "Unexpected byte at offset $($off + $i). Aborting (nothing written)." }
    }
}
foreach ($p in $patches) {
    $off = $p[0]; $new = ConvHex $p[2]
    for ($i = 0; $i -lt $new.Length; $i++) { $b[$off + $i] = $new[$i] }
}
[IO.File]::WriteAllBytes($dst, $b)
Write-Host "Created: $dst"
