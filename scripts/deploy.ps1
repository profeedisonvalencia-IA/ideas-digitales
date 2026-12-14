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

function Test-ValidGitHubUser {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return $false }
    if ($Value -match "--") { return $false }
    return ($Value -cmatch "^[A-Za-z0-9]([A-Za-z0-9-]{0,37}[A-Za-z0-9])?$")
}

function ConvertTo-NormalizedGitHubUser {
    param([string]$Raw)
    if ([string]::IsNullOrWhiteSpace($Raw)) { return "" }
    $v = $Raw.Trim()
    if ($v -match "^https?://(?:www\.)?github\.com/([^/]+)") {
        $v = $Matches[1]
    }
    elseif ($v -match "^(?:www\.)?github\.com/([^/]+)") {
        $v = $Matches[1]
    }
    if ($v.StartsWith("@") -and ($v -notmatch "@.+\.")) {
        $v = $v.Substring(1)
    }
    return $v
}

function Write-InvalidGitHubUserError {
    param(
        [string]$BadUser,
        [string]$DetectedUser = ""
    )
    Write-Host ""
    if ([string]::IsNullOrWhiteSpace($BadUser)) {
        Write-Host "[ERROR] El usuario de GitHub no puede estar vacío." -ForegroundColor Red
    }
    elseif ($BadUser.Contains("@")) {
        Write-Host "[ERROR] '$BadUser' parece un correo electrónico, no un usuario de GitHub." -ForegroundColor Red
        Write-Host "  -> Aquí debes escribir tu nombre de usuario (apodo corto) de GitHub," -ForegroundColor Yellow
        Write-Host "     el que aparece en tu perfil: https://github.com/tu-usuario" -ForegroundColor Yellow
        Write-Host "     (sin '@', sin puntos y sin dominio de correo como '@gmail.com')." -ForegroundColor Yellow
    }
    else {
        Write-Host "[ERROR] '$BadUser' no es un usuario válido de GitHub." -ForegroundColor Red
        Write-Host "  -> Usa solo letras, números y guiones simples (máx. 39 caracteres," -ForegroundColor Yellow
        Write-Host "     sin espacios, puntos, '@', ni guiones al inicio o al final)." -ForegroundColor Yellow
    }
    if (-not [string]::IsNullOrWhiteSpace($DetectedUser)) {
        Write-Host "  Sugerencia: tu sesión activa en GitHub CLI (gh) es '$DetectedUser'." -ForegroundColor Green
    }
    Write-Host ""
}

function Test-ValidGitHubRepo {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return $false }
    if ($Value -eq "." -or $Value -eq ".." -or $Value.Length -gt 100) { return $false }
    return ($Value -cmatch "^[A-Za-z0-9._-]+$")
}

function ConvertTo-NormalizedGitHubRepo {
    param([string]$Raw)
    if ([string]::IsNullOrWhiteSpace($Raw)) { return "" }
    $v = $Raw.Trim()
    if ($v -match "github\.com[:/][^/]+/([^/]+)$") {
        $v = $Matches[1]
    }
    $v = $v -replace "\.git$", ""
    $v = $v.TrimEnd("/")
    return $v
}

function Write-InvalidGitHubRepoError {
    param([string]$BadRepo)
    Write-Host ""
    if ([string]::IsNullOrWhiteSpace($BadRepo)) {
        Write-Host "[ERROR] El nombre del repositorio no puede estar vacío." -ForegroundColor Red
    }
    else {
        Write-Host "[ERROR] '$BadRepo' no es un nombre de repositorio válido en GitHub." -ForegroundColor Red
        Write-Host "  -> Usa solo letras, números, puntos, guiones (-) o guiones bajos (_), sin espacios ni '/'." -ForegroundColor Yellow
    }
    Write-Host ""
}

