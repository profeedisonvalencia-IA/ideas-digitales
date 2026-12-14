<#
================================================================================
ARCHIVO: scripts\deploy.ps1
SISTEMA: Windows PowerShell (5.1 y PowerShell 7+)
PROPÓSITO: Asistente integrado con .\codigo (Ideario Digital) que permite:
           1) Levantar vista previa local de .\codigo en tu navegador
           2) Publicar GRATIS en GitHub Pages, sincronizando deploy-status.json,
              activando el workflow de .\codigo, copiando tu URL al portapapeles
              y guardándola en MI-URL-PUBLICA.txt
           3) Ejecutar diagnóstico del proyecto y herramientas instaladas
           4) Lanzar el asistente crear-cuenta-github.ps1

CÓMO EJECUTARLO SI WINDOWS BLOQUEA SCRIPTS LOCALES:
  powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1

EJEMPLOS DIRECTOS (generados también por la sección "Publicar" de la web):
  powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action preview -Port 8000
  powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action deploy -User tu-usuario -Repo ideario-digital
  powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action check
================================================================================
#>

param(
    [ValidateSet("", "preview", "deploy", "check", "setup")]
    [string]$Action = "",
    [string]$User = "",
    [string]$Repo = "",
    [int]$Port = 0,
    [string]$Message = "",
    [switch]$NonInteractive,
    [switch]$Help
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

if ($Help) {
    Write-Host @"
Uso: powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 [parámetros]

Asistente integrado para Ideario Digital (.\codigo -> GitHub Pages):
  (sin parámetros)     Abre el menú interactivo.
  -Action preview      Inicia la vista previa local de .\codigo.
  -Action deploy       Publica el proyecto en GitHub Pages y actualiza deploy-status.json.
  -Action check        Verifica archivos web, workflow, Git y autenticación.
  -Action setup        Abre el asistente crear-cuenta-github.ps1.
  -User <usuario>      Usuario de GitHub (ej. ana-dev).
  -Repo <repositorio>  Nombre del repositorio (ej. ideario-digital).
  -Port <puerto>       Puerto para vista previa local (por defecto: 8000).
  -Message "<texto>"   Mensaje del commit para Git.
  -NonInteractive      Usa los parámetros/configuración sin pausas interactivas.
  -Help                Muestra esta ayuda.
"@
    exit 0
}

# ------------------------------------------------------------------------------
# 1. UBICARNOS EN LA CARPETA RAÍZ Y DETECTAR .\codigo AUTOMÁTICAMENTE
# ------------------------------------------------------------------------------
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location -Path $ProjectRoot

if (Test-Path -Path (Join-Path $ProjectRoot "codigo\index.html")) {
    $WebDir = "codigo"
    $WebDirAbs = Join-Path $ProjectRoot "codigo"
}
elseif (Test-Path -Path (Join-Path $ProjectRoot "index.html")) {
    $WebDir = "."
    $WebDirAbs = $ProjectRoot
}
else {
    Write-Host "[ERROR] No se encontró 'codigo\index.html' ni 'index.html' en: $ProjectRoot" -ForegroundColor Red
    Write-Host "Asegúrate de mantener este script dentro de la carpeta 'scripts'." -ForegroundColor Yellow
    exit 1
}

$StatusFile = Join-Path $WebDirAbs "deploy-status.json"
$ConfigFile = Join-Path $ProjectRoot "deploy-config.json"

# ------------------------------------------------------------------------------
# 2. FUNCIONES AUXILIARES
# ------------------------------------------------------------------------------
function Write-Banner {
    param([string]$Title)
    Write-Host ""
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host "============================================================================" -ForegroundColor Cyan
}

function Test-CommandExists {
    param([string]$CommandName)
    return [bool](Get-Command $CommandName -ErrorAction SilentlyContinue)
}

function Read-JsonFileSafe {
    param([string]$Path)
    if (-not (Test-Path -Path $Path)) { return $null }
    try {
        return (Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json)
    }
    catch {
        return $null
    }
}

function Get-SavedConfig {
    $cfgObj = Read-JsonFileSafe -Path $ConfigFile
    $statusObj = Read-JsonFileSafe -Path $StatusFile

    $savedUser = ""
    $savedRepo = ""
    $savedPort = 8000
    $savedMsg = ""

    if ($cfgObj) {
        if ($cfgObj.githubUser) { $savedUser = [string]$cfgObj.githubUser }
        if ($cfgObj.repoName) { $savedRepo = [string]$cfgObj.repoName }
        if ($cfgObj.port) { $savedPort = [int]$cfgObj.port }
        if ($cfgObj.commitMessage) { $savedMsg = [string]$cfgObj.commitMessage }
    }
    if ($statusObj) {
        if ([string]::IsNullOrWhiteSpace($savedUser) -and $statusObj.githubUser) { $savedUser = [string]$statusObj.githubUser }
        if ([string]::IsNullOrWhiteSpace($savedRepo) -and $statusObj.repoName) { $savedRepo = [string]$statusObj.repoName }
        if ($savedPort -eq 8000 -and $statusObj.port) { $savedPort = [int]$statusObj.port }
        if ([string]::IsNullOrWhiteSpace($savedMsg) -and $statusObj.lastCommitMessage) { $savedMsg = [string]$statusObj.lastCommitMessage }
    }

    if (-not [string]::IsNullOrWhiteSpace($User)) { $savedUser = $User.Trim() }
    if (-not [string]::IsNullOrWhiteSpace($Repo)) { $savedRepo = $Repo.Trim() }
    if ($Port -gt 0) { $savedPort = $Port }
    if (-not [string]::IsNullOrWhiteSpace($Message)) { $savedMsg = $Message.Trim() }

    if ($savedPort -lt 1024 -or $savedPort -gt 65535) { $savedPort = 8000 }

    return [PSCustomObject]@{
        User    = $savedUser
        Repo    = if ([string]::IsNullOrWhiteSpace($savedRepo)) { "ideario-digital" } else { $savedRepo }
        Port    = $savedPort
        Message = $savedMsg
    }
}

function Save-DeployStatus {
    param(
        [string]$Status,
        [string]$GhUser,
        [string]$GhRepo,
        [string]$PublicUrl,
        [string]$RepoUrl,
        [string]$PagesSettingsUrl,
        [int]$PreviewPort,
        [string]$CommitMessage,
        [string]$DeployMethod
    )
    $payload = [ordered]@{
        projectName       = "Ideario Digital"
        webDir            = $WebDir
        githubUser        = $GhUser
        repoName          = $GhRepo
        branch            = "main"
        port              = $PreviewPort
        status            = $Status
        deployMethod      = $DeployMethod
        publicUrl         = $PublicUrl
        repoUrl           = $RepoUrl
        pagesSettingsUrl  = $PagesSettingsUrl
        lastDeployAt      = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        lastCommitMessage = $CommitMessage
    }
    $json = $payload | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText($StatusFile, $json + "`n", (New-Object System.Text.UTF8Encoding($false)))
}

function Test-GhAuthenticated {
    if (-not (Test-CommandExists "gh")) { return $false }
    try {
        gh auth status 2>$null | Out-Null
        return ($LASTEXITCODE -eq 0)
    }
    catch {
        return $false
    }
}

function Test-WebAssets {
    $ok = $true
    foreach ($file in @("index.html", "styles.css", "app.js")) {
        if (-not (Test-Path -Path (Join-Path $WebDirAbs $file))) {
            Write-Host "  [FALTA] $WebDir\$file" -ForegroundColor Red
            $ok = $false
        }
    }
    return $ok
}

function Invoke-Diagnostics {
    Write-Banner "DIAGNÓSTICO DE INTEGRACIÓN Y DEPLOY — Ideario Digital"
    Write-Host "  Carpeta raíz: $ProjectRoot" -ForegroundColor DarkGray
    Write-Host "  Carpeta web:  $WebDir\" -ForegroundColor DarkGray
    Write-Host ""

    $allOk = $true
    foreach ($f in @("index.html", "styles.css", "app.js", "deploy-status.json")) {
        if (Test-Path -Path (Join-Path $WebDirAbs $f)) {
            Write-Host "  [OK] $WebDir\$f" -ForegroundColor Green
        }
        else {
            Write-Host "  [AVISO] Falta $WebDir\$f" -ForegroundColor Yellow
            if ($f -ne "deploy-status.json") { $allOk = $false }
        }
    }

    if (Test-Path -Path (Join-Path $ProjectRoot ".github\workflows\deploy-pages.yml")) {
        Write-Host "  [OK] .github\workflows\deploy-pages.yml (publica .\codigo automáticamente)" -ForegroundColor Green
    }
    else {
        Write-Host "  [AVISO] No se encontró .github\workflows\deploy-pages.yml" -ForegroundColor Yellow
    }

    if (Test-Path -Path (Join-Path $ProjectRoot "index.html")) {
        Write-Host "  [OK] index.html raíz (redirección de respaldo a .\codigo\)" -ForegroundColor Green
    }
    else {
        Write-Host "  [AVISO] No se encontró index.html de respaldo en la raíz" -ForegroundColor Yellow
    }

    if (Test-Path -Path (Join-Path $ProjectRoot ".nojekyll")) {
        Write-Host "  [OK] .nojekyll presente" -ForegroundColor Green
    }
    else {
        Write-Host "  [AVISO] Falta .nojekyll (se creará automáticamente al publicar)" -ForegroundColor Yellow
    }

    Write-Host ""
    if (Test-CommandExists "git") {
        Write-Host "  [OK] Git instalado: $(git --version)" -ForegroundColor Green
    }
    else {
        Write-Host "  [ERROR] Git no está instalado" -ForegroundColor Red
        $allOk = $false
    }

    if ((Test-CommandExists "python") -or (Test-CommandExists "py")) {
        Write-Host "  [OK] Python detectado (vista previa local disponible)" -ForegroundColor Green
    }
    else {
        Write-Host "  [AVISO] Python no detectado (se abrirá archivo local en navegador)" -ForegroundColor Yellow
    }

    if (Test-CommandExists "gh") {
        if (Test-GhAuthenticated) {
            Write-Host "  [OK] GitHub CLI (gh) instalado y autenticado" -ForegroundColor Green
        }
        else {
            Write-Host "  [AVISO] GitHub CLI (gh) instalado pero sin sesión ('gh auth login')" -ForegroundColor Yellow
        }
    }
    else {
        Write-Host "  [INFO] GitHub CLI (gh) no instalado (opcional)" -ForegroundColor DarkGray
    }

    $remoteUrl = (git remote get-url origin 2>$null)
    if (-not [string]::IsNullOrWhiteSpace($remoteUrl)) {
        Write-Host "  [OK] Remoto Git 'origin': $remoteUrl" -ForegroundColor Green
    }
    else {
        Write-Host "  [INFO] Remoto Git 'origin' aún no configurado" -ForegroundColor DarkGray
    }

    if (Test-Path -Path $ConfigFile) {
        Write-Host "  [OK] Configuración cargada desde deploy-config.json" -ForegroundColor Green
    }

    Write-Host ""
    if ($allOk) {
        Write-Host "Resultado: Proyecto listo para vista previa y publicación en GitHub Pages." -ForegroundColor Green
        return 0
    }
    else {
        Write-Host "Resultado: Hay requisitos faltantes. Revisa los mensajes de arriba." -ForegroundColor Red
        return 1
    }
}

function Invoke-LocalPreview {
    param($Config)
    Write-Banner "Iniciando vista previa local de Ideario Digital (.\$WebDir)"
    $localUrl = "http://localhost:$($Config.Port)"

    if (Test-CommandExists "python") {
        Write-Host "Python detectado. Sirviendo .\$WebDir en $localUrl ..." -ForegroundColor Green
        Write-Host "Presiona Ctrl + C cuando quieras detener el servidor." -ForegroundColor Yellow
        Start-Process $localUrl
        Push-Location $WebDirAbs
        try {
            python -m http.server $Config.Port
        }
        finally {
            Pop-Location
        }
    }
    elseif (Test-CommandExists "py") {
        Write-Host "Python (py) detectado. Sirviendo .\$WebDir en $localUrl ..." -ForegroundColor Green
        Write-Host "Presiona Ctrl + C cuando quieras detener el servidor." -ForegroundColor Yellow
        Start-Process $localUrl
        Push-Location $WebDirAbs
        try {
            py -m http.server $Config.Port
        }
        finally {
            Pop-Location
        }
    }
    else {
        $indexPath = Join-Path $WebDirAbs "index.html"
        Write-Host "Abriendo $WebDir\index.html directamente en tu navegador predeterminado..." -ForegroundColor Green
        Start-Process $indexPath
        Write-Host ""
        Write-Host "Recuerda: la ruta file:/// solo funciona en tu computadora." -ForegroundColor Yellow
        Write-Host "Cuando quieras compartir tu proyecto con otros, vuelve y elige la opción [2]."
    }
}

function Invoke-GitHubDeploy {
    param($Config)
    Write-Banner "Publicando Ideario Digital gratis en GitHub Pages"

    if (-not (Test-WebAssets)) {
        Write-Host "[ERROR] Faltan archivos principales de la aplicación web en .\$WebDir." -ForegroundColor Red
        exit 1
    }

    if (-not (Test-CommandExists "git")) {
        Write-Host "[ERROR] Git no está instalado en tu Windows." -ForegroundColor Red
        Write-Host "Descárgalo gratis desde: https://git-scm.com/downloads" -ForegroundColor Yellow
        Write-Host "Después de instalarlo, cierra y vuelve a abrir PowerShell."
        exit 1
    }

    $nojekyllPath = Join-Path $ProjectRoot ".nojekyll"
    if (-not (Test-Path -Path $nojekyllPath)) {
        New-Item -ItemType File -Path $nojekyllPath -Force | Out-Null
    }

    # Paso 1: Inicializar repositorio Git en main
    if (-not (Test-Path -Path (Join-Path $ProjectRoot ".git"))) {
        Write-Host "[1/6] Inicializando repositorio Git local en la rama 'main'..." -ForegroundColor Cyan
        git init -b main 2>$null
        if ($LASTEXITCODE -ne 0) {
            git init
            git checkout -b main
        }
    }
    else {
        Write-Host "[1/6] Repositorio Git ya existente. Asegurando rama 'main'..." -ForegroundColor Cyan
        git branch -M main
    }

    # Paso 2: Identidad de Git
    $gitName = (git config user.name 2>$null)
    $gitEmail = (git config user.email 2>$null)

    if ([string]::IsNullOrWhiteSpace($gitName)) {
        if ($NonInteractive) {
            Write-Host "[ERROR] Falta configurar 'git config user.name'. Ejecuta .\scripts\crear-cuenta-github.ps1 primero." -ForegroundColor Red
            exit 1
        }
        Write-Host ""
        Write-Host "Configuración inicial de Git (solo se pide una vez):" -ForegroundColor Yellow
        $newName = Read-Host "Escribe tu nombre (ej. Ana Pérez)"
        git config user.name $newName
    }
    if ([string]::IsNullOrWhiteSpace($gitEmail)) {
        if ($NonInteractive) {
            Write-Host "[ERROR] Falta configurar 'git config user.email'. Ejecuta .\scripts\crear-cuenta-github.ps1 primero." -ForegroundColor Red
            exit 1
        }
        $newEmail = Read-Host "Escribe el correo de tu cuenta de GitHub"
        git config user.email $newEmail
    }

    # Paso 3: Configurar o leer remoto origin
    $remoteUrl = (git remote get-url origin 2>$null)
    $ghUser = $Config.User
    $ghRepo = $Config.Repo
    $ghReady = Test-GhAuthenticated

    if ([string]::IsNullOrWhiteSpace($remoteUrl)) {
        Write-Host ""
        Write-Host "[2/6] Conectando tu proyecto con GitHub..." -ForegroundColor Cyan
        if (-not $NonInteractive) {
            Write-Host "Antes de continuar, crea un repositorio PÚBLICO y VACÍO en: https://github.com/new" -ForegroundColor Yellow
            Write-Host "(No marques 'Add a README')."
            Write-Host ""

            if (-not [string]::IsNullOrWhiteSpace($ghUser)) {
                $inputUser = (Read-Host "Usuario de GitHub [$ghUser]").Trim()
                if (-not [string]::IsNullOrWhiteSpace($inputUser)) { $ghUser = $inputUser }
            }
            else {
                $ghUser = (Read-Host "Escribe tu usuario de GitHub (ej. ana-dev)").Trim()
            }

            $inputRepo = (Read-Host "Nombre de tu repositorio [$ghRepo]").Trim()
            if (-not [string]::IsNullOrWhiteSpace($inputRepo)) { $ghRepo = $inputRepo }
        }

        if ([string]::IsNullOrWhiteSpace($ghUser) -or [string]::IsNullOrWhiteSpace($ghRepo)) {
            Write-Host "[ERROR] Tanto el usuario como el repositorio son obligatorios." -ForegroundColor Red
            exit 1
        }

        if ($ghReady -and (-not $NonInteractive)) {
            $createNow = Read-Host "Se detectó GitHub CLI (gh) autenticado. ¿Crear el repo '$ghUser/$ghRepo' automáticamente? (s/N)"
            if ($createNow -match "^[sSyY]") {
                gh repo create "$ghUser/$ghRepo" --public 2>$null
            }
        }

        $remoteUrl = "https://github.com/$ghUser/$ghRepo.git"
        git remote add origin $remoteUrl
        Write-Host "Remoto conectado: $remoteUrl" -ForegroundColor Green
    }
    else {
        Write-Host "[2/6] Remoto ya configurado: $remoteUrl" -ForegroundColor Cyan
        if ($remoteUrl -match "github\.com[:/]([^/]+)/([^/.]+)") {
            $ghUser = $Matches[1]
            $ghRepo = $Matches[2]
        }
        if ((-not [string]::IsNullOrWhiteSpace($User)) -and (-not [string]::IsNullOrWhiteSpace($Repo)) -and (($User.Trim() -ne $ghUser) -or ($Repo.Trim() -ne $ghRepo))) {
            $ghUser = $User.Trim()
            $ghRepo = $Repo.Trim()
            $remoteUrl = "https://github.com/$ghUser/$ghRepo.git"
            git remote set-url origin $remoteUrl
            Write-Host "Remoto actualizado con tus parámetros: $remoteUrl" -ForegroundColor Green
        }
    }

    # Calcular URL pública exacta ANTES del commit
    if ($ghUser -and $ghRepo) {
        if ($ghRepo -ieq "$ghUser.github.io") {
            $publicUrl = "https://$($ghUser.ToLower()).github.io/"
        }
        else {
            $publicUrl = "https://$($ghUser.ToLower()).github.io/$ghRepo/"
        }
        $repoUrl = "https://github.com/$ghUser/$ghRepo"
        $settingsPagesUrl = "https://github.com/$ghUser/$ghRepo/settings/pages"
    }
    else {
        $publicUrl = ""
        $repoUrl = $remoteUrl
        $settingsPagesUrl = "https://github.com"
    }

    $deployMethod = if (Test-Path -Path (Join-Path $ProjectRoot ".github\workflows\deploy-pages.yml")) {
        "github-pages-workflow"
    }
    else {
        "github-pages-branch"
    }

    $commitMsg = $Config.Message
    if ([string]::IsNullOrWhiteSpace($commitMsg)) {
        if ($NonInteractive) {
            $commitMsg = "Publicar Ideario Digital en GitHub Pages"
        }
        else {
            $inputMsg = (Read-Host "Mensaje del cambio (presiona Enter para usar uno por defecto)").Trim()
            $commitMsg = if ([string]::IsNullOrWhiteSpace($inputMsg)) { "Publicar Ideario Digital en GitHub Pages" } else { $inputMsg }
        }
    }

    # Paso 4: Sincronizar .\codigo\deploy-status.json
    Write-Host ""
    Write-Host "[3/6] Sincronizando metadatos de publicación en $WebDir\deploy-status.json..." -ForegroundColor Cyan
    Save-DeployStatus `
        -Status "deployed" `
        -GhUser $ghUser `
        -GhRepo $ghRepo `
        -PublicUrl $publicUrl `
        -RepoUrl $repoUrl `
        -PagesSettingsUrl $settingsPagesUrl `
        -PreviewPort $Config.Port `
        -CommitMessage $commitMsg `
        -DeployMethod $deployMethod

    # Paso 5: git add + git commit
    Write-Host "[4/6] Empaquetando archivos (git add . + git commit)..." -ForegroundColor Cyan
    git add .
    git diff --cached --quiet
    if ($LASTEXITCODE -eq 0) {
        Write-Host "No había cambios nuevos que guardar. Continuando con el envío..." -ForegroundColor DarkGray
    }
    else {
        git commit -m $commitMsg
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[ERROR] Falló git commit. Revisa los mensajes anteriores." -ForegroundColor Red
            exit 1
        }
    }

    # Paso 6: git push
    Write-Host ""
    Write-Host "[5/6] Subiendo archivos a GitHub (git push -u origin main)..." -ForegroundColor Cyan
    Write-Host "(Si Windows abre una ventana para iniciar sesión en GitHub, complétala)" -ForegroundColor DarkGray
    git push -u origin main
    if ($LASTEXITCODE -ne 0) {
        Write-Host ""
        Write-Host "[ERROR] No se pudo subir el proyecto a GitHub." -ForegroundColor Red
        Write-Host "Revisa que:" -ForegroundColor Yellow
        Write-Host "  1. El repositorio '$ghRepo' exista en tu cuenta '$ghUser'."
        Write-Host "  2. Hayas iniciado sesión correctamente en GitHub."
        Write-Host "  3. Tengas acceso a internet."
        exit 1
    }

    # Paso 7: Activar GitHub Pages si gh está autenticado
    $pagesAutoNote = "Actívalo manualmente en Settings -> Pages si es tu primer deploy."
    if ($ghReady -and $ghUser -and $ghRepo) {
        Write-Host "[6/6] Activando GitHub Pages automáticamente con 'gh'..." -ForegroundColor Cyan
        if ($deployMethod -eq "github-pages-workflow") {
            gh api -X POST "repos/$ghUser/$ghRepo/pages" -f "build_type=workflow" 2>$null | Out-Null
            if ($LASTEXITCODE -ne 0) {
                gh api -X PUT "repos/$ghUser/$ghRepo/pages" -f "build_type=workflow" 2>$null | Out-Null
            }
            if ($LASTEXITCODE -eq 0) {
                $pagesAutoNote = "Activado automáticamente con GitHub Actions (publicando .\$WebDir)."
            }
            else {
                gh api -X POST "repos/$ghUser/$ghRepo/pages" -f "source[branch]=main" -f "source[path]=/" 2>$null | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    $pagesAutoNote = "Activado automáticamente desde rama main (/ root)."
                }
            }
        }
        else {
            gh api -X POST "repos/$ghUser/$ghRepo/pages" -f "source[branch]=main" -f "source[path]=/" 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) {
                $pagesAutoNote = "Activado automáticamente desde rama main (/ root)."
            }
        }
    }
    else {
        Write-Host "[6/6] Finalizando registro local de tu URL pública..." -ForegroundColor Cyan
    }

    # Guardar URL localmente
    $urlFilePath = Join-Path $ProjectRoot "MI-URL-PUBLICA.txt"
    @"
Tu URL pública de Ideario Digital:
$publicUrl

Repositorio en GitHub:
$repoUrl

Configuración de GitHub Pages:
$settingsPagesUrl
"@ | Set-Content -Path $urlFilePath -Encoding UTF8

    try {
        if (-not [string]::IsNullOrWhiteSpace($publicUrl)) {
            Set-Clipboard -Value $publicUrl
            $copiedNote = "Sí (puedes pegarla ya mismo con Ctrl + V)"
        }
        else {
            $copiedNote = "No disponible; revisa Settings -> Pages"
        }
    }
    catch {
        $copiedNote = "No se pudo copiar automáticamente; cópiala de arriba"
    }

    Write-Banner "¡LISTO! IDEARIO DIGITAL YA ESTÁ SUBIDO A GITHUB"
    Write-Host ""
    Write-Host "  Tu dirección URL pública:" -ForegroundColor White
    Write-Host "  $(if ($publicUrl) { $publicUrl } else { 'Revisa Settings -> Pages en GitHub' })" -ForegroundColor Green
    Write-Host ""
    Write-Host "  - Estado GitHub Pages:     $pagesAutoNote" -ForegroundColor DarkGray
    Write-Host "  - Copiada al portapapeles: $copiedNote" -ForegroundColor DarkGray
    Write-Host "  - Guardada también en:     MI-URL-PUBLICA.txt" -ForegroundColor DarkGray
    Write-Host "  - Web sincronizada en:     $WebDir\deploy-status.json" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  SI ES TU PRIMER DEPLOY SIN 'gh', ACTIVA PAGES EN 3 CLICS:" -ForegroundColor Yellow
    Write-Host "    1. Abre: $settingsPagesUrl"
    Write-Host "    2. En 'Build and deployment -> Source', elige 'GitHub Actions' (recomendado)"
    Write-Host "       o 'Deploy from a branch' ('main' + '/ (root)')."
    Write-Host "    3. Espera ~1-2 minutos y entra a tu URL pública para verla y compartirla."
    Write-Host ""

    if (-not $NonInteractive) {
        $openBrowser = Read-Host "¿Deseas abrir la página de Settings -> Pages en tu navegador? (s/N)"
        if ($openBrowser -match "^[sSyY]") {
            Start-Process $settingsPagesUrl
        }
    }
}

# ------------------------------------------------------------------------------
# 3. EJECUCIÓN DIRECTA O MENÚ PRINCIPAL
# ------------------------------------------------------------------------------
$Config = Get-SavedConfig

switch ($Action) {
    "preview" {
        Invoke-LocalPreview -Config $Config
        exit 0
    }
    "deploy" {
        Invoke-GitHubDeploy -Config $Config
        exit 0
    }
    "check" {
        $code = Invoke-Diagnostics
        exit $code
    }
    "setup" {
        $setupScript = Join-Path $PSScriptRoot "crear-cuenta-github.ps1"
        if (Test-Path -Path $setupScript) {
            & $setupScript
            exit $LASTEXITCODE
        }
        Write-Host "[ERROR] No se encontró scripts\crear-cuenta-github.ps1" -ForegroundColor Red
        exit 1
    }
}

Write-Banner "IDEARIO DIGITAL — Asistente de Deploy PowerShell (.ps1)"
Write-Host "Carpeta del proyecto: $ProjectRoot" -ForegroundColor DarkGray
Write-Host "Aplicación web:       .\$WebDir\index.html" -ForegroundColor DarkGray
if (-not [string]::IsNullOrWhiteSpace($Config.User)) {
    Write-Host "Configuración activa: $($Config.User)/$($Config.Repo)" -ForegroundColor Green
}
Write-Host ""
Write-Host "  [1] Vista previa local (ver .\$WebDir en el navegador antes de subirlo)"
Write-Host "  [2] Publicar GRATIS en GitHub Pages y obtener tu URL pública"
Write-Host "  [3] Verificar proyecto y configuración (diagnóstico)"
Write-Host "  [4] Crear/configurar cuenta de GitHub (asistente paso a paso)"
Write-Host "  [5] Salir"
Write-Host ""

$choice = Read-Host "Elige una opción (1, 2, 3, 4 o 5)"

switch ($choice) {
    "1" { Invoke-LocalPreview -Config $Config }
    "2" { Invoke-GitHubDeploy -Config $Config }
    "3" { exit (Invoke-Diagnostics) }
    "4" {
        $setupScript = Join-Path $PSScriptRoot "crear-cuenta-github.ps1"
        if (Test-Path -Path $setupScript) {
            & $setupScript
        }
        else {
            Write-Host "[ERROR] No se encontró scripts\crear-cuenta-github.ps1" -ForegroundColor Red
            exit 1
        }
    }
    "5" {
        Write-Host "¡Hasta pronto! Revisa GUIA-DEPLOY.md cuando quieras publicar." -ForegroundColor Cyan
    }
    default {
        Write-Host "Opción no reconocida. Vuelve a ejecutar el script y elige una opción del 1 al 5." -ForegroundColor Red
        exit 1
    }
}
