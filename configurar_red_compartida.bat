@echo off
title Configuracion de Red Compartida - Acceso a Carpetas en Red Local
color 0A

:: Verificar que se ejecuta como administrador
net session >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    echo.
    echo  [ERROR] Este archivo debe ejecutarse como ADMINISTRADOR
    echo.
    echo  Haz clic derecho sobre el archivo y selecciona:
    echo  "Ejecutar como administrador"
    echo.
    pause
    exit /b 1
)

echo.
echo  ============================================================
echo   CONFIGURACION DE ACCESO A RED LOCAL - WINDOWS 11
echo   Permite conectarse a carpetas compartidas sin contrasena
echo  ============================================================
echo.
echo  Iniciando configuracion... Por favor espera.
echo.

:: ---------------------------------------------------------------
echo  [1/7] Habilitando acceso de invitado inseguro...
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" /v AllowInsecureGuestAuth /t REG_DWORD /d 1 /f >nul 2>&1
echo        OK

:: ---------------------------------------------------------------
echo  [2/7] Habilitando contrasena en texto plano...
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" /v EnablePlainTextPassword /t REG_DWORD /d 1 /f >nul 2>&1
echo        OK

:: ---------------------------------------------------------------
echo  [3/7] Desactivando firma de seguridad SMB (cliente)...
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" /v EnableSecuritySignature /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" /v RequireSecuritySignature /t REG_DWORD /d 0 /f >nul 2>&1
echo        OK

:: ---------------------------------------------------------------
echo  [4/7] Configurando nivel de autenticacion LAN Manager...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v LmCompatibilityLevel /t REG_DWORD /d 1 /f >nul 2>&1
echo        OK

:: ---------------------------------------------------------------
echo  [5/7] Estableciendo modelo de seguridad Clasico...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v ForceGuest /t REG_DWORD /d 0 /f >nul 2>&1
echo        OK

:: ---------------------------------------------------------------
echo  [6/7] Permitiendo acceso con contrasena en blanco...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v LimitBlankPasswordUse /t REG_DWORD /d 0 /f >nul 2>&1
echo        OK

:: ---------------------------------------------------------------
echo  [7/7] Habilitando reglas de Firewall para red y archivos compartidos...
netsh advfirewall firewall set rule group="Deteccion de redes" new enable=Yes >nul 2>&1
netsh advfirewall firewall set rule group="Network Discovery" new enable=Yes >nul 2>&1
netsh advfirewall firewall set rule group="Compartir archivos e impresoras" new enable=Yes >nul 2>&1
netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes >nul 2>&1
echo        OK

:: ---------------------------------------------------------------
echo.
echo  Aplicando politicas de grupo...
gpupdate /force >nul 2>&1
echo  OK

echo.
echo  ============================================================
echo   CONFIGURACION COMPLETADA EXITOSAMENTE
echo  ============================================================
echo.
echo  COMO CONECTARTE:
echo.
echo  1. Presiona las teclas Windows + R
echo  2. Escribe el numero de IP o nombre de la PC ejemplo:  \\192.168.1.68
echo  3. Presiona Enter
echo.
echo  Si pide usuario y contrasena, ingresa las credenciales
echo  del equipo PRINCIPAL.
echo.
echo  IMPORTANTE: Se recomienda REINICIAR la laptop o computadora para
echo  que todos los cambios tomen efecto correctamente.
echo.

set /p reiniciar="  Deseas reiniciar ahora? (S/N): "
if /i "%reiniciar%"=="S" (
    echo.
    echo  Reiniciando en 10 segundos... Guarda tu trabajo.
    shutdown /r /t 10 /c "Reinicio para aplicar configuracion de red compartida"
) else (
    echo.
    echo  Recuerda reiniciar manualmente antes de conectarte.
)

echo.
pause
