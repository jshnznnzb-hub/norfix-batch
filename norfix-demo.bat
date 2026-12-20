@echo off
setlocal EnableDelayedExpansion
rem NORFIX demo app - console menu: license login, user login, register, session check.
rem Requires Windows 10+ (curl.exe ships with the OS).

rem --- fill these in from your NORFIX dashboard (Apps -> your app) -------------
set "BASE_URL=http://127.0.0.1:8090"
set "APP_NAME=DemoApp"
set "OWNER_ID=YOUR_OWNER_ID"
set "SECRET=YOUR_APP_SECRET"
set "VERSION=1.0"
rem ----------------------------------------------------------------------------

rem Stable per-machine HWID (hostname+username hashed). Batch has no SHA-256 -
rem send a stable string; the server hashes non-hex input itself.
set "HWID=%COMPUTERNAME%-%USERNAME%"
set "SESSION_USER="
set "SESSION_KEY="

echo HWID source: %HWID%
echo Fill in APP_NAME / OWNER_ID / SECRET at the top of this file, then Handshake.
echo.

:menu
echo == NORFIX demo ==
echo   1^) Handshake
echo   2^) License login
echo   3^) User login
echo   4^) Register
echo   5^) Session check
echo   0^) Quit
set /p CHOICE="> "

if "%CHOICE%"=="1" goto handshake
if "%CHOICE%"=="2" goto license
if "%CHOICE%"=="3" goto login
if "%CHOICE%"=="4" goto register
if "%CHOICE%"=="5" goto check
if "%CHOICE%"=="0" goto end
echo ?
goto menu

:call
rem %1 = path, %2 = json body
curl.exe -s -w "\n[HTTP %%{http_code}]\n" -X POST "%BASE_URL%%~1" -H "Content-Type: application/json" -d "%~2"
goto :eof

:handshake
call :call /api/client/handshake "{\"owner_id\":\"%OWNER_ID%\",\"secret\":\"%SECRET%\",\"app_name\":\"%APP_NAME%\",\"version\":\"%VERSION%\",\"hwid\":\"%HWID%\"}"
echo.
goto menu

:license
set /p KEY="License key: "
set "SESSION_KEY=%KEY%"
call :call /api/client/login "{\"owner_id\":\"%OWNER_ID%\",\"secret\":\"%SECRET%\",\"app_name\":\"%APP_NAME%\",\"version\":\"%VERSION%\",\"hwid\":\"%HWID%\",\"license_key\":\"%KEY%\"}"
echo.
goto menu

:login
set /p USER="Username: "
set /p PASS="Password: "
set "SESSION_USER=%USER%"
call :call /api/client/login "{\"owner_id\":\"%OWNER_ID%\",\"secret\":\"%SECRET%\",\"app_name\":\"%APP_NAME%\",\"version\":\"%VERSION%\",\"hwid\":\"%HWID%\",\"username\":\"%USER%\",\"password\":\"%PASS%\"}"
echo.
goto menu

:register
set /p USER="Username: "
set /p PASS="Password: "
set /p KEY="License key (optional): "
call :call /api/client/register "{\"owner_id\":\"%OWNER_ID%\",\"secret\":\"%SECRET%\",\"app_name\":\"%APP_NAME%\",\"version\":\"%VERSION%\",\"hwid\":\"%HWID%\",\"username\":\"%USER%\",\"password\":\"%PASS%\",\"license_key\":\"%KEY%\"}"
echo.
goto menu

:check
if not defined SESSION_USER if not defined SESSION_KEY (
    echo No active session - log in first.
    echo.
    goto menu
)
call :call /api/client/session-check "{\"owner_id\":\"%OWNER_ID%\",\"secret\":\"%SECRET%\",\"app_name\":\"%APP_NAME%\",\"version\":\"%VERSION%\",\"hwid\":\"%HWID%\",\"username\":\"%SESSION_USER%\",\"license_key\":\"%SESSION_KEY%\"}"
echo.
goto menu

:end
endlocal
