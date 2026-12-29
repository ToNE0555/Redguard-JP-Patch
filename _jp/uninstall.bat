@echo off
setlocal
cd /d "%~dp0"
echo Removing files created by the Redguard JP patch...
if exist "..\RGFX_JP.EXE" del "..\RGFX_JP.EXE"
if exist "..\MJP.INI" del "..\MJP.INI"
if exist "..\JP.RTX" del "..\JP.RTX"
if exist "..\SYSJP.INI" del "..\SYSJP.INI"
del /q "J*.FNT" 2>nul
echo Done. Original files were never modified.
pause
