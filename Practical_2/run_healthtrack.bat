@echo off
setlocal
cd /d "%~dp0"
call flutter pub get
if errorlevel 1 goto failed
call flutter run -d chrome --web-hostname=localhost --web-port=7357 "--web-browser-flag=--user-data-dir=%CD%\.healthtrack-chrome"
if errorlevel 1 goto failed
exit /b 0
:failed
echo HealthTrack did not start. Read the error above before retrying.
pause
exit /b 1