function Get-GhAuthUser {
    if (-not (Test-CommandExists "gh")) { return "" }
    try {
        $statusText = (gh auth status 2>&1 | Out-String)
        if ($statusText -match "Logged in to \S+\s+(?:account|as)\s+([A-Za-z0-9-]+)") {
            $u = $Matches[1].Trim()
            if (Test-ValidGitHubUser $u) { return $u }
        }
        $apiUser = (gh api user --jq .login 2>$null | Out-String).Trim()
        if (Test-ValidGitHubUser $apiUser) { return $apiUser }
    }
    catch {
        return ""
    }
    return ""
}

function Read-ValidGitHubTarget {
    param(
        [string]$InitialUser,
        [string]$InitialRepo,
        [string]$DetectedUser
    )
    $defaultUser = if (Test-ValidGitHubUser $InitialUser) { $InitialUser } else { $DetectedUser }
    $defaultRepo = if (Test-ValidGitHubRepo $InitialRepo) { $InitialRepo } else { "ideario-digital" }

    if ($NonInteractive) {
        $u = ConvertTo-NormalizedGitHubUser $(if (-not [string]::IsNullOrWhiteSpace($InitialUser)) { $InitialUser } else { $DetectedUser })
        $r = ConvertTo-NormalizedGitHubRepo $(if (-not [string]::IsNullOrWhiteSpace($InitialRepo)) { $InitialRepo } else { "ideario-digital" })
        if (-not (Test-ValidGitHubUser $u)) {
            Write-InvalidGitHubUserError -BadUser $u -DetectedUser $DetectedUser
            exit 1
        }
        if (-not (Test-ValidGitHubRepo $r)) {
            Write-InvalidGitHubRepoError -BadRepo $r
            exit 1
        }
        return [PSCustomObject]@{ User = $u; Repo = $r }
    }

    if (-not [string]::IsNullOrWhiteSpace($DetectedUser)) {
        Write-Host "Usuario detectado automáticamente desde GitHub CLI (gh): $DetectedUser" -ForegroundColor Green
    }

    $finalUser = ""
    while ($true) {
        if (-not [string]::IsNullOrWhiteSpace($defaultUser)) {
            $rawUser = (Read-Host "Usuario de GitHub (NO tu correo) [$defaultUser]").Trim()
            if ([string]::IsNullOrWhiteSpace($rawUser)) { $rawUser = $defaultUser }
        }
        else {
            $rawUser = (Read-Host "Escribe tu usuario de GitHub (NO tu correo; ej. ana-dev)").Trim()
        }
        $normUser = ConvertTo-NormalizedGitHubUser $rawUser
        if (Test-ValidGitHubUser $normUser) {
            if ($normUser -ne $rawUser) {
                Write-Host "[INFO] Normalizado a usuario de GitHub: '$normUser'" -ForegroundColor Cyan
            }
            $finalUser = $normUser
            break
        }
        Write-InvalidGitHubUserError -BadUser $rawUser -DetectedUser $DetectedUser
    }

    $finalRepo = ""
    while ($true) {
        $rawRepo = (Read-Host "Nombre de tu repositorio [$defaultRepo]").Trim()
        if ([string]::IsNullOrWhiteSpace($rawRepo)) { $rawRepo = $defaultRepo }
        $normRepo = ConvertTo-NormalizedGitHubRepo $rawRepo
        if (Test-ValidGitHubRepo $normRepo) {
            if ($normRepo -ne $rawRepo) {
                Write-Host "[INFO] Normalizado a nombre de repositorio: '$normRepo'" -ForegroundColor Cyan
            }
            $finalRepo = $normRepo
            break
        }
        Write-InvalidGitHubRepoError -BadRepo $rawRepo
    }

    return [PSCustomObject]@{ User = $finalUser; Repo = $finalRepo }
}

