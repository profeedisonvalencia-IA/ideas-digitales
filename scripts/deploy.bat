@echo off
REM ============================================================================
REM ARCHIVO: scripts\deploy.bat
REM SISTEMA: Windows (Simbolo del Sistema / CMD o doble clic)
REM PROPOSITO: Asistente integrado con .\codigo (Ideario Digital) que permite:
REM            1) Ver .\codigo en tu propia computadora (vista previa local)
REM            2) Publicar tu proyecto GRATIS en GitHub Pages, sincronizando
REM               codigo\deploy-status.json y activando GitHub Pages
REM            3) Verificar el proyecto y la configuracion (diagnostico)
REM            4) Abrir el asistente de cuenta GitHub (crear-cuenta-github.bat)
REM
REM EJEMPLOS DIRECTOS (generados tambien por la seccion "Publicar" de la web):
REM   scripts\deploy.bat --preview --port 8000
REM   scripts\deploy.bat --deploy --user tu-usuario --repo ideario-digital
REM   scripts\deploy.bat --check
REM ============================================================================

setlocal EnableDelayedExpansion
chcp 65001 >nul

REM Nos ubicamos en la carpeta raiz del proyecto (un nivel arriba de /scripts)
cd /d "%~dp0.."
set "PROJECT_ROOT=%CD%"

set "CONFIG_FILE=deploy-config.json"
set "SOURCE_FILE=.deploy-source"
set "WEB_DIR="
set "STATUS_FILE="
set "DIR_COUNT=0"

REM Valores por defecto y parseo de argumentos CLI
set "ACTION="
set "CLI_DIR="
set "CLI_USER="
set "CLI_REPO="
set "CLI_PORT="
set "CLI_MESSAGE="
set "NON_INTERACTIVE=0"

:PARSE_ARGS
if "%~1"=="" goto ARGS_DONE
if /i "%~1"=="--preview" (
    set "ACTION=preview"
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--deploy" (
    set "ACTION=deploy"
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--check" (
    set "ACTION=check"
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--setup" (
    set "ACTION=setup"
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--dir" (
    set "CLI_DIR=%~2"
    shift
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--source" (
    set "CLI_DIR=%~2"
    shift
    shift
    goto PARSE_ARGS
)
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
if /i "%~1"=="--port" (
    set "CLI_PORT=%~2"
    shift
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--message" (
    set "CLI_MESSAGE=%~2"
    shift
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--non-interactive" (
    set "NON_INTERACTIVE=1"
    shift
    goto PARSE_ARGS
)
if /i "%~1"=="--help" goto SHOW_HELP
if /i "%~1"=="-h" goto SHOW_HELP
echo [ERROR] Opcion no reconocida: %~1
echo Usa "scripts\deploy.bat --help" para ver las opciones disponibles.
exit /b 1

:SHOW_HELP
echo Uso: scripts\deploy.bat [opciones]
echo.
echo Asistente integrado para publicar sitios estaticos (HTML + CSS + JS -^> GitHub Pages):
echo   (sin opciones)        Abre el menu interactivo (permite elegir carpeta web).
echo   --preview             Inicia la vista previa local de la carpeta web elegida.
echo   --deploy              Publica en GitHub Pages y guarda la carpeta en .deploy-source.
echo   --check               Verifica archivos web, workflow, Git y autenticacion.
echo   --setup               Abre el asistente crear-cuenta-github.bat.
echo   --dir ^<carpeta^>       Carpeta con index.html, styles.css y app.js (ej. codigo, codigo1, .).
echo   --user ^<usuario^>      Usuario de GitHub (ej. ana-dev).
echo   --repo ^<repositorio^>  Nombre del repositorio (ej. ideario-digital).
echo   --port ^<puerto^>       Puerto para vista previa local (por defecto: 8000).
echo   --message "^<texto^>"   Mensaje del commit para Git.
echo   --non-interactive     Ejecuta sin pausas interactivas.
echo   -h, --help            Muestra esta ayuda.
endlocal
exit /b 0

:ARGS_DONE
call :RESOLVE_WEB_DIR
if not !ERRORLEVEL!==0 (
    if "!NON_INTERACTIVE!"=="0" pause
    exit /b 1
)

REM Cargamos configuracion guardada desde deploy-config.json o deploy-status.json
set "CFG_USER="
set "CFG_REPO=ideario-digital"
set "CFG_PORT=8000"
set "CFG_MESSAGE="

call :LOAD_CONFIG_FILE "%CONFIG_FILE%"
call :LOAD_CONFIG_FILE "!STATUS_FILE!"

if not "!CLI_USER!"=="" set "CFG_USER=!CLI_USER!"
if not "!CLI_REPO!"=="" set "CFG_REPO=!CLI_REPO!"
if not "!CLI_PORT!"=="" set "CFG_PORT=!CLI_PORT!"
if not "!CLI_MESSAGE!"=="" set "CFG_MESSAGE=!CLI_MESSAGE!"

if /i "!ACTION!"=="preview" goto LOCAL_PREVIEW
if /i "!ACTION!"=="deploy" goto DEPLOY_GITHUB
if /i "!ACTION!"=="check" goto RUN_CHECK
if /i "!ACTION!"=="setup" goto RUN_SETUP

