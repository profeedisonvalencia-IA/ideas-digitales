#!/usr/bin/env bash
# ==============================================================================
# ARCHIVO: scripts/crear-cuenta-github.sh
# SISTEMA: Linux y macOS (Bash)
# PROPÓSITO: Asistente interactivo integrado con Ideario Digital (./codigo):
#            1) Abre el registro oficial GRATIS de GitHub en tu navegador
#            2) Verifica si Git está instalado y configura tu nombre y correo
#            3) Prepara tu autenticación con GitHub (gh CLI o Personal Access Token)
#            4) Abre la creación de tu repositorio público y guarda tu usuario
#               en ./codigo/deploy-status.json para que ./scripts/deploy.sh y
#               la propia web lo detecten automáticamente.
#
# CÓMO EJECUTARLO (desde la carpeta raíz del proyecto):
#   chmod +x scripts/crear-cuenta-github.sh
#   ./scripts/crear-cuenta-github.sh
#   ./scripts/crear-cuenta-github.sh --user tu-usuario --repo ideario-digital
# ==============================================================================

set -euo pipefail

if [[ -t 1 ]]; then
  C_RESET='\033[0m'
  C_BOLD='\033[1m'
  C_CYAN='\033[0;36m'
  C_GREEN='\033[0;32m'
  C_YELLOW='\033[1;33m'
  C_RED='\033[0;31m'
else
  C_RESET='' C_BOLD='' C_CYAN='' C_GREEN='' C_YELLOW='' C_RED=''
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

WEB_DIR="codigo"
[[ -d "${PROJECT_ROOT}/codigo" ]] || WEB_DIR="."
STATUS_FILE="${PROJECT_ROOT}/${WEB_DIR}/deploy-status.json"

CLI_USER=""
CLI_REPO="ideario-digital"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --user)
      CLI_USER="${2:-}"
      shift 2
      ;;
    --repo)
      CLI_REPO="${2:-ideario-digital}"
      shift 2
      ;;
    -h|--help)
      cat <<'EOF'
Uso: ./scripts/crear-cuenta-github.sh [--user <usuario>] [--repo <repositorio>]

