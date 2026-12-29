@echo off
cd /d "%~dp0..\..\DOSBOX"
start "" "DOSBox.exe" -conf "..\dosbox_redguard.conf" -conf "..\Redguard\_jp\dosbox_jp.conf" -noconsole