:MENU
cls
echo ============================================================================
echo   ASISTENTE DE DEPLOY — Windows (.bat)
echo ============================================================================
echo.
echo   Carpeta del proyecto: %CD%
echo   Carpeta web activa:   .\!WEB_DIR!\ (index.html)
if !DIR_COUNT! GTR 1 echo   Carpetas disponibles: !DIR_LIST_TEXT!
if not "!CFG_USER!"=="" echo   Configuracion activa: !CFG_USER!/!CFG_REPO!
echo.
echo   Que deseas hacer hoy?
echo.
echo   [1] Ver .\!WEB_DIR! en local (probar en tu navegador antes de publicar)
echo   [2] Publicar GRATIS en GitHub Pages y obtener mi URL publica
echo   [3] Cambiar carpeta de codigo web (actual: .\!WEB_DIR!)
echo   [4] Verificar proyecto y configuracion (diagnostico)
echo   [5] Crear/configurar cuenta de GitHub (asistente paso a paso)
echo   [6] Salir
echo.
set /p "OPCION=Escribe 1, 2, 3, 4, 5 o 6 y presiona Enter: "

if "%OPCION%"=="1" goto LOCAL_PREVIEW
if "%OPCION%"=="2" goto DEPLOY_GITHUB
if "%OPCION%"=="3" (
    call :SELECT_WEB_DIR
    goto MENU
)
if "%OPCION%"=="4" goto RUN_CHECK
if "%OPCION%"=="5" goto RUN_SETUP
if "%OPCION%"=="6" goto FIN

echo.
echo Opcion no valida. Intenta de nuevo.
timeout /t 2 >nul
goto MENU

REM ============================================================================
REM OPCION 1: VISTA PREVIA LOCAL
REM ============================================================================
:LOCAL_PREVIEW
if "!NON_INTERACTIVE!"=="0" if "!CLI_DIR!"=="" if !DIR_COUNT! GTR 1 (
    call :SELECT_WEB_DIR
)
echo.
echo --- Iniciando vista previa local (.\!WEB_DIR!) ---
where python >nul 2>nul
if %ERRORLEVEL%==0 (
    echo Se detecto Python. Sirviendo .\!WEB_DIR! en http://localhost:!CFG_PORT! ...
    echo (Presiona Ctrl + C en esta ventana cuando quieras detener el servidor)
    start "" "http://localhost:!CFG_PORT!"
    pushd "!WEB_DIR!"
    python -m http.server !CFG_PORT!
    popd
    goto FIN
)

where py >nul 2>nul
if %ERRORLEVEL%==0 (
    echo Se detecto Python ^(py^). Sirviendo .\!WEB_DIR! en http://localhost:!CFG_PORT! ...
    echo (Presiona Ctrl + C en esta ventana cuando quieras detener el servidor)
    start "" "http://localhost:!CFG_PORT!"
    pushd "!WEB_DIR!"
    py -m http.server !CFG_PORT!
    popd
    goto FIN
)

echo Python no esta instalado; abriendo !WEB_DIR!\index.html directamente en tu navegador...
start "" "%CD%\!WEB_DIR!\index.html"
echo.
echo Listo! Recuerda que "file:///" solo se ve en tu PC.
echo Cuando quieras compartirla con otros, vuelve y elige la opcion [2].
if "!NON_INTERACTIVE!"=="0" pause
if "!ACTION!"=="" goto MENU
goto FIN

