@echo off
setlocal
"%~dp0cli\windows\rollmrc.exe" %*
exit /b %ERRORLEVEL%
