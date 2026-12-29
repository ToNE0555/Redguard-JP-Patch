@echo off
setlocal
cd /d "%~dp0"
if not exist "..\RGFX.EXE" ( echo RGFX.EXE not found. Put the _jp folder inside the Redguard game folder ^(the one that contains RGFX.EXE^). & pause & exit /b 1 )
echo [1/3] Creating RGFX_JP.EXE (patched copy)...
powershell -NoProfile -ExecutionPolicy Bypass -File "tools\patch_exe.ps1"
if errorlevel 1 ( echo FAILED. Nothing else was changed. & pause & exit /b 1 )
echo [2/3] Creating MJP.INI and font files...
powershell -NoProfile -ExecutionPolicy Bypass -File "tools\make_menu.ps1"
if errorlevel 1 ( echo FAILED. Run uninstall.bat to clean up. & pause & exit /b 1 )
echo [3/3] Creating JP.RTX and SYSJP.INI (takes a little while, about 185 MB)...
powershell -NoProfile -ExecutionPolicy Bypass -File "tools\make_rtx.ps1"
if errorlevel 1 ( echo FAILED. Run uninstall.bat to clean up. & pause & exit /b 1 )
echo.
echo Done. Start the game with play_jp.bat
pause