REM ============================================================================
REM OPCION 4: DIAGNOSTICO DEL PROYECTO
REM ============================================================================
:RUN_CHECK
echo.
echo ============================================================================
echo   DIAGNOSTICO DE INTEGRACION Y DEPLOY — Ideario Digital
echo ============================================================================
echo   Carpeta raiz:        %CD%
echo   Carpeta web activa:  .\!WEB_DIR!\
if !DIR_COUNT! GTR 0 echo   Carpetas detectadas: !DIR_LIST_TEXT!
echo.
set "CHECK_ERR=0"
if exist "!WEB_DIR!\index.html" (
    echo   [OK] !WEB_DIR!\index.html
) else (
    echo   [FALTA] !WEB_DIR!\index.html
    set "CHECK_ERR=1"
)
for %%F in (styles.css app.js) do (
    if exist "!WEB_DIR!\%%F" (
        echo   [OK] !WEB_DIR!\%%F
    ) else (
        echo   [INFO] No se encontro !WEB_DIR!\%%F ^(opcional^)
    )
)
if exist "%SOURCE_FILE%" (
    for /f "usebackq delims=" %%s in ("%SOURCE_FILE%") do echo   [OK] .deploy-source -^> %%s
) else (
    echo   [INFO] .deploy-source se creara automaticamente al seleccionar o publicar
)
if exist ".github\workflows\deploy-pages.yml" (
    echo   [OK] .github\workflows\deploy-pages.yml ^(publica .\!WEB_DIR! automaticamente^)
) else (
    echo   [AVISO] No se encontro .github\workflows\deploy-pages.yml
)
if exist "index.html" (
    echo   [OK] index.html raiz ^(redireccion de respaldo a .\codigo\^)
) else (
    echo   [AVISO] No se encontro index.html de respaldo en la raiz
)
if exist ".nojekyll" (
    echo   [OK] .nojekyll presente
) else (
    echo   [AVISO] Falta .nojekyll ^(se creara automaticamente al publicar^)
)
echo.
where git >nul 2>nul
if %ERRORLEVEL%==0 (
    for /f "delims=" %%v in ('git --version') do echo   [OK] Git instalado: %%v
) else (
    echo   [ERROR] Git no esta instalado
    set "CHECK_ERR=1"
)
where python >nul 2>nul
if %ERRORLEVEL%==0 (
    echo   [OK] Python disponible para vista previa local
) else (
    where py >nul 2>nul
    if %ERRORLEVEL%==0 (
        echo   [OK] Python ^(py^) disponible para vista previa local
    ) else (
        echo   [AVISO] Python no detectado ^(se abrira archivo local^)
    )
)
set "CHECK_REMOTE="
for /f "delims=" %%i in ('git remote get-url origin 2^>nul') do set "CHECK_REMOTE=%%i"
if not "!CHECK_REMOTE!"=="" (
    echo !CHECK_REMOTE! | findstr "@" >nul
    if !ERRORLEVEL!==0 (
        echo !CHECK_REMOTE! | findstr /i "^git@" >nul
        if not !ERRORLEVEL!==0 (
            echo   [ERROR] Remoto Git 'origin' contiene un correo o usuario invalido: !CHECK_REMOTE!
            echo           Corrige con: scripts\deploy.bat --deploy --user ^<tu-usuario^> --repo ideario-digital
            set "CHECK_ERR=1"
        ) else (
            echo   [OK] Remoto Git 'origin': !CHECK_REMOTE!
        )
    ) else (
        echo   [OK] Remoto Git 'origin': !CHECK_REMOTE!
    )
) else (
    echo   [INFO] Remoto Git 'origin' aun no configurado
)
echo.
if "!CHECK_ERR!"=="0" (
    echo Resultado: Proyecto listo para vista previa y publicacion en GitHub Pages.
) else (
    echo Resultado: Hay requisitos faltantes. Revisa los mensajes de arriba.
)
if "!ACTION!"=="" (
    pause
    goto MENU
)
endlocal & exit /b !CHECK_ERR!

REM ============================================================================
REM OPCION 4: ASISTENTE DE CUENTA GITHUB
REM ============================================================================
:RUN_SETUP
if exist "scripts\crear-cuenta-github.bat" (
    call "scripts\crear-cuenta-github.bat"
    goto FIN
)
echo [ERROR] No se encontro scripts\crear-cuenta-github.bat
if "!NON_INTERACTIVE!"=="0" pause
exit /b 1

REM ============================================================================
REM OPCION 2: DEPLOY GRATIS EN GITHUB PAGES
REM ============================================================================
:DEPLOY_GITHUB
if "!NON_INTERACTIVE!"=="0" if "!CLI_DIR!"=="" if !DIR_COUNT! GTR 1 (
    call :SELECT_WEB_DIR
)
echo.
echo ============================================================================
echo   PASO A PASO: PUBLICAR .\!WEB_DIR! GRATIS EN GITHUB PAGES
echo ============================================================================
echo.

if not exist "!WEB_DIR!\index.html" (
    echo [ERROR] Falta !WEB_DIR!\index.html ^(archivo principal obligatorio^)
    if "!NON_INTERACTIVE!"=="0" pause
    exit /b 1
)

where git >nul 2>nul
if not %ERRORLEVEL%==0 (
    echo [ERROR] No se encontro "git" instalado en tu Windows.
    echo   1. Descarga Git gratis en: https://git-scm.com/downloads
    echo   2. Instalalo dejando todo en "Siguiente"
    echo   3. Cierra esta ventana y vuelve a ejecutar scripts\deploy.bat
    if "!NON_INTERACTIVE!"=="0" pause
    exit /b 1
)

if not exist ".nojekyll" type nul > ".nojekyll"

if not exist ".git" (
    echo [1/6] Inicializando repositorio Git local...
    git init -b main >nul 2>nul
    if not %ERRORLEVEL%==0 (
        git init
        git checkout -b main
    )
) else (
    echo [1/6] Repositorio Git ya existente. Asegurando rama "main"...
    git branch -M main
)

set "GIT_NAME="
set "GIT_EMAIL="
for /f "delims=" %%i in ('git config user.name 2^>nul') do set "GIT_NAME=%%i"
for /f "delims=" %%i in ('git config user.email 2^>nul') do set "GIT_EMAIL=%%i"

if "!GIT_NAME!"=="" (
    if "!NON_INTERACTIVE!"=="1" (
        echo [ERROR] Falta configurar 'git config user.name'.
        exit /b 1
    )
    echo.
    echo Parece ser tu primera vez usando Git en esta PC.
    set /p "NEW_NAME=Escribe tu nombre (ej. Ana Perez): "
    git config user.name "!NEW_NAME!"
)
if "!GIT_EMAIL!"=="" (
    if "!NON_INTERACTIVE!"=="1" (
        echo [ERROR] Falta configurar 'git config user.email'.
        exit /b 1
    )
    set /p "NEW_EMAIL=Escribe tu correo de GitHub: "
    git config user.email "!NEW_EMAIL!"
)