Asistente interactivo para novatos (integrado con Ideario Digital):
  1. Abre el registro gratuito oficial de GitHub (https://github.com/signup).
  2. Comprueba Git y configura tu nombre y correo global.
  3. Te ayuda a autenticarte (gh auth login o Personal Access Token).
  4. Abre la creación de tu repositorio público vacío (https://github.com/new),
     guarda tu usuario en ./codigo/deploy-status.json y te conecta con ./scripts/deploy.sh.
EOF
      exit 0
      ;;
    *)
      echo -e "${C_RED}[ERROR] Opción no reconocida: $1${C_RESET}"
      exit 1
      ;;
  esac
done

print_banner() {
  echo ""
  echo -e "${C_CYAN}============================================================================${C_RESET}"
  echo -e "${C_CYAN}${C_BOLD}  $1${C_RESET}"
  echo -e "${C_CYAN}============================================================================${C_RESET}"
}

open_in_browser() {
  local target="$1"
  if command -v wslview >/dev/null 2>&1; then
    wslview "$target" >/dev/null 2>&1 &
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$target" >/dev/null 2>&1 &
  elif command -v open >/dev/null 2>&1; then
    open "$target" >/dev/null 2>&1 &
  else
    echo -e "${C_YELLOW}Abre manualmente esta dirección en tu navegador:${C_RESET} $target"
  fi
}

ask_yes_no() {
  local prompt="$1"
  local default_yes="${2:-true}"
  local suffix reply

  if [[ "${default_yes}" == "true" ]]; then
    suffix="(S/n)"
  else
    suffix="(s/N)"
  fi

  read -r -p "${prompt} ${suffix}: " reply
  if [[ -z "${reply}" ]]; then
    [[ "${default_yes}" == "true" ]]
    return
  fi
  [[ "${reply}" =~ ^[sSyY] ]]
}

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

save_configured_status() {
  local gh_user="$1"
  local gh_repo="$2"
  [[ -n "${gh_user}" ]] || return 0

  local gh_user_lower gh_repo_lower public_url repo_url pages_url
  gh_user_lower="$(printf '%s' "${gh_user}" | tr '[:upper:]' '[:lower:]')"
  gh_repo_lower="$(printf '%s' "${gh_repo}" | tr '[:upper:]' '[:lower:]')"
  if [[ "${gh_repo_lower}" == "${gh_user_lower}.github.io" ]]; then
    public_url="https://${gh_user_lower}.github.io/"
  else
    public_url="https://${gh_user_lower}.github.io/${gh_repo}/"
  fi
  repo_url="https://github.com/${gh_user}/${gh_repo}"
  pages_url="${repo_url}/settings/pages"

  cat > "${STATUS_FILE}" <<EOF
{
  "projectName": "Ideario Digital",
  "webDir": "$(json_escape "${WEB_DIR}")",
  "githubUser": "$(json_escape "${gh_user}")",
  "repoName": "$(json_escape "${gh_repo}")",
  "branch": "main",
  "port": 8000,
  "status": "configured",
  "deployMethod": "github-pages-workflow",
  "publicUrl": "$(json_escape "${public_url}")",
  "repoUrl": "$(json_escape "${repo_url}")",
  "pagesSettingsUrl": "$(json_escape "${pages_url}")",
  "lastDeployAt": null,
  "lastCommitMessage": ""
}
EOF
}

# ------------------------------------------------------------------------------
# BIENVENIDA
# ------------------------------------------------------------------------------
print_banner "IDEARIO DIGITAL — Asistente de Cuenta GitHub (Linux / macOS)"
echo ""
echo "  Este asistente te guiará en 4 pasos rápidos:"
echo "    [1] Crear tu cuenta GRATIS en GitHub (en tu navegador oficial)"
echo "    [2] Configurar Git en tu computadora con tu nueva cuenta"
echo "    [3] Preparar tu autenticación con GitHub"
echo "    [4] Crear tu repositorio público vacío y sincronizar ./${WEB_DIR}/deploy-status.json"
echo ""
echo -e "  ${C_GREEN}Costo total: \$0 (no pide tarjeta de crédito).${C_RESET}"
echo ""
read -r -p "Presiona Enter para comenzar..." _

# ------------------------------------------------------------------------------
# PASO 1: ABRIR EL REGISTRO OFICIAL DE GITHUB
# ------------------------------------------------------------------------------
print_banner "[PASO 1/4] Crear tu cuenta GRATIS en GitHub"
echo ""
echo -e "${C_YELLOW}  Consejos antes de registrarte:${C_RESET}"
echo "    - Usa un correo real al que tengas acceso ahora (recibirás un código de 8 dígitos)."
echo "    - Elige un nombre de usuario corto, sin espacios ni tildes (ej. ana-dev)."
echo "      Ese usuario aparecerá en tu URL pública: https://tu-usuario.github.io/ideario-digital/"
echo "    - Cuando pregunte por el plan, elige siempre FREE (\$0)."
echo ""

if ask_yes_no "¿Abrir https://github.com/signup en tu navegador ahora?" true; then
  echo -e "${C_GREEN}Abriendo https://github.com/signup ...${C_RESET}"
  open_in_browser "https://github.com/signup"
else
  echo "Puedes abrirlo manualmente en: https://github.com/signup"
fi

echo ""
echo -e "${C_YELLOW}Completa el formulario y verifica tu correo en el navegador.${C_RESET}"
read -r -p "Cuando ya tengas tu cuenta creada, presiona Enter para continuar..." _

if [[ -n "${CLI_USER}" ]]; then
  read -r -p "Nombre de usuario de GitHub [${CLI_USER}]: " INPUT_USER
  GH_USER="${INPUT_USER:-${CLI_USER}}"
else
  read -r -p "Escribe el nombre de usuario de GitHub que elegiste (ej. ana-dev): " GH_USER
fi

read -r -p "Nombre planeado para tu repositorio [${CLI_REPO}]: " INPUT_REPO
GH_REPO="${INPUT_REPO:-${CLI_REPO}}"

# ------------------------------------------------------------------------------
# PASO 2: VERIFICAR GIT Y CONFIGURAR IDENTIDAD
# ------------------------------------------------------------------------------
print_banner "[PASO 2/4] Verificar y configurar Git en tu computadora"
echo ""

if ! command -v git >/dev/null 2>&1; then
  echo -e "${C_RED}[AVISO] Git aún no está instalado en tu sistema.${C_RESET}"
  echo "Instálalo con el comando de tu sistema operativo:"
  echo "  Ubuntu / Debian:  sudo apt update && sudo apt install git"
  echo "  Fedora:           sudo dnf install git"
  echo "  Arch:             sudo pacman -S git"
  echo "  macOS:            xcode-select --install"
  echo ""
  echo "Después de instalar Git, vuelve a ejecutar ./scripts/crear-cuenta-github.sh"
else
  echo -e "${C_GREEN}Git detectado: $(git --version)${C_RESET}"
  echo ""

  CUR_NAME="$(git config --global user.name 2>/dev/null || true)"
  CUR_EMAIL="$(git config --global user.email 2>/dev/null || true)"

  [[ -n "${CUR_NAME}" ]] && echo "  Nombre actual en Git: ${CUR_NAME}"
  [[ -n "${CUR_EMAIL}" ]] && echo "  Correo actual en Git: ${CUR_EMAIL}"
  echo ""

  read -r -p "Tu nombre completo para Git (Enter para conservar el actual): " NEW_NAME
  if [[ -n "${NEW_NAME}" ]]; then
    git config --global user.name "${NEW_NAME}"
    CUR_NAME="${NEW_NAME}"
  fi

  read -r -p "Correo de tu cuenta de GitHub (Enter para conservar el actual): " NEW_EMAIL
  if [[ -n "${NEW_EMAIL}" ]]; then
    git config --global user.email "${NEW_EMAIL}"
    CUR_EMAIL="${NEW_EMAIL}"
  fi

  echo ""
  echo -e "${C_GREEN}Configuración global de Git guardada:${C_RESET}"
  echo "  user.name  = ${CUR_NAME}"
  echo "  user.email = ${CUR_EMAIL}"
fi

# ------------------------------------------------------------------------------
# PASO 3: PREPARAR AUTENTICACIÓN CON GITHUB
# ------------------------------------------------------------------------------
print_banner "[PASO 3/4] Autenticación con GitHub"
echo ""
echo -e "${C_YELLOW}  Importante:${C_RESET} GitHub NO acepta tu contraseña web normal al hacer 'git push'."
echo "  Usa GitHub CLI (gh auth login) o un Personal Access Token (ghp_...)."
echo ""

if command -v gh >/dev/null 2>&1; then
  echo -e "${C_GREEN}Se detectó GitHub CLI (gh) instalado en tu equipo.${C_RESET}"
  if ask_yes_no "¿Quieres iniciar sesión ahora con 'gh auth login'?" true; then
    gh auth login
  fi
else
  echo "  Opción recomendada: instala GitHub CLI desde https://cli.github.com/ y ejecuta 'gh auth login'."
  echo "  Opción rápida (Personal Access Token con permiso 'repo'):"
  echo "    https://github.com/settings/tokens/new"
  echo ""
  if ask_yes_no "¿Quieres abrir la página para crear un Personal Access Token ahora?" false; then
    open_in_browser "https://github.com/settings/tokens/new"
  fi
fi

# ------------------------------------------------------------------------------
# PASO 4: CREAR REPOSITORIO PÚBLICO Y GUARDAR CONFIGURACIÓN COMPARTIDA
# ------------------------------------------------------------------------------
print_banner "[PASO 4/4] Crear tu repositorio público y vacío"
echo ""
echo -e "${C_YELLOW}  Reglas importantes al crear tu repositorio en GitHub:${C_RESET}"
echo "    1. Nombre corto sin espacios (ej. ${GH_REPO})"
echo "    2. Visibilidad: Public (obligatorio para GitHub Pages gratis)"
echo "    3. NO marques 'Add a README' (déjalo completamente vacío)"
echo ""

if ask_yes_no "¿Abrir https://github.com/new en tu navegador ahora?" true; then
  open_in_browser "https://github.com/new"
fi

if [[ -n "${GH_USER}" ]]; then
  save_configured_status "${GH_USER}" "${GH_REPO}"
  echo -e "${C_GREEN}Cuenta sincronizada en ./${WEB_DIR}/deploy-status.json (${GH_USER}/${GH_REPO}).${C_RESET}"
fi

# ------------------------------------------------------------------------------
# RESUMEN FINAL Y SIGUIENTE PASO
# ------------------------------------------------------------------------------
print_banner "¡TODO LISTO PARA PUBLICAR IDEARIO DIGITAL EN GITHUB PAGES!"
echo ""
if [[ -n "${GH_USER}" ]]; then
  GH_USER_LOWER="$(printf '%s' "${GH_USER}" | tr '[:upper:]' '[:lower:]')"
  echo "  Tu futura URL pública:"
  echo -e "  ${C_GREEN}${C_BOLD}https://${GH_USER_LOWER}.github.io/${GH_REPO}/${C_RESET}"
  echo ""
fi
echo -e "${C_YELLOW}  Siguiente paso:${C_RESET}"
echo "    Ejecuta: ./scripts/deploy.sh --deploy --user ${GH_USER:-tu-usuario} --repo ${GH_REPO}"
echo "    (o ejecuta ./scripts/deploy.sh y elige la opción [2])."
echo ""

if [[ -f "${SCRIPT_DIR}/deploy.sh" ]]; then
  if ask_yes_no "¿Ya creaste tu repositorio vacío y deseas ejecutar ./scripts/deploy.sh ahora?" false; then
    chmod +x "${SCRIPT_DIR}/deploy.sh"
    if [[ -n "${GH_USER}" ]]; then
      exec "${SCRIPT_DIR}/deploy.sh" --deploy --user "${GH_USER}" --repo "${GH_REPO}"
    else
      exec "${SCRIPT_DIR}/deploy.sh"
    fi
  fi
fi
