@echo off
REM ============================================================================
REM ARCHIVO: scripts\crear-cuenta-github.bat
REM SISTEMA: Windows (Simbolo del Sistema / CMD o doble clic)
REM PROPOSITO: Asistente guiado integrado con Ideario Digital (.\codigo):
REM            1) Abre el registro oficial GRATIS de GitHub en tu navegador
REM            2) Verifica si Git esta instalado y configura tu nombre y correo
REM            3) Prepara tu autenticacion y abre la creacion de tu repositorio
REM            4) Sincroniza tu usuario en .\codigo\deploy-status.json para
REM               scripts\deploy.bat y la aplicacion web.
REM
REM EJEMPLO CON PARAMETROS:
REM   scripts\crear-cuenta-github.bat --user tu-usuario --repo ideario-digital
REM ============================================================================

setlocal EnableDelayedExpansion
chcp 65001 >nul

cd /d "%~dp0.."

set "WEB_DIR=."
if exist "codigo\index.html" set "WEB_DIR=codigo"
set "STATUS_FILE=%WEB_DIR%\deploy-status.json"

set "CLI_USER="
set "CLI_REPO=ideario-digital"

:PARSE_ARGS
if "%~1"=="" goto ARGS_DONE
if /i "%~1"=="--user" (
    set "CLI_USER=%~2"
    shift
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--repo" (
    set "CLI_REPO=%~2"
    shift
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--help" goto SHOW_HELP
if /i "%~1"=="-h" goto SHOW_HELP
shift
goto PARSE_ARGS

:SHOW_HELP
echo Uso: scripts\crear-cuenta-github.bat [--user ^<usuario^>] [--repo ^<repositorio^>]
echo.
echo Asistente interactivo integrado con Ideario Digital para crear tu cuenta
echo gratis en GitHub, configurar Git y sincronizar %WEB_DIR%\deploy-status.json.
endlocal
exit /b 0

:ARGS_DONE
cls
echo ============================================================================
echo   IDEARIO DIGITAL — Asistente de Cuenta GitHub (Windows .bat)
echo ============================================================================
echo.
echo   Este asistente te guiara en 4 pasos rapidos para:
echo     [1] Crear tu cuenta GRATIS en GitHub (en tu navegador oficial)
echo     [2] Configurar Git en tu computadora con tu nueva cuenta
echo     [3] Preparar el inicio de sesion de GitHub
echo     [4] Crear tu repositorio publico y sincronizar .\%WEB_DIR%\deploy-status.json
echo.
echo   Costo total: $0 (no requiere tarjeta de credito).
echo ============================================================================
echo.
pause

REM ============================================================================
REM PASO 1: ABRIR REGISTRO OFICIAL DE GITHUB
REM ============================================================================
echo.
echo ============================================================================
echo   [PASO 1/4] CREAR TU CUENTA GRATIS EN GITHUB
echo ============================================================================
echo.
echo   Consejos antes de registrarte:
echo     - Usa un correo real al que tengas acceso ahora (te enviaran un codigo).
echo     - Elige un nombre de usuario corto, sin espacios ni tildes (ej. ana-dev).
echo       Ese usuario aparecera en tu URL publica:
echo       https://tu-usuario.github.io/ideario-digital/
echo     - Cuando pregunte por plan, elige siempre el plan FREE ($0).
echo.
set "ABRIR_REG=S"
set /p "ABRIR_REG=Abrir https://github.com/signup en tu navegador ahora? (S/n): "
if /i "!ABRIR_REG!"=="S" (
    echo Abriendo https://github.com/signup ...
    start "" "https://github.com/signup"
) else if /i "!ABRIR_REG!"=="Y" (
    echo Abriendo https://github.com/signup ...
    start "" "https://github.com/signup"
) else (
    echo Puedes abrir manualmente: https://github.com/signup
)

echo.
echo   Completa el registro y verifica tu correo en el navegador.
echo   Cuando ya tengas tu cuenta creada, vuelve a esta ventana.
pause

REM ============================================================================
REM PASO 2: VERIFICAR GIT Y CONFIGURAR TU IDENTIDAD
REM ============================================================================
echo.
echo ============================================================================
echo   [PASO 2/4] VERIFICAR Y CONFIGURAR GIT EN TU COMPUTADORA
echo ============================================================================
echo.

set "GH_USER=!CLI_USER!"
if not "!GH_USER!"=="" (
    set "INPUT_USER="
    set /p "INPUT_USER=Nombre de usuario de GitHub [!GH_USER!]: "
    if not "!INPUT_USER!"=="" set "GH_USER=!INPUT_USER!"
) else (
    set /p "GH_USER=Escribe el nombre de usuario de GitHub que elegiste (ej. ana-dev): "
)

set "GH_REPO=!CLI_REPO!"
set "INPUT_REPO="
set /p "INPUT_REPO=Nombre planeado para tu repositorio [!GH_REPO!]: "
if not "!INPUT_REPO!"=="" set "GH_REPO=!INPUT_REPO!"

where git >nul 2>nul
if not %ERRORLEVEL%==0 (
    echo.
    echo [AVISO] Git aun no esta instalado en tu Windows.
    echo Git es necesario para subir tu pagina desde esta computadora a GitHub.
    echo.
    set "ABRIR_GIT=S"
    set /p "ABRIR_GIT=Abrir https://git-scm.com/downloads para descargar Git gratis? (S/n): "
    if /i "!ABRIR_GIT!"=="S" start "" "https://git-scm.com/downloads"
    echo.
    echo Despues de instalar Git (dejando todo en "Siguiente"), cierra esta
    echo ventana y vuelve a ejecutar scripts\crear-cuenta-github.bat.
    pause
    goto PASO3
)

echo Git detectado correctamente:
git --version
echo.

set "CUR_NAME="
set "CUR_EMAIL="
for /f "delims=" %%i in ('git config --global user.name 2^>nul') do set "CUR_NAME=%%i"
for /f "delims=" %%i in ('git config --global user.email 2^>nul') do set "CUR_EMAIL=%%i"

if not "!CUR_NAME!"=="" echo   Nombre actual en Git: !CUR_NAME!
if not "!CUR_EMAIL!"=="" echo   Correo actual en Git: !CUR_EMAIL!
echo.

set "NEW_NAME="
set /p "NEW_NAME=Tu nombre completo para Git (Enter para conservar el actual): "
if not "!NEW_NAME!"=="" (
    git config --global user.name "!NEW_NAME!"
    set "CUR_NAME=!NEW_NAME!"
)

set "NEW_EMAIL="
set /p "NEW_EMAIL=Correo de tu cuenta de GitHub (Enter para conservar el actual): "
if not "!NEW_EMAIL!"=="" (
    git config --global user.email "!NEW_EMAIL!"
    set "CUR_EMAIL=!NEW_EMAIL!"
)

echo.
echo Configuracion global de Git guardada:
echo   user.name  = !CUR_NAME!
echo   user.email = !CUR_EMAIL!

REM ============================================================================
REM PASO 3: PREPARAR AUTENTICACION DE GITHUB
REM ============================================================================
:PASO3
echo.
echo ============================================================================
echo   [PASO 3/4] AUTENTICACION CON GITHUB
echo ============================================================================
echo.
echo   Nota importante: GitHub NO acepta tu contrasena normal en la terminal.
echo   En Windows, al subir tu proyecto por primera vez se abrira una ventana
echo   automatica ("Sign in with your browser") para iniciar sesion facilmente.
echo.

where gh >nul 2>nul
if %ERRORLEVEL%==0 (
    echo Se detecto GitHub CLI ^(gh^) en tu equipo.
    set "RUN_GH=S"
    set /p "RUN_GH=Quieres iniciar sesion ahora con 'gh auth login'? (S/n): "
    if /i "!RUN_GH!"=="S" gh auth login
) else (
    echo Si alguna vez la terminal te pide un Personal Access Token ^(ghp_...^):
    echo   https://github.com/settings/tokens/new
    set "ABRIR_TOK=N"
    set /p "ABRIR_TOK=Quieres abrir la pagina de tokens ahora? (s/N): "
    if /i "!ABRIR_TOK!"=="S" start "" "https://github.com/settings/tokens/new"
)

REM ============================================================================
REM PASO 4: CREAR PRIMER REPOSITORIO PUBLICO Y GUARDAR CONFIGURACION
REM ============================================================================
echo.
echo ============================================================================
echo   [PASO 4/4] CREAR TU REPOSITORIO PUBLICO Y VACIO PARA GITHUB PAGES
echo ============================================================================
echo.
echo   En GitHub, crea un repositorio con estas 3 reglas:
echo     1. Nombre corto sin espacios (ej. !GH_REPO!)
echo     2. Visibilidad: PUBLIC (obligatorio en cuentas gratuitas de Pages)
echo     3. NO marques "Add a README" (dejalo vacio)
echo.
set "ABRIR_NEW=S"
set /p "ABRIR_NEW=Abrir https://github.com/new en tu navegador ahora? (S/n): "
if /i "!ABRIR_NEW!"=="S" start "" "https://github.com/new"

if not "!GH_USER!"=="" (
    if /i "!GH_REPO!"=="!GH_USER!.github.io" (
        set "PUBLIC_URL=https://!GH_USER!.github.io/"
    ) else (
        set "PUBLIC_URL=https://!GH_USER!.github.io/!GH_REPO!/"
    )
    set "REPO_URL=https://github.com/!GH_USER!/!GH_REPO!"
    set "PAGES_SETTINGS_URL=https://github.com/!GH_USER!/!GH_REPO!/settings/pages"
    call :SAVE_CONFIGURED_STATUS
    echo Cuenta sincronizada en .\%WEB_DIR%\deploy-status.json ^(!GH_USER!/!GH_REPO!^).
)

echo.
echo ============================================================================
echo   TODO LISTO PARA PUBLICAR IDEARIO DIGITAL EN GITHUB PAGES!
echo ============================================================================
echo.
if not "!GH_USER!"=="" (
    echo   Tu futura URL publica:
    echo     !PUBLIC_URL!
    echo.
)
echo   Siguiente paso:
echo     Ejecuta scripts\deploy.bat --deploy --user !GH_USER! --repo !GH_REPO!
echo     (o ejecuta scripts\deploy.bat y elige la opcion [2]).
echo ============================================================================
echo.

if exist "scripts\deploy.bat" (
    set "LANZAR_DEPLOY=N"
    set /p "LANZAR_DEPLOY=Ya creaste el repositorio vacio y quieres ejecutar deploy.bat ahora? (s/N): "
    if /i "!LANZAR_DEPLOY!"=="S" (
        if not "!GH_USER!"=="" (
            call "scripts\deploy.bat" --deploy --user "!GH_USER!" --repo "!GH_REPO!"
        ) else (
            call "scripts\deploy.bat"
        )
        goto FIN
    )
)

pause

:FIN
endlocal
exit /b 0

:SAVE_CONFIGURED_STATUS
where powershell >nul 2>nul
if %ERRORLEVEL%==0 (
    powershell -NoProfile -Command "$obj = [ordered]@{ projectName='Ideario Digital'; webDir=$env:WEB_DIR; githubUser=$env:GH_USER; repoName=$env:GH_REPO; branch='main'; port=8000; status='configured'; deployMethod='github-pages-workflow'; publicUrl=$env:PUBLIC_URL; repoUrl=$env:REPO_URL; pagesSettingsUrl=$env:PAGES_SETTINGS_URL; lastDeployAt=$null; lastCommitMessage='' }; [System.IO.File]::WriteAllText($env:STATUS_FILE, ($obj | ConvertTo-Json -Depth 4) + [Environment]::NewLine, (New-Object System.Text.UTF8Encoding($false)))"
    exit /b 0
)
(
    echo {
    echo   "projectName": "Ideario Digital",
    echo   "webDir": "!WEB_DIR!",
    echo   "githubUser": "!GH_USER!",
    echo   "repoName": "!GH_REPO!",
    echo   "branch": "main",
    echo   "port": 8000,
    echo   "status": "configured",
    echo   "deployMethod": "github-pages-workflow",
    echo   "publicUrl": "!PUBLIC_URL!",
    echo   "repoUrl": "!REPO_URL!",
    echo   "pagesSettingsUrl": "!PAGES_SETTINGS_URL!",
    echo   "lastDeployAt": null,
    echo   "lastCommitMessage": ""
    echo }
) > "%STATUS_FILE%"
exit /b 0