set "GH_READY=0"
set "GH_AUTH_USER="
where gh >nul 2>nul
if %ERRORLEVEL%==0 (
    gh auth status >nul 2>nul
    if %ERRORLEVEL%==0 (
        set "GH_READY=1"
        call :DETECT_GH_USER
    )
)

set "REMOTE_URL="
for /f "delims=" %%i in ('git remote get-url origin 2^>nul') do set "REMOTE_URL=%%i"

set "GH_USER=!CFG_USER!"
set "GH_REPO=!CFG_REPO!"
if not "!GH_USER!"=="" (
    call :VALIDATE_GH_USER "!GH_USER!" 1
    if not !ERRORLEVEL!==0 set "GH_USER="
)
if "!GH_USER!"=="" if not "!GH_AUTH_USER!"=="" set "GH_USER=!GH_AUTH_USER!"

if "!REMOTE_URL!"=="" (
    echo.
    echo [2/6] Conectando tu proyecto con GitHub...
    if "!NON_INTERACTIVE!"=="0" (
        if not "!GH_READY!"=="1" (
            echo Antes de continuar, crea un repositorio PUBLICO y VACIO en https://github.com/new
            echo (No marques "Add a README"^).
            echo.
        )
        if not "!GH_AUTH_USER!"=="" (
            echo Usuario detectado automaticamente desde GitHub CLI ^(gh^): !GH_AUTH_USER!
        )
    )

    call :ASK_VALID_USER_REPO
    if not !ERRORLEVEL!==0 (
        if "!NON_INTERACTIVE!"=="0" pause
        exit /b 1
    )

    if "!GH_READY!"=="1" if "!NON_INTERACTIVE!"=="0" (
        call :ENSURE_GH_REPO
        if not !ERRORLEVEL!==0 (
            pause
            exit /b 1
        )
    )

    set "REMOTE_URL=https://github.com/!GH_USER!/!GH_REPO!.git"
    git remote add origin "!REMOTE_URL!"
    echo Repositorio remoto configurado: !REMOTE_URL!
) else (
    echo [2/6] Repositorio remoto ya configurado: !REMOTE_URL!
    set "REM_USER="
    set "REM_REPO="
    echo !REMOTE_URL! | findstr /i "github.com" >nul
    if !ERRORLEVEL!==0 (
        set "CLEAN_URL=!REMOTE_URL:https://github.com/=!"
        set "CLEAN_URL=!CLEAN_URL:http://github.com/=!"
        set "CLEAN_URL=!CLEAN_URL:git@github.com:=!"
        set "CLEAN_URL=!CLEAN_URL:.git=!"
        for /f "tokens=1,2 delims=/" %%a in ("!CLEAN_URL!") do (
            if not "%%a"=="" set "REM_USER=%%a"
            if not "%%b"=="" set "REM_REPO=%%b"
        )
    )
    if not "!CLI_USER!"=="" (
        set "GH_USER=!CLI_USER!"
        if not "!CLI_REPO!"=="" (
            set "GH_REPO=!CLI_REPO!"
        ) else if not "!REM_REPO!"=="" (
            set "GH_REPO=!REM_REPO!"
        )
        call :VALIDATE_GH_USER "!GH_USER!" 0
        if not !ERRORLEVEL!==0 (
            if "!NON_INTERACTIVE!"=="0" pause
            exit /b 1
        )
        call :VALIDATE_GH_REPO "!GH_REPO!" 0
        if not !ERRORLEVEL!==0 (
            if "!NON_INTERACTIVE!"=="0" pause
            exit /b 1
        )
        if "!GH_READY!"=="1" if "!NON_INTERACTIVE!"=="0" (
            call :ENSURE_GH_REPO
            if not !ERRORLEVEL!==0 (
                pause
                exit /b 1
            )
        )
        set "REMOTE_URL=https://github.com/!GH_USER!/!GH_REPO!.git"
        git remote set-url origin "!REMOTE_URL!"
        echo Remoto actualizado con tus parametros: !REMOTE_URL!
    ) else (
        set "GH_USER=!REM_USER!"
        set "GH_REPO=!REM_REPO!"
        call :VALIDATE_GH_USER "!GH_USER!" 0
        if not !ERRORLEVEL!==0 (
            echo [AVISO] El remoto actual 'origin' contiene un usuario invalido ^(!REMOTE_URL!^).
            if "!NON_INTERACTIVE!"=="1" (
                echo Corrige ejecutando: scripts\deploy.bat --deploy --user ^<tu-usuario^> --repo !REM_REPO!
                exit /b 1
            )
            set "GH_USER=!GH_AUTH_USER!"
            if "!GH_REPO!"=="" set "GH_REPO=ideario-digital"
            call :ASK_VALID_USER_REPO
            if not !ERRORLEVEL!==0 (
                pause
                exit /b 1
            )
            if "!GH_READY!"=="1" (
                call :ENSURE_GH_REPO
                if not !ERRORLEVEL!==0 (
                    pause
                    exit /b 1
                )
            )
            set "REMOTE_URL=https://github.com/!GH_USER!/!GH_REPO!.git"
            git remote set-url origin "!REMOTE_URL!"
            echo Remoto corregido: !REMOTE_URL!
        )
    )
)

