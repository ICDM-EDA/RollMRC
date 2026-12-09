@echo off
setlocal
"%~dp0rollmrc.exe" %*
exit /b %ERRORLEVEL%
