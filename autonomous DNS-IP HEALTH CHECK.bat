@echo off
setlocal enabledelayedexpansion

:: ANSI aktivieren (Windows 10+)
for /f "tokens=2 delims=: " %%i in ('reg query HKCU\Console /v VirtualTerminalLevel 2^>nul') do set vt=%%i
if not defined vt reg add HKCU\Console /f /v VirtualTerminalLevel /t REG_DWORD /d 1 >nul

:: Farben
set GREEN=[92m
set RED=[91m
set YELLOW=[93m
set BLUE=[94m
set RESET=[0m

cls
echo %BLUE%===========================================
echo        AUTOMATISCHER DNS/IP HEALTH CHECK
echo ===========================================%RESET%
echo.

:: Logdatei
set LOGFILE=%windir%\Temp\dns_ip_health_color.log
echo DNS/IP Health Check vom %date% %time% > "%LOGFILE%"

set OKCOUNT=0
set FAILCOUNT=0

:: ===== Funktion =====
:Check
set TITLE=%~1
set CMD=%~2

echo %YELLOW%--- %TITLE% --- %RESET%
echo --- %TITLE% --- >> "%LOGFILE%"

%CMD% >> "%LOGFILE%" 2>&1
if errorlevel 1 (
    echo %RED%[FEHLER] %TITLE%%RESET%
    echo [FEHLER] %TITLE% >> "%LOGFILE%"
    set /a FAILCOUNT+=1
) else (
    echo %GREEN%[OK] %TITLE%%RESET%
    echo [OK] %TITLE% >> "%LOGFILE%"
    set /a OKCOUNT+=1
)
echo.
goto :eof

:: ===== Tests starten =====

call :Check "IPConfig Basis" "ipconfig"
call :Check "IPConfig Details" "ipconfig /all"
call :Check "Alle Compartments" "ipconfig /allcompartments"
call :Check "Alle Compartments Details" "ipconfig /allcompartments /all"

call :Check "DNS Cache anzeigen" "ipconfig /displaydns"
call :Check "DNS Cache leeren" "ipconfig /flushdns"
call :Check "DNS neu registrieren" "ipconfig /registerdns"

call :Check "IPv4 Release" "ipconfig /release"
call :Check "IPv4 Renew" "ipconfig /renew"
call :Check "IPv6 Release" "ipconfig /release6"
call :Check "IPv6 Renew" "ipconfig /renew6"

call :Check "DHCP Klassen-ID anzeigen" "ipconfig /showclassid *"
call :Check "DHCP Klassen-ID IPv6 anzeigen" "ipconfig /showclassid6 *"

call :Check "Ping Google DNS (8.8.8.8)" "ping -n 2 8.8.8.8"

:: ===== Zusammenfassung =====
echo ================================ >> "%LOGFILE%"
echo Zusammenfassung >> "%LOGFILE%"
echo Erfolgreich: %OKCOUNT% >> "%LOGFILE%"
echo Fehler: %FAILCOUNT% >> "%LOGFILE%"

echo %BLUE%===========================================
echo              CHECK ABGESCHLOSSEN
echo ===========================================%RESET%
echo Logdatei: %LOGFILE%
echo.

echo %GREEN%Erfolgreich: %OKCOUNT%%RESET%
echo %RED%Fehler: %FAILCOUNT%%RESET%

echo.
pause
exit /b