REM Calculamos la URL publica final de GitHub Pages
if /i "!GH_REPO!"=="!GH_USER!.github.io" (
    set "PUBLIC_URL=https://!GH_USER!.github.io/"
) else (
    set "PUBLIC_URL=https://!GH_USER!.github.io/!GH_REPO!/"
)
set "REPO_URL=https://github.com/!GH_USER!/!GH_REPO!"
set "PAGES_SETTINGS_URL=https://github.com/!GH_USER!/!GH_REPO!/settings/pages"

set "DEPLOY_METHOD=github-pages-branch"
if exist ".github\workflows\deploy-pages.yml" set "DEPLOY_METHOD=github-pages-workflow"

set "COMMIT_MSG=!CFG_MESSAGE!"
if "!COMMIT_MSG!"=="" (
    if "!NON_INTERACTIVE!"=="1" (
        set "COMMIT_MSG=Publicar Ideario Digital en GitHub Pages"
    ) else (
        set /p "COMMIT_MSG=Mensaje breve para este cambio (Enter para usar uno automatico): "
        if "!COMMIT_MSG!"=="" set "COMMIT_MSG=Publicar Ideario Digital en GitHub Pages"
    )
)

echo.
echo [3/6] Guardando carpeta web activa ('!WEB_DIR!') en .deploy-source...
> "%SOURCE_FILE%" echo !WEB_DIR!
if exist "!STATUS_FILE!" (
    echo       Sincronizando metadatos de publicacion en !WEB_DIR!\deploy-status.json...
    call :WRITE_DEPLOY_STATUS
) else if /i "!WEB_DIR!"=="codigo" (
    echo       Sincronizando metadatos de publicacion en !WEB_DIR!\deploy-status.json...
    call :WRITE_DEPLOY_STATUS
)

echo [4/6] Preparando archivos y guardando cambios (git add + git commit)...
git add .

git diff --cached --quiet
if %ERRORLEVEL%==0 (
    echo No hay cambios nuevos pendientes de guardar. Continuando con el envio...
) else (
    git commit -m "!COMMIT_MSG!"
)

echo.
echo [5/6] Subiendo tu proyecto a GitHub (git push -u origin main)...
echo (Si se abre una ventana del navegador para iniciar sesion en GitHub, aceptala)
git push -u origin main
if not %ERRORLEVEL%==0 (
    echo.
    echo [ERROR] No se pudo subir el codigo a GitHub ^(!REMOTE_URL!^).
    if "!GH_READY!"=="1" if not "!GH_AUTH_USER!"=="" (
        if /i not "!GH_USER!"=="!GH_AUTH_USER!" (
            echo Causa probable: tu sesion de 'gh' pertenece a '!GH_AUTH_USER!', no a '!GH_USER!'.
            echo   Corrige con: scripts\deploy.bat --deploy --user !GH_AUTH_USER! --repo !GH_REPO!
        )
    )
    echo.
    echo Verifica que:
    echo   1. El repositorio "!GH_REPO!" exista en https://github.com/!GH_USER!/!GH_REPO! ^(publico y vacio^)
    echo   2. El usuario "!GH_USER!" sea tu apodo de GitHub ^(NO tu correo electronico^)
    echo   3. Hayas iniciado sesion correctamente ^('gh auth login' o Token HTTPS^)
    echo   4. Para cambiar usuario o repo: scripts\deploy.bat --deploy --user ^<tu-usuario^> --repo ^<tu-repo^>
    echo   5. Si el repo ya tenia archivos ^(ej. README^), ejecuta antes: git pull --rebase origin main
    if "!NON_INTERACTIVE!"=="0" pause
    exit /b 1
)

set "PAGES_NOTE=Activalo manualmente en Settings -^> Pages si es tu primer deploy."
if "!GH_READY!"=="1" (
    echo.
    echo [6/6] Activando GitHub Pages automaticamente con GitHub CLI ^(gh^)...
    if "!DEPLOY_METHOD!"=="github-pages-workflow" (
        gh api -X POST "repos/!GH_USER!/!GH_REPO!/pages" -f "build_type=workflow" >nul 2>nul
        if not !ERRORLEVEL!==0 gh api -X PUT "repos/!GH_USER!/!GH_REPO!/pages" -f "build_type=workflow" >nul 2>nul
        if !ERRORLEVEL!==0 (
            set "PAGES_NOTE=Activado automaticamente con GitHub Actions ^(publicando .\%WEB_DIR%^)."
        ) else (
            gh api -X POST "repos/!GH_USER!/!GH_REPO!/pages" -f "source[branch]=main" -f "source[path]=/" >nul 2>nul
            if !ERRORLEVEL!==0 set "PAGES_NOTE=Activado automaticamente desde rama main ^(/ root^)."
        )
    ) else (
        gh api -X POST "repos/!GH_USER!/!GH_REPO!/pages" -f "source[branch]=main" -f "source[path]=/" >nul 2>nul
        if !ERRORLEVEL!==0 set "PAGES_NOTE=Activado automaticamente desde rama main ^(/ root^)."
    )
) else (
    echo [6/6] Finalizando registro local de tu URL publica...
)

