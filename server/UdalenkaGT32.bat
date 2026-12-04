@echo off
title UdalenkaGT 32
color 0A

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
cd /d "%~dp0"

set "SERVER=192.168.10.2"
set "KEY=gmkue8rIwyinZSt3tgkJP7bgastdoxhuIOtz0L7UiVU="
set "PASS=1478963"
set "INSTALLER=%TEMP%\RustDeskInstaller32.exe"
set "RDDIR=%SystemDrive%\Program Files\RustDesk"

echo.
echo  RustDesk LAN Installer
echo  Server: %SERVER%
echo  Installing, please wait...
echo.

echo [1/5] Downloading RustDesk from %SERVER%...
if not exist "%INSTALLER%" (
    powershell -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; (New-Object Net.WebClient).DownloadFile('http://%SERVER%/RustDeskClientInstaller32.exe','%INSTALLER%')" >nul 2>&1
)
if not exist "%INSTALLER%" (
    echo ERROR: download failed. Check connection to %SERVER%
    pause
    exit /b 1
)
echo       OK.
echo.

echo [2/5] Installing server certificate (removes browser warning)...
powershell -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; (New-Object Net.WebClient).DownloadFile('http://%SERVER%/cert.crt','%TEMP%\cert.crt')" >nul 2>&1
if exist "%TEMP%\cert.crt" (
    certutil -addstore -f Root "%TEMP%\cert.crt" >nul 2>&1
    if %errorLevel%==0 (echo       OK.) else (echo       Warning: cert install skipped.)
) else (
    echo       Warning: cert download failed.
)
echo.

echo [3/5] Making this machine unique...
for /f %%g in ('powershell -NoProfile -Command "[guid]::NewGuid().ToString()"') do set "NEWGUID=%%g"
if "%NEWGUID%"=="" set "NEWGUID=00000000-0000-0000-0000-000000000001"
reg add "HKLM\SOFTWARE\Microsoft\Cryptography" /v MachineGuid /t REG_SZ /d "%NEWGUID%" /f >nul 2>&1
if not exist "%RDDIR%\config" goto nooldcfg
rmdir /s /q "%RDDIR%\config"
:nooldcfg
if not exist "%APPDATA%\RustDesk\config" goto nooldcfg2
rmdir /s /q "%APPDATA%\RustDesk\config"
:nooldcfg2
if exist "%RDDIR%\RustDesk2.toml" del /q "%RDDIR%\RustDesk2.toml"
echo       OK.
echo.

echo [4/5] Silent installation...
taskkill /f /im RustDesk.exe >nul 2>&1
"%INSTALLER%" --silent-install
timeout /t 20 /nobreak >nul
echo       OK.
echo.

echo [5/5] Installing service and configuring...
if exist "%RDDIR%\" (
    cd /d "%RDDIR%"
) else (
    cd /d "%TEMP%"
    echo       WARNING: %RDDIR% not found.
)
rustdesk.exe --install-service
timeout /t 10 /nobreak >nul
for /f "delims=" %%i in ('rustdesk.exe --get-id') do set "RDID=%%i"
rustdesk.exe --config host=%SERVER%,key=%KEY%,relay=%SERVER%,
rustdesk.exe --password %PASS%
(
    echo [options]
    echo custom-rendezvous-server = '%SERVER%'
    echo relay-server = '%SERVER%'
    echo key = 'gmkue8rIwyinZSt3tgkJP7bgastdoxhuIOtz0L7UiVU='
    echo permanent_password = '%PASS%'
) > "%RDDIR%\RustDesk2.toml" 2>nul
echo       OK.
echo.
start "" "%RDDIR%\RustDesk.exe"
timeout /t 3 /nobreak >nul
cls
if "%RDID%"=="" set "RDID=LOOK IN RUSTDESK WINDOW"

chcp 65001 >nul
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::UTF8; $t=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KPT0gICAgICAgICAgICAgICAgICAgICAgINCt0KLQntCiINCd0J7QnNCV0KAg0J/QldCg0JXQlNCQ0JnQotCVICAgICAgICAgICAgICAgICAgICAgICAgICAgID09Cj09ICAgICAgICAgICAgICAgICAgICAgICAgINCQ0JTQnNCY0J3QmNCh0KLQoNCQ0KLQntCg0KMgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgID09Cj09ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA9PQo9PSAgICAgICAgICAgICAgICAgICDQndCe0JzQldCgINCf0J7QlNCa0JvQrtCn0JXQndCY0K86ICAgX19JRF9fICAgICAgICAgICAgICAgICAgICAgICAgPT0KPT0gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgID09Cj09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09Cj09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CgpSdXN0RGVzayDQvdCw0YHRgtGA0L7QtdC9INC4INC30LDQv9GD0YnQtdC9LiDQrdGC0L7RgiDQvdC+0LzQtdGAINC/0LXRgNC10LTQsNC50YLQtSDQsNC00LzQuNC90LjRgdGC0YDQsNGC0L7RgNGDLg==')) -replace '__ID__', '%RDID%'; $t"
echo.
echo  Press any key to close this window...
pause >nul
