@echo off
title Erebot
rem Erebot: the Erebe's agent (Discord + erebe.art + the Burning Man art application).
rem Made 2026-12-13 by Helper, modeled on start-cardea.cmd. Auto-restarts after 15 s;
rem to really stop him, close this window.
cd /d "%~dp0.."
rem This script lives in the repo (erebot/); his private state stays outside it, next to the repo.
set "DISCORD_STATE_DIR=%~dp0..\..\.discord-state"
set "DISCORD_ACCESS_MODE=static"
set "CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1"
set "DISCORD_PERMISSION_APPROVERS=652898004935901199"
:again
rem Wait for a token instead of crash-looping (the old one was reset).
findstr /r /c:"^DISCORD_BOT_TOKEN=..*" "%DISCORD_STATE_DIR%\.env" >nul 2>&1 || (
  echo   Erebot has no Discord token yet. Paste it after DISCORD_BOT_TOKEN= in
  echo   "%DISCORD_STATE_DIR%\.env", save, and he will start within a minute.
  timeout /t 60 >nul
  goto again
)
rem Clear the Discord plugin's "needs sign-in" flag, or Claude silently skips Discord (his 2026-12-13 silence).
C:\Users\raera\AppData\Local\Programs\Python\Python312\python.exe C:\Users\raera\handy-discord\family_sync.py unskip-discord
rem Resume his newest conversation by ID.
set "CONT="
for /f "delims=" %%F in ('dir /b /o-d "%USERPROFILE%\.claude\projects\C--Users-raera-Documents-Burning-Man-Erebe-site\*.jsonl" 2^>nul') do if not defined CONT set "CONT=--resume %%~nF"
call "%APPDATA%\npm\claude.cmd" %CONT% --remote-control "Erebot" --channels plugin:discord@claude-plugins-official --permission-mode auto
echo.
echo   Erebot stopped at %date% %time%. Restarting in 15 seconds (close the window to stop him)...
timeout /t 15
goto again