(
    echo Tu URL publica de Ideario Digital:
    echo !PUBLIC_URL!
    echo.
    echo Repositorio en GitHub:
    echo !REPO_URL!
    echo.
    echo Configuracion de GitHub Pages:
    echo !PAGES_SETTINGS_URL!
) > "MI-URL-PUBLICA.txt"

echo|set /p="!PUBLIC_URL!" | clip

echo.
echo ============================================================================
echo   LISTO! IDEARIO DIGITAL YA ESTA EN GITHUB
echo ============================================================================
echo.
echo   Tu direccion URL publica sera:
echo     !PUBLIC_URL!
echo.
echo   - Carpeta web publicada:   .\!WEB_DIR! ^(guardada en .deploy-source^)
echo   - Estado GitHub Pages:     !PAGES_NOTE!
echo   - Ya la copiamos a tu portapapeles (puedes pegarla con Ctrl + V).
echo   - Tambien quedo guardada en: MI-URL-PUBLICA.txt
if exist "!STATUS_FILE!" echo   - Web sincronizada en:       !WEB_DIR!\deploy-status.json
echo.
echo   SI ES TU PRIMERA VEZ SIN 'gh', ACTIVA GITHUB PAGES EN 10 SEGUNDOS:
echo     1. Abre: !PAGES_SETTINGS_URL!
echo     2. En "Build and deployment -> Source", elige "GitHub Actions" (recomendado)
echo        o "Deploy from a branch" ("main" + "/ (root)").
echo     3. Espera 1-2 minutos y abre tu URL publica para verla y compartirla!
echo ============================================================================
echo.
if "!NON_INTERACTIVE!"=="0" (
    set /p "ABRIR=Quieres abrir la pagina de configuracion de Pages en tu navegador? (s/N): "
    if /i "!ABRIR!"=="S" start "" "!PAGES_SETTINGS_URL!"
    pause
)

:FIN
echo.
echo Hasta pronto! Revisa GUIA-DEPLOY.md si necesitas ayuda adicional.
endlocal
exit /b 0

REM ============================================================================
REM SUBRUTINAS AUXILIARES (selector de carpeta web, validacion y JSON)
REM ============================================================================
:DISCOVER_WEB_DIRS
set "DIR_COUNT=0"
set "DIR_LIST_TEXT="
for /d %%D in (*) do (
    set "CAND=%%D"
    if /i not "!CAND!"=="scripts" if /i not "!CAND!"=="documentos" if /i not "!CAND!"=="node_modules" (
        if not "!CAND:~0,1!"=="." (
            if exist "!CAND!\index.html" (
                set /a DIR_COUNT+=1
                set "DIR_OPT_!DIR_COUNT!=!CAND!"
                if "!DIR_LIST_TEXT!"=="" (
                    set "DIR_LIST_TEXT=!CAND!"
                ) else (
                    set "DIR_LIST_TEXT=!DIR_LIST_TEXT!, !CAND!"
                )
            )
        )
    )
)
if exist "index.html" (
    set /a DIR_COUNT+=1
    set "DIR_OPT_!DIR_COUNT!=."
    if "!DIR_LIST_TEXT!"=="" (
        set "DIR_LIST_TEXT=."
    ) else (
        set "DIR_LIST_TEXT=!DIR_LIST_TEXT!, ."
    )
)
exit /b 0

:RESOLVE_WEB_DIR
call :DISCOVER_WEB_DIRS
if not "!CLI_DIR!"=="" (
    set "TRY_DIR=!CLI_DIR!"
    set "TRY_DIR=!TRY_DIR:./=!"
    set "TRY_DIR=!TRY_DIR:.\=!"
    if exist "!TRY_DIR!\index.html" (
        set "WEB_DIR=!TRY_DIR!"
        set "STATUS_FILE=!WEB_DIR!\deploy-status.json"
        exit /b 0
    )
    echo [ERROR] La carpeta '!CLI_DIR!' no existe o no contiene 'index.html'.
    if !DIR_COUNT! GTR 0 echo Carpetas validas detectadas: !DIR_LIST_TEXT!
    exit /b 1
)
if exist "%SOURCE_FILE%" (
    for /f "usebackq delims=" %%s in ("%SOURCE_FILE%") do (
        if exist "%%s\index.html" (
            set "WEB_DIR=%%s"
            set "STATUS_FILE=!WEB_DIR!\deploy-status.json"
            exit /b 0
        )
    )
)
if exist "codigo\index.html" (
    set "WEB_DIR=codigo"
    set "STATUS_FILE=codigo\deploy-status.json"
    exit /b 0
)
if !DIR_COUNT! GTR 0 (
    set "WEB_DIR=!DIR_OPT_1!"
    set "STATUS_FILE=!WEB_DIR!\deploy-status.json"
    exit /b 0
)
echo [ERROR] No se encontro ninguna carpeta con 'index.html' en: %CD%
exit /b 1