function Confirm-GhRepoExistsOrCreate {
    param(
        [string]$GhUser,
        [string]$GhRepo,
        [string]$AuthUser
    )
    gh repo view "$GhUser/$GhRepo" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "El repositorio '$GhUser/$GhRepo' ya existe en GitHub. Lo conectaremos directamente." -ForegroundColor Green
        return $true
    }

    if (-not [string]::IsNullOrWhiteSpace($AuthUser) -and ($GhUser -ine $AuthUser)) {
        Write-Host "[AVISO] Estás autenticado en 'gh' como '$AuthUser', pero indicaste '$GhUser'." -ForegroundColor Yellow
        Write-Host "        Si '$GhUser' no es una organización donde tengas permisos, GitHub rechazará la creación." -ForegroundColor Yellow
    }

    $createNow = Read-Host "Se detectó GitHub CLI (gh) autenticado. ¿Crear el repo público '$GhUser/$GhRepo' automáticamente? (S/n)"
    if ([string]::IsNullOrWhiteSpace($createNow) -or ($createNow -match "^[sSyY]")) {
        $ghOutput = (gh repo create "$GhUser/$GhRepo" --public 2>&1 | Out-String).Trim()
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Repositorio '$GhUser/$GhRepo' creado correctamente en GitHub." -ForegroundColor Green
            return $true
        }
        if ($ghOutput -match "already exists") {
            Write-Host "El repositorio '$GhUser/$GhRepo' ya existía en GitHub. Continuando..." -ForegroundColor Green
            return $true
        }
        Write-Host ""
        Write-Host "[ERROR] No se pudo crear el repositorio '$GhUser/$GhRepo' en GitHub." -ForegroundColor Red
        Write-Host "Detalle de GitHub CLI: $ghOutput" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Cómo solucionarlo:"
        if (-not [string]::IsNullOrWhiteSpace($AuthUser) -and ($GhUser -ine $AuthUser)) {
            Write-Host "  1. Tu sesión de 'gh' pertenece a '$AuthUser', no a '$GhUser'."
            Write-Host "     Vuelve a ejecutar con tu usuario real:"
            Write-Host "       powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action deploy -User $AuthUser -Repo $GhRepo"
        }
        else {
            Write-Host "  1. Verifica que '$GhUser' sea exactamente tu usuario de GitHub (https://github.com/$GhUser)."
        }
        Write-Host "  2. También puedes crearlo manualmente en https://github.com/new (público y vacío) y volver a ejecutar este script."
        Write-Host "  3. Si tu sesión expiró, ejecuta: gh auth login"
        return $false
    }
    return $true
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

    if (-not (Test-ValidGitHubUser $savedUser)) { $savedUser = "" }
    if (-not (Test-ValidGitHubRepo $savedRepo)) { $savedRepo = "" }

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
            $ghDiagUser = Get-GhAuthUser
            if (-not [string]::IsNullOrWhiteSpace($ghDiagUser)) {
                Write-Host "  [OK] GitHub CLI (gh) instalado y autenticado como '$ghDiagUser'" -ForegroundColor Green
            }
            else {
                Write-Host "  [OK] GitHub CLI (gh) instalado y autenticado" -ForegroundColor Green
            }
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
        if ($remoteUrl -match "github\.com[:/]([^/]+)/([^/]+)$") {
            $diagUser = $Matches[1]
            $diagRepo = ($Matches[2] -replace "\.git$", "")
            if (-not (Test-ValidGitHubUser $diagUser)) {
                Write-Host "  [ERROR] Remoto Git 'origin' contiene un usuario inválido ('$diagUser'): $remoteUrl" -ForegroundColor Red
                Write-Host "          Corrige con: powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action deploy -User <tu-usuario> -Repo $diagRepo" -ForegroundColor Yellow
                $allOk = $false
            }
            elseif (-not (Test-ValidGitHubRepo $diagRepo)) {
                Write-Host "  [ERROR] Remoto Git 'origin' contiene un repositorio inválido ('$diagRepo'): $remoteUrl" -ForegroundColor Red
                $allOk = $false
            }
            else {
                Write-Host "  [OK] Remoto Git 'origin': $remoteUrl" -ForegroundColor Green
            }
        }
        else {
            Write-Host "  [OK] Remoto Git 'origin': $remoteUrl" -ForegroundColor Green
        }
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

    if (-not [string]::IsNullOrWhiteSpace($User)) {
        $normCliUser = ConvertTo-NormalizedGitHubUser $User
        if (-not (Test-ValidGitHubUser $normCliUser)) {
            Write-InvalidGitHubUserError -BadUser $User
            exit 1
        }
        $User = $normCliUser
        $Config.User = $normCliUser
    }
    if (-not [string]::IsNullOrWhiteSpace($Repo)) {
        $normCliRepo = ConvertTo-NormalizedGitHubRepo $Repo
        if (-not (Test-ValidGitHubRepo $normCliRepo)) {
            Write-InvalidGitHubRepoError -BadRepo $Repo
            exit 1
        }
        $Repo = $normCliRepo
        $Config.Repo = $normCliRepo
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
    $ghAuthUser = if ($ghReady) { Get-GhAuthUser } else { "" }

    if ([string]::IsNullOrWhiteSpace($remoteUrl)) {
        Write-Host ""
        Write-Host "[2/6] Conectando tu proyecto con GitHub..." -ForegroundColor Cyan
        if ((-not $NonInteractive) -and (-not $ghReady)) {
            Write-Host "Antes de continuar, crea un repositorio PÚBLICO y VACÍO en: https://github.com/new" -ForegroundColor Yellow
            Write-Host "(No marques 'Add a README')."
            Write-Host ""
        }

        $target = Read-ValidGitHubTarget -InitialUser $ghUser -InitialRepo $ghRepo -DetectedUser $ghAuthUser
        $ghUser = $target.User
        $ghRepo = $target.Repo

        if ($ghReady -and (-not $NonInteractive)) {
            if (-not (Confirm-GhRepoExistsOrCreate -GhUser $ghUser -GhRepo $ghRepo -AuthUser $ghAuthUser)) {
                exit 1
            }
        }

        $remoteUrl = "https://github.com/$ghUser/$ghRepo.git"
        git remote add origin $remoteUrl
        Write-Host "Remoto conectado: $remoteUrl" -ForegroundColor Green
    }
    else {
        Write-Host "[2/6] Remoto ya configurado: $remoteUrl" -ForegroundColor Cyan
        $remoteUser = ""
        $remoteRepo = ""
        if ($remoteUrl -match "github\.com[:/]([^/]+)/([^/]+)$") {
            $remoteUser = $Matches[1]
            $remoteRepo = ($Matches[2] -replace "\.git$", "")
        }

        if ((-not [string]::IsNullOrWhiteSpace($User)) -or (-not [string]::IsNullOrWhiteSpace($Repo))) {
            $ghUser = ConvertTo-NormalizedGitHubUser $(if (-not [string]::IsNullOrWhiteSpace($User)) { $User } else { $remoteUser })
            $ghRepo = ConvertTo-NormalizedGitHubRepo $(if (-not [string]::IsNullOrWhiteSpace($Repo)) { $Repo } else { if ($remoteRepo) { $remoteRepo } else { "ideario-digital" } })
            if (-not (Test-ValidGitHubUser $ghUser)) {
                Write-InvalidGitHubUserError -BadUser $ghUser -DetectedUser $ghAuthUser
                exit 1
            }
            if (-not (Test-ValidGitHubRepo $ghRepo)) {
                Write-InvalidGitHubRepoError -BadRepo $ghRepo
                exit 1
            }
            if (($ghUser -ne $remoteUser) -or ($ghRepo -ne $remoteRepo)) {
                if ($ghReady -and (-not $NonInteractive)) {
                    if (-not (Confirm-GhRepoExistsOrCreate -GhUser $ghUser -GhRepo $ghRepo -AuthUser $ghAuthUser)) {
                        exit 1
                    }
                }
                $remoteUrl = "https://github.com/$ghUser/$ghRepo.git"
                git remote set-url origin $remoteUrl
                Write-Host "Remoto actualizado con tus parámetros: $remoteUrl" -ForegroundColor Green
            }
        }
        elseif ((-not (Test-ValidGitHubUser $remoteUser)) -or (-not (Test-ValidGitHubRepo $remoteRepo))) {
            Write-Host "[AVISO] El remoto actual 'origin' contiene datos inválidos ($remoteUrl)." -ForegroundColor Yellow
            if (-not (Test-ValidGitHubUser $remoteUser)) {
                Write-InvalidGitHubUserError -BadUser $remoteUser -DetectedUser $ghAuthUser
            }
            else {
                Write-InvalidGitHubRepoError -BadRepo $remoteRepo
            }
            if ($NonInteractive) {
                Write-Host "Corrige el remoto ejecutando: powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action deploy -User <tu-usuario> -Repo $(if ($remoteRepo) { $remoteRepo } else { 'ideario-digital' })"
                exit 1
            }
            Write-Host "Corrijamos la configuración del repositorio remoto:" -ForegroundColor Cyan
            $target = Read-ValidGitHubTarget -InitialUser $ghAuthUser -InitialRepo $(if ($remoteRepo) { $remoteRepo } else { "ideario-digital" }) -DetectedUser $ghAuthUser
            $ghUser = $target.User
            $ghRepo = $target.Repo
            if ($ghReady) {
                if (-not (Confirm-GhRepoExistsOrCreate -GhUser $ghUser -GhRepo $ghRepo -AuthUser $ghAuthUser)) {
                    exit 1
                }
            }
            $remoteUrl = "https://github.com/$ghUser/$ghRepo.git"
            git remote set-url origin $remoteUrl
            Write-Host "Remoto corregido: $remoteUrl" -ForegroundColor Green
        }
        else {
            $ghUser = $remoteUser
            $ghRepo = $remoteRepo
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
        Write-Host "[ERROR] No se pudo subir el proyecto a GitHub ($remoteUrl)." -ForegroundColor Red
        if ($ghReady) {
            if (-not [string]::IsNullOrWhiteSpace($ghAuthUser) -and ($ghUser -ine $ghAuthUser)) {
                Write-Host "Causa probable: tu sesión de GitHub CLI pertenece a '$ghAuthUser', pero el remoto apunta a '$ghUser'." -ForegroundColor Yellow
                Write-Host "  Corrige el remoto ejecutando:"
                Write-Host "    powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action deploy -User $ghAuthUser -Repo $ghRepo"
            }
            else {
                gh repo view "$ghUser/$ghRepo" 2>$null | Out-Null
                if ($LASTEXITCODE -ne 0) {
                    Write-Host "Causa probable: el repositorio '$ghUser/$ghRepo' aún no existe en GitHub." -ForegroundColor Yellow
                    Write-Host "  Créalo ahora con: gh repo create $ghUser/$ghRepo --public"
                }
            }
        }
        Write-Host ""
        Write-Host "Revisa también que:" -ForegroundColor Yellow
        Write-Host "  1. El repositorio '$ghRepo' exista en https://github.com/$ghUser/$ghRepo (público y vacío)."
        Write-Host "  2. El usuario '$ghUser' sea tu apodo de GitHub (NO tu correo electrónico)."
        Write-Host "  3. Hayas iniciado sesión correctamente ('gh auth login' o Token HTTPS)."
        Write-Host "  4. Para cambiar usuario o repositorio, ejecuta:"
        Write-Host "       powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action deploy -User <tu-usuario> -Repo <tu-repo>"
        Write-Host "  5. Si el repo ya tenía archivos (ej. un README), ejecuta primero: git pull --rebase origin main"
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
