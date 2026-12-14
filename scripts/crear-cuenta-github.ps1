<#
================================================================================
ARCHIVO: scripts\crear-cuenta-github.ps1
SISTEMA: Windows PowerShell (5.1 y PowerShell 7+)
PROPÓSITO: Asistente interactivo integrado con Ideario Digital (.\codigo):
           1) Abre el registro oficial GRATIS de GitHub en tu navegador
           2) Verifica si Git está instalado y configura tu nombre y correo
           3) Prepara tu autenticación con GitHub
           4) Abre la creación de tu repositorio público vacío y sincroniza
              tu usuario en .\codigo\deploy-status.json para deploy.ps1 y la web.

CÓMO EJECUTARLO SI WINDOWS BLOQUEA SCRIPTS LOCALES:
  powershell -ExecutionPolicy Bypass -File .\scripts\crear-cuenta-github.ps1
  powershell -ExecutionPolicy Bypass -File .\scripts\crear-cuenta-github.ps1 -User tu-usuario -Repo ideario-digital
================================================================================
#>

param(
    [string]$User = "",
    [string]$Repo = "ideario-digital",
    [switch]$Help
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

if ($Help) {
    Write-Host @"
Uso: powershell -ExecutionPolicy Bypass -File .\scripts\crear-cuenta-github.ps1 [-User <usuario>] [-Repo <repositorio>]

Asistente interactivo integrado con Ideario Digital:
  1. Abre el registro gratuito de GitHub (https://github.com/signup).
  2. Verifica Git y configura user.name y user.email globales.
  3. Prepara autenticación (GitHub CLI o Personal Access Token).
  4. Abre https://github.com/new, guarda tu configuración en .\codigo\deploy-status.json
     y ofrece lanzar .\scripts\deploy.ps1.
"@
    exit 0
}

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location -Path $ProjectRoot

$WebDir = if (Test-Path -Path (Join-Path $ProjectRoot "codigo")) { "codigo" } else { "." }
$StatusFile = Join-Path (Join-Path $ProjectRoot $WebDir) "deploy-status.json"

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

function Ask-YesNo {
    param(
        [string]$Prompt,
        [bool]$DefaultYes = $true
    )
    $suffix = if ($DefaultYes) { "(S/n)" } else { "(s/N)" }
    $answer = (Read-Host "$Prompt $suffix").Trim()
    if ([string]::IsNullOrWhiteSpace($answer)) {
        return $DefaultYes
    }
    return ($answer -match "^[sSyY]")
}

function Save-ConfiguredStatus {
    param([string]$GhUser, [string]$GhRepo)
    if ([string]::IsNullOrWhiteSpace($GhUser)) { return }
    $userLower = $GhUser.ToLower()
    $publicUrl = if ($GhRepo -ieq "$GhUser.github.io") {
        "https://$userLower.github.io/"
    }
    else {
        "https://$userLower.github.io/$GhRepo/"
    }
    $repoUrl = "https://github.com/$GhUser/$GhRepo"
    $payload = [ordered]@{
        projectName       = "Ideario Digital"
        webDir            = $WebDir
        githubUser        = $GhUser
        repoName          = $GhRepo
        branch            = "main"
        port              = 8000
        status            = "configured"
        deployMethod      = "github-pages-workflow"
        publicUrl         = $publicUrl
        repoUrl           = $repoUrl
        pagesSettingsUrl  = "$repoUrl/settings/pages"
        lastDeployAt      = $null
        lastCommitMessage = ""
    }
    $json = $payload | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText($StatusFile, $json + "`n", (New-Object System.Text.UTF8Encoding($false)))
}

# ------------------------------------------------------------------------------
# BIENVENIDA
# ------------------------------------------------------------------------------
Write-Banner "IDEARIO DIGITAL — Asistente de Cuenta GitHub (PowerShell)"
Write-Host ""
Write-Host "  Este asistente te guiará en 4 pasos rápidos:" -ForegroundColor White
Write-Host "    [1] Crear tu cuenta GRATIS en GitHub (en tu navegador oficial)"
Write-Host "    [2] Configurar Git en tu computadora con tu nueva cuenta"
Write-Host "    [3] Preparar tu autenticación con GitHub"
Write-Host "    [4] Crear tu repositorio público vacío y sincronizar .\$WebDir\deploy-status.json"
Write-Host ""
Write-Host "  Costo total: `$0 (no pide tarjeta de crédito)." -ForegroundColor Green
Write-Host ""
Read-Host "Presiona Enter para comenzar" | Out-Null

# ------------------------------------------------------------------------------
# PASO 1: ABRIR EL REGISTRO OFICIAL DE GITHUB
# ------------------------------------------------------------------------------
Write-Banner "[PASO 1/4] Crear tu cuenta GRATIS en GitHub"
Write-Host ""
Write-Host "  Consejos antes de registrarte:" -ForegroundColor Yellow
Write-Host "    - Usa un correo al que tengas acceso ahora (recibirás un código de 8 dígitos)."
Write-Host "    - Elige un nombre de usuario corto, sin espacios ni tildes (ej. ana-dev)."
Write-Host "      Ese usuario aparecerá en tu URL pública: https://tu-usuario.github.io/ideario-digital/"
Write-Host "    - Cuando pregunte por el plan, elige siempre FREE (`$0)."
Write-Host ""

if (Ask-YesNo "¿Abrir https://github.com/signup en tu navegador ahora?" $true) {
    Write-Host "Abriendo https://github.com/signup ..." -ForegroundColor Green
    Start-Process "https://github.com/signup"
}
else {
    Write-Host "Puedes abrirlo manualmente en: https://github.com/signup" -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "Completa el formulario y verifica tu correo en el navegador." -ForegroundColor Yellow
Read-Host "Cuando ya tengas tu cuenta creada, presiona Enter para continuar" | Out-Null

if (-not [string]::IsNullOrWhiteSpace($User)) {
    $inputUser = (Read-Host "Nombre de usuario de GitHub [$User]").Trim()
    $ghUser = if ([string]::IsNullOrWhiteSpace($inputUser)) { $User.Trim() } else { $inputUser }
}
else {
    $ghUser = (Read-Host "Escribe el nombre de usuario de GitHub que elegiste (ej. ana-dev)").Trim()
}

$inputRepo = (Read-Host "Nombre planeado para tu repositorio [$Repo]").Trim()
$ghRepo = if ([string]::IsNullOrWhiteSpace($inputRepo)) { $Repo.Trim() } else { $inputRepo }

# ------------------------------------------------------------------------------
# PASO 2: VERIFICAR GIT Y CONFIGURAR NOMBRE Y CORREO
# ------------------------------------------------------------------------------
Write-Banner "[PASO 2/4] Verificar y configurar Git en tu computadora"
Write-Host ""

if (-not (Test-CommandExists "git")) {
    Write-Host "[AVISO] Git aún no está instalado en tu Windows." -ForegroundColor Red
    Write-Host "Git es necesario para subir tu proyecto desde tu PC hacia GitHub." -ForegroundColor Yellow
    Write-Host ""
    if (Ask-YesNo "¿Abrir https://git-scm.com/downloads para descargar Git gratis?" $true) {
        Start-Process "https://git-scm.com/downloads"
    }
    Write-Host ""
    Write-Host "Instala Git dejando todas las opciones en 'Siguiente', luego cierra esta" -ForegroundColor Yellow
    Write-Host "ventana y vuelve a ejecutar este script."
}
else {
    $gitVer = git --version
    Write-Host "Git detectado: $gitVer" -ForegroundColor Green
    Write-Host ""

    $curName = (git config --global user.name 2>$null)
    $curEmail = (git config --global user.email 2>$null)

    if (-not [string]::IsNullOrWhiteSpace($curName)) {
        Write-Host "  Nombre actual en Git: $curName" -ForegroundColor DarkGray
    }
    if (-not [string]::IsNullOrWhiteSpace($curEmail)) {
        Write-Host "  Correo actual en Git: $curEmail" -ForegroundColor DarkGray
    }

    Write-Host ""
    $newName = (Read-Host "Tu nombre completo para Git (Enter para conservar el actual)").Trim()
    if (-not [string]::IsNullOrWhiteSpace($newName)) {
        git config --global user.name $newName
        $curName = $newName
    }

    $newEmail = (Read-Host "Correo de tu cuenta de GitHub (Enter para conservar el actual)").Trim()
    if (-not [string]::IsNullOrWhiteSpace($newEmail)) {
        git config --global user.email $newEmail
        $curEmail = $newEmail
    }

    Write-Host ""
    Write-Host "Configuración global de Git guardada:" -ForegroundColor Green
    Write-Host "  user.name  = $curName"
    Write-Host "  user.email = $curEmail"
}

# ------------------------------------------------------------------------------
# PASO 3: PREPARAR AUTENTICACIÓN CON GITHUB
# ------------------------------------------------------------------------------
Write-Banner "[PASO 3/4] Autenticación con GitHub"
Write-Host ""
Write-Host "  Importante: GitHub NO acepta tu contraseña normal desde la terminal." -ForegroundColor Yellow
Write-Host "  En Windows, Git Credential Manager abrirá una ventana del navegador"
Write-Host "  ('Sign in with your browser') la primera vez que subas tu proyecto."
Write-Host ""

if (Test-CommandExists "gh") {
    Write-Host "Se detectó GitHub CLI (gh) instalado en tu equipo." -ForegroundColor Green
    if (Ask-YesNo "¿Quieres iniciar sesión ahora con 'gh auth login'?" $true) {
        gh auth login
    }
}
else {
    Write-Host "Alternativa universal: Personal Access Token (ghp_...) con permiso 'repo':" -ForegroundColor DarkGray
    Write-Host "  https://github.com/settings/tokens/new" -ForegroundColor DarkGray
    if (Ask-YesNo "¿Quieres abrir la página de tokens ahora?" $false) {
        Start-Process "https://github.com/settings/tokens/new"
    }
}

# ------------------------------------------------------------------------------
# PASO 4: CREAR PRIMER REPOSITORIO PÚBLICO Y GUARDAR CONFIGURACIÓN
# ------------------------------------------------------------------------------
Write-Banner "[PASO 4/4] Crear tu repositorio público y vacío"
Write-Host ""
Write-Host "  Reglas importantes al crear tu repositorio en GitHub:" -ForegroundColor Yellow
Write-Host "    1. Nombre corto sin espacios (ej. $ghRepo)"
Write-Host "    2. Visibilidad: Public (obligatorio para GitHub Pages gratis)"
Write-Host "    3. NO marques 'Add a README' (déjalo completamente vacío)"
Write-Host ""

if (Ask-YesNo "¿Abrir https://github.com/new en tu navegador ahora?" $true) {
    Start-Process "https://github.com/new"
}

if (-not [string]::IsNullOrWhiteSpace($ghUser)) {
    Save-ConfiguredStatus -GhUser $ghUser -GhRepo $ghRepo
    Write-Host "Cuenta sincronizada en .\$WebDir\deploy-status.json ($ghUser/$ghRepo)." -ForegroundColor Green
}

# ------------------------------------------------------------------------------
# RESUMEN FINAL Y SIGUIENTE PASO
# ------------------------------------------------------------------------------
Write-Banner "¡TODO LISTO PARA PUBLICAR IDEARIO DIGITAL EN GITHUB PAGES!"
Write-Host ""
if (-not [string]::IsNullOrWhiteSpace($ghUser)) {
    $previewUrl = "https://$($ghUser.ToLower()).github.io/$ghRepo/"
    Write-Host "  Tu futura URL pública:" -ForegroundColor White
    Write-Host "  $previewUrl" -ForegroundColor Green
    Write-Host ""
}
Write-Host "  Siguiente paso:" -ForegroundColor Yellow
Write-Host "    Ejecuta: powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action deploy -User $(if ($ghUser) { $ghUser } else { 'tu-usuario' }) -Repo $ghRepo"
Write-Host "    (o ejecuta .\scripts\deploy.ps1 y elige la opción [2])."
Write-Host ""

$deployScript = Join-Path $PSScriptRoot "deploy.ps1"
if (Test-Path -Path $deployScript) {
    if (Ask-YesNo "¿Ya creaste tu repositorio vacío y deseas ejecutar deploy.ps1 ahora?" $false) {
        if (-not [string]::IsNullOrWhiteSpace($ghUser)) {
            & $deployScript -Action deploy -User $ghUser -Repo $ghRepo
        }
        else {
            & $deployScript
        }
    }
}