:SELECT_WEB_DIR
call :DISCOVER_WEB_DIRS
echo.
echo Carpetas de codigo web detectadas ^(con index.html^):
for /l %%i in (1,1,!DIR_COUNT!) do (
    set "ITEM=!DIR_OPT_%%i!"
    if /i "!ITEM!"=="!WEB_DIR!" (
        echo   [%%i] !ITEM!  ^(actual^)
    ) else (
        echo   [%%i] !ITEM!
    )
)
echo   Tambien puedes escribir el nombre de cualquier subcarpeta ^(ej. codigo1^).
echo.
:LOOP_WEB_DIR
set "DIR_CHOICE="
set /p "DIR_CHOICE=Carpeta a usar [!WEB_DIR!] (numero, nombre o Enter para mantener): "
if "!DIR_CHOICE!"=="" exit /b 0
set "CHOSEN_DIR=!DIR_CHOICE!"
for /l %%i in (1,1,!DIR_COUNT!) do (
    if "!DIR_CHOICE!"=="%%i" set "CHOSEN_DIR=!DIR_OPT_%%i!"
)
set "CHOSEN_DIR=!CHOSEN_DIR:./=!"
set "CHOSEN_DIR=!CHOSEN_DIR:.\=!"
if exist "!CHOSEN_DIR!\index.html" (
    set "WEB_DIR=!CHOSEN_DIR!"
    set "STATUS_FILE=!WEB_DIR!\deploy-status.json"
    > "%SOURCE_FILE%" echo !WEB_DIR!
    echo Carpeta web activa: .\!WEB_DIR!
    exit /b 0
)
echo [ERROR] No se encontro '!CHOSEN_DIR!\index.html'. Escribe una carpeta valida.
goto LOOP_WEB_DIR

:DETECT_GH_USER
for /f "delims=" %%u in ('gh api user --jq .login 2^>nul') do set "GH_AUTH_USER=%%u"
exit /b 0

:VALIDATE_GH_USER
set "VAL_U=%~1"
set "VAL_QUIET=%~2"
if "!VAL_U!"=="" (
    if not "!VAL_QUIET!"=="1" echo [ERROR] El usuario de GitHub no puede estar vacio.
    exit /b 1
)
echo !VAL_U! | findstr "@" >nul
if !ERRORLEVEL!==0 (
    if not "!VAL_QUIET!"=="1" (
        echo.
        echo [ERROR] '!VAL_U!' parece un correo electronico, no un usuario de GitHub.
        echo   -^> Escribe tu apodo de GitHub ^(el que aparece en https://github.com/tu-usuario, sin '@' ni dominio^).
        if not "!GH_AUTH_USER!"=="" echo   Sugerencia: tu sesion activa en GitHub CLI ^(gh^) es '!GH_AUTH_USER!'.
        echo.
    )
    exit /b 1
)
echo !VAL_U! | findstr /r "^[A-Za-z0-9][A-Za-z0-9-]*$" >nul
if not !ERRORLEVEL!==0 (
    if not "!VAL_QUIET!"=="1" (
        echo.
        echo [ERROR] '!VAL_U!' no es un usuario valido de GitHub.
        echo   -^> Usa solo letras, numeros y guiones simples ^(sin espacios, puntos ni '@'^).
        if not "!GH_AUTH_USER!"=="" echo   Sugerencia: tu sesion activa en GitHub CLI ^(gh^) es '!GH_AUTH_USER!'.
        echo.
    )
    exit /b 1
)
exit /b 0

:VALIDATE_GH_REPO
set "VAL_R=%~1"
set "VAL_QUIET=%~2"
if "!VAL_R!"=="" (
    if not "!VAL_QUIET!"=="1" echo [ERROR] El nombre del repositorio no puede estar vacio.
    exit /b 1
)
echo !VAL_R! | findstr /r "^[A-Za-z0-9._-][A-Za-z0-9._-]*$" >nul
if not !ERRORLEVEL!==0 (
    if not "!VAL_QUIET!"=="1" (
        echo.
        echo [ERROR] '!VAL_R!' no es un nombre de repositorio valido en GitHub.
        echo   -^> Usa solo letras, numeros, puntos, guiones ^(-^) o guiones bajos ^(_^), sin espacios ni '/'.
        echo.
    )
    exit /b 1
)
exit /b 0

:ASK_VALID_USER_REPO
if "!NON_INTERACTIVE!"=="1" (
    call :VALIDATE_GH_USER "!GH_USER!" 0
    if not !ERRORLEVEL!==0 exit /b 1
    call :VALIDATE_GH_REPO "!GH_REPO!" 0
    if not !ERRORLEVEL!==0 exit /b 1
    exit /b 0
)
:LOOP_USER
if not "!GH_USER!"=="" (
    set "INPUT_USER="
    set /p "INPUT_USER=Usuario de GitHub (NO tu correo) [!GH_USER!]: "
    if not "!INPUT_USER!"=="" set "GH_USER=!INPUT_USER!"
) else (
    set /p "GH_USER=Escribe tu usuario de GitHub (NO tu correo; ej. ana-dev): "
)
call :VALIDATE_GH_USER "!GH_USER!" 0
if not !ERRORLEVEL!==0 (
    set "GH_USER=!GH_AUTH_USER!"
    goto LOOP_USER
)
:LOOP_REPO
set "INPUT_REPO="
set /p "INPUT_REPO=Nombre de tu repositorio [!GH_REPO!]: "
if not "!INPUT_REPO!"=="" set "GH_REPO=!INPUT_REPO!"
call :VALIDATE_GH_REPO "!GH_REPO!" 0
if not !ERRORLEVEL!==0 (
    set "GH_REPO=ideario-digital"
    goto LOOP_REPO
)
exit /b 0

:ENSURE_GH_REPO
gh repo view "!GH_USER!/!GH_REPO!" >nul 2>nul
if !ERRORLEVEL!==0 (
    echo El repositorio '!GH_USER!/!GH_REPO!' ya existe en GitHub. Lo conectaremos directamente.
    exit /b 0
)
if not "!GH_AUTH_USER!"=="" (
    if /i not "!GH_USER!"=="!GH_AUTH_USER!" (
        echo [AVISO] Estas autenticado en 'gh' como '!GH_AUTH_USER!', pero indicaste '!GH_USER!'.
    )
)
set "CREATE_GH=S"
set /p "CREATE_GH=Se detecto GitHub CLI autenticado. Crear repo publico '!GH_USER!/!GH_REPO!' automaticamente? (S/n): "
if /i "!CREATE_GH!"=="N" exit /b 0
gh repo create "!GH_USER!/!GH_REPO!" --public
if not !ERRORLEVEL!==0 (
    echo.
    echo [ERROR] No se pudo crear el repositorio '!GH_USER!/!GH_REPO!' en GitHub.
    echo Verifica que '!GH_USER!' sea tu usuario real de GitHub o crealo manualmente en https://github.com/new
    exit /b 1
)
exit /b 0

:LOAD_CONFIG_FILE
if not exist "%~1" exit /b 0
where powershell >nul 2>nul
if %ERRORLEVEL%==0 (
    for /f "usebackq tokens=1,* delims==" %%A in (`powershell -NoProfile -Command "try { $j = Get-Content -Raw -Encoding UTF8 '%~1' | ConvertFrom-Json; if ($j.githubUser) { 'U=' + $j.githubUser }; if ($j.repoName) { 'R=' + $j.repoName }; if ($j.port) { 'P=' + $j.port }; if ($j.commitMessage) { 'M=' + $j.commitMessage } elseif ($j.lastCommitMessage) { 'M=' + $j.lastCommitMessage } } catch {}"`) do (
        if "%%A"=="U" if "!CFG_USER!"=="" set "CFG_USER=%%B"
        if "%%A"=="R" if "!CFG_REPO!"=="ideario-digital" set "CFG_REPO=%%B"
        if "%%A"=="P" if "!CFG_PORT!"=="8000" set "CFG_PORT=%%B"
        if "%%A"=="M" if "!CFG_MESSAGE!"=="" set "CFG_MESSAGE=%%B"
    )
)
exit /b 0

:WRITE_DEPLOY_STATUS
where powershell >nul 2>nul
if %ERRORLEVEL%==0 (
    powershell -NoProfile -Command "$obj = [ordered]@{ projectName='Ideario Digital'; webDir=$env:WEB_DIR; githubUser=$env:GH_USER; repoName=$env:GH_REPO; branch='main'; port=[int]$env:CFG_PORT; status='deployed'; deployMethod=$env:DEPLOY_METHOD; publicUrl=$env:PUBLIC_URL; repoUrl=$env:REPO_URL; pagesSettingsUrl=$env:PAGES_SETTINGS_URL; lastDeployAt=(Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'); lastCommitMessage=$env:COMMIT_MSG }; [System.IO.File]::WriteAllText($env:STATUS_FILE, ($obj | ConvertTo-Json -Depth 4) + [Environment]::NewLine, (New-Object System.Text.UTF8Encoding($false)))"
    exit /b 0
)
(
    echo {
    echo   "projectName": "Ideario Digital",
    echo   "webDir": "!WEB_DIR!",
    echo   "githubUser": "!GH_USER!",
    echo   "repoName": "!GH_REPO!",
    echo   "branch": "main",
    echo   "port": !CFG_PORT!,
    echo   "status": "deployed",
    echo   "deployMethod": "!DEPLOY_METHOD!",
    echo   "publicUrl": "!PUBLIC_URL!",
    echo   "repoUrl": "!REPO_URL!",
    echo   "pagesSettingsUrl": "!PAGES_SETTINGS_URL!",
    echo   "lastDeployAt": null,
    echo   "lastCommitMessage": "!COMMIT_MSG!"
    echo }
) > "%STATUS_FILE%"
exit /b 0
