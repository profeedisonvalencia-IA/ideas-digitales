#!/usr/bin/env bash
# ==============================================================================
# ARCHIVO: scripts/deploy.sh
# SISTEMA: Linux y macOS (Bash)
# PROPÓSITO: Asistente integrado con ./codigo (Ideario Digital) que permite:
#            1) Levantar vista previa local de ./codigo en tu navegador
#            2) Publicar GRATIS en GitHub Pages (actualizando deploy-status.json
#               y activando el workflow oficial de ./codigo)
#            3) Ejecutar diagnóstico del proyecto y herramientas instaladas
#            4) Lanzar el asistente de cuenta GitHub (crear-cuenta-github.sh)
#
# CÓMO EJECUTARLO (desde la carpeta raíz del proyecto):
#   chmod +x scripts/deploy.sh   # (solo necesario la primera vez)
#   ./scripts/deploy.sh
#
# EJEMPLOS DE USO DIRECTO (compatibles con la sección "Publicar" de la web):
#   ./scripts/deploy.sh --preview --port 8000
#   ./scripts/deploy.sh --deploy --user tu-usuario --repo ideario-digital
#   ./scripts/deploy.sh --check
# ==============================================================================

set -euo pipefail

# ------------------------------------------------------------------------------
# 1. COLORES PARA LA TERMINAL (solo si la salida es una terminal interactiva)
# ------------------------------------------------------------------------------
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

# ------------------------------------------------------------------------------
# 2. DETECTAR CARPETA RAÍZ Y CARPETA WEB (./codigo) AUTOMÁTICAMENTE
# ------------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

if [[ -f "${PROJECT_ROOT}/codigo/index.html" ]]; then
  WEB_DIR="codigo"
  WEB_DIR_ABS="${PROJECT_ROOT}/codigo"
elif [[ -f "${PROJECT_ROOT}/index.html" ]]; then
  WEB_DIR="."
  WEB_DIR_ABS="${PROJECT_ROOT}"
else
  echo -e "${C_RED}[ERROR] No se encontró 'codigo/index.html' ni 'index.html' en: ${PROJECT_ROOT}${C_RESET}"
  echo "Asegúrate de mantener este script dentro de la carpeta 'scripts/'."
  exit 1
fi

STATUS_FILE="${WEB_DIR_ABS}/deploy-status.json"
CONFIG_FILE="${PROJECT_ROOT}/deploy-config.json"

# ------------------------------------------------------------------------------
# 3. ARGUMENTOS DE LÍNEA DE COMANDOS (generados también por la app web)
# ------------------------------------------------------------------------------
ACTION=""
CLI_USER=""
CLI_REPO=""
CLI_PORT=""
CLI_MESSAGE=""
NON_INTERACTIVE=false

print_help() {
  cat <<'EOF'
Uso: ./scripts/deploy.sh [opciones]

Asistente integrado para Ideario Digital (./codigo -> GitHub Pages):
  (sin argumentos)      Abre el menú interactivo.
  --preview             Inicia la vista previa local de ./codigo.
  --deploy              Publica el proyecto en GitHub Pages y actualiza deploy-status.json.
  --check               Verifica archivos web, workflow, Git y autenticación.
  --setup               Abre el asistente crear-cuenta-github.sh.
  --user <usuario>      Usuario de GitHub (ej. ana-dev).
  --repo <repositorio>  Nombre del repositorio (ej. ideario-digital).
  --port <puerto>       Puerto para vista previa local (por defecto: 8000).
  --message "<texto>"   Mensaje del commit para Git.
  --non-interactive     Usa los parámetros/configuración sin pausas interactivas.
  -h, --help            Muestra esta ayuda.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --preview)
      ACTION="preview"
      shift
      ;;
    --deploy)
      ACTION="deploy"
      shift
      ;;
    --check)
      ACTION="check"
      shift
      ;;
    --setup)
      ACTION="setup"
      shift
      ;;
    --user)
      CLI_USER="${2:-}"
      shift 2
      ;;
    --repo)
      CLI_REPO="${2:-}"
      shift 2
      ;;
    --port)
      CLI_PORT="${2:-}"
      shift 2
      ;;
    --message|-m)
      CLI_MESSAGE="${2:-}"
      shift 2
      ;;
    --non-interactive)
      NON_INTERACTIVE=true
      shift
      ;;
    -h|--help)
      print_help
      exit 0
      ;;
    *)
      echo -e "${C_RED}[ERROR] Opción no reconocida: $1${C_RESET}"
      echo "Usa './scripts/deploy.sh --help' para ver las opciones disponibles."
      exit 1
      ;;
  esac
done

# ------------------------------------------------------------------------------
# 4. FUNCIONES AUXILIARES
# ------------------------------------------------------------------------------
print_banner() {
  echo ""
  echo -e "${C_CYAN}============================================================================${C_RESET}"
  echo -e "${C_CYAN}${C_BOLD}  $1${C_RESET}"
  echo -e "${C_CYAN}============================================================================${C_RESET}"
}

copy_to_clipboard() {
  local text="$1"
  if command -v wl-copy >/dev/null 2>&1; then
    printf '%s' "$text" | wl-copy && return 0
  elif command -v xclip >/dev/null 2>&1; then
    printf '%s' "$text" | xclip -selection clipboard && return 0
  elif command -v xsel >/dev/null 2>&1; then
    printf '%s' "$text" | xsel --clipboard --input && return 0
  elif command -v pbcopy >/dev/null 2>&1; then
    printf '%s' "$text" | pbcopy && return 0
  fi
  return 1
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
    echo "Abre manualmente esta dirección en tu navegador: $target"
  fi
}

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/}"
  printf '%s' "$s"
}

read_json_field() {
  local file="$1"
  local key="$2"
  [[ -f "$file" ]] || return 0

  if command -v python3 >/dev/null 2>&1; then
    python3 - "$file" "$key" <<'PY' 2>/dev/null || true
import json, sys
try:
    with open(sys.argv[1], "r", encoding="utf-8") as fh:
        data = json.load(fh)
    val = data.get(sys.argv[2], "")
    if val is None:
        val = ""
    print(str(val).strip())
except Exception:
    pass
PY
  else
    sed -nE "s/.*\"${key}\"[[:space:]]*:[[:space:]]*\"([^\"]*)\".*/\1/p" "$file" | head -n 1
  fi
}

load_saved_config() {
  CFG_USER=""
  CFG_REPO=""
  CFG_PORT=""
  CFG_MESSAGE=""

  if [[ -f "${CONFIG_FILE}" ]]; then
    CFG_USER="$(read_json_field "${CONFIG_FILE}" "githubUser")"
    CFG_REPO="$(read_json_field "${CONFIG_FILE}" "repoName")"
    CFG_PORT="$(read_json_field "${CONFIG_FILE}" "port")"
    CFG_MESSAGE="$(read_json_field "${CONFIG_FILE}" "commitMessage")"
  fi

  if [[ -f "${STATUS_FILE}" ]]; then
    [[ -z "${CFG_USER}" ]] && CFG_USER="$(read_json_field "${STATUS_FILE}" "githubUser")"
    [[ -z "${CFG_REPO}" ]] && CFG_REPO="$(read_json_field "${STATUS_FILE}" "repoName")"
    [[ -z "${CFG_PORT}" ]] && CFG_PORT="$(read_json_field "${STATUS_FILE}" "port")"
    [[ -z "${CFG_MESSAGE}" ]] && CFG_MESSAGE="$(read_json_field "${STATUS_FILE}" "lastCommitMessage")"
  fi

  CFG_USER="${CLI_USER:-${CFG_USER}}"
  CFG_REPO="${CLI_REPO:-${CFG_REPO}}"
  CFG_PORT="${CLI_PORT:-${CFG_PORT:-8000}}"
  CFG_MESSAGE="${CLI_MESSAGE:-${CFG_MESSAGE}}"
}

write_deploy_status() {
  local status_val="$1"
  local gh_user="$2"
  local gh_repo="$3"
  local public_url="$4"
  local repo_url="$5"
  local pages_url="$6"
  local port_val="$7"
  local commit_msg="$8"
  local deploy_method="$9"
  local timestamp
  timestamp="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

  cat > "${STATUS_FILE}" <<EOF
{
  "projectName": "Ideario Digital",
  "webDir": "$(json_escape "${WEB_DIR}")",
  "githubUser": "$(json_escape "${gh_user}")",
  "repoName": "$(json_escape "${gh_repo}")",
  "branch": "main",
  "port": ${port_val:-8000},
  "status": "$(json_escape "${status_val}")",
  "deployMethod": "$(json_escape "${deploy_method}")",
  "publicUrl": "$(json_escape "${public_url}")",
  "repoUrl": "$(json_escape "${repo_url}")",
  "pagesSettingsUrl": "$(json_escape "${pages_url}")",
  "lastDeployAt": "$(json_escape "${timestamp}")",
  "lastCommitMessage": "$(json_escape "${commit_msg}")"
}
EOF
}

extract_github_user_repo() {
  local url="$1"
  if [[ "${url}" =~ github\.com[:/]([^/]+)/([^/]+)$ ]]; then
    GH_USER="${BASH_REMATCH[1]}"
    GH_REPO="${BASH_REMATCH[2]}"
    GH_REPO="${GH_REPO%.git}"
    GH_REPO="${GH_REPO%/}"
  fi
}

check_web_files() {
  local missing=0
  for required in "index.html" "styles.css" "app.js"; do
    if [[ ! -f "${WEB_DIR_ABS}/${required}" ]]; then
      echo -e "${C_RED}  [FALTA] ${WEB_DIR}/${required}${C_RESET}"
      missing=1
    fi
  done
  return "${missing}"
}

run_diagnostics() {
  print_banner "DIAGNÓSTICO DE INTEGRACIÓN Y DEPLOY — Ideario Digital"
  echo "  Carpeta raíz: ${PROJECT_ROOT}"
  echo "  Carpeta web:  ${WEB_DIR}/"
  echo ""

  local ok=0
  for f in "index.html" "styles.css" "app.js" "deploy-status.json"; do
    if [[ -f "${WEB_DIR_ABS}/${f}" ]]; then
      echo -e "  ${C_GREEN}[OK]${C_RESET} ${WEB_DIR}/${f}"
    else
      echo -e "  ${C_YELLOW}[AVISO]${C_RESET} Falta ${WEB_DIR}/${f}"
      [[ "$f" != "deploy-status.json" ]] && ok=1
    fi
  done

  if [[ -f "${PROJECT_ROOT}/.github/workflows/deploy-pages.yml" ]]; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} .github/workflows/deploy-pages.yml (publica ./codigo automáticamente)"
  else
    echo -e "  ${C_YELLOW}[AVISO]${C_RESET} No se encontró .github/workflows/deploy-pages.yml"
  fi

  if [[ -f "${PROJECT_ROOT}/index.html" ]]; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} index.html raíz (redirección de respaldo a ./codigo/)"
  else
    echo -e "  ${C_YELLOW}[AVISO]${C_RESET} No se encontró index.html de respaldo en la raíz"
  fi

  if [[ -f "${PROJECT_ROOT}/.nojekyll" ]]; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} .nojekyll presente"
  else
    echo -e "  ${C_YELLOW}[AVISO]${C_RESET} Falta .nojekyll (se creará automáticamente al publicar)"
  fi

  echo ""
  if command -v git >/dev/null 2>&1; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} Git instalado: $(git --version)"
  else
    echo -e "  ${C_RED}[ERROR]${C_RESET} Git no está instalado"
    ok=1
  fi

  if command -v python3 >/dev/null 2>&1; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} Python 3 instalado (vista previa local disponible)"
  elif command -v python >/dev/null 2>&1; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} Python instalado (vista previa local disponible)"
  else
    echo -e "  ${C_YELLOW}[AVISO]${C_RESET} Python no detectado (se abrirá archivo local en navegador)"
  fi

  if command -v gh >/dev/null 2>&1; then
    if gh auth status >/dev/null 2>&1; then
      echo -e "  ${C_GREEN}[OK]${C_RESET} GitHub CLI (gh) instalado y autenticado"
    else
      echo -e "  ${C_YELLOW}[AVISO]${C_RESET} GitHub CLI (gh) instalado pero sin sesión ('gh auth login')"
    fi
  else
    echo -e "  ${C_YELLOW}[INFO]${C_RESET} GitHub CLI (gh) no instalado (opcional; puedes usar Git normal)"
  fi

  local remote_url
  remote_url="$(git remote get-url origin 2>/dev/null || true)"
  if [[ -n "${remote_url}" ]]; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} Remoto Git 'origin': ${remote_url}"
  else
    echo -e "  ${C_YELLOW}[INFO]${C_RESET} Remoto Git 'origin' aún no configurado"
  fi

  if [[ -f "${CONFIG_FILE}" ]]; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} Configuración cargada desde deploy-config.json"
  fi

  echo ""
  if [[ "${ok}" -eq 0 ]]; then
    echo -e "${C_GREEN}Resultado: Proyecto listo para vista previa y publicación en GitHub Pages.${C_RESET}"
  else
    echo -e "${C_RED}Resultado: Hay requisitos faltantes. Revisa los mensajes de arriba.${C_RESET}"
  fi
  return "${ok}"
}

run_local_preview() {
  print_banner "Iniciando vista previa local de Ideario Digital (./${WEB_DIR})"
  local port="${CFG_PORT:-8000}"

  if ! [[ "${port}" =~ ^[0-9]+$ ]] || (( port < 1024 || port > 65535 )); then
    echo -e "${C_YELLOW}Puerto '${port}' inválido. Usando 8000.${C_RESET}"
    port=8000
  fi

  if command -v python3 >/dev/null 2>&1; then
    echo -e "${C_GREEN}Python 3 detectado. Sirviendo ./${WEB_DIR} en: http://localhost:${port}${C_RESET}"
    echo -e "${C_YELLOW}Presiona Ctrl + C cuando quieras detener el servidor.${C_RESET}"
    open_in_browser "http://localhost:${port}"
    (cd "${WEB_DIR_ABS}" && python3 -m http.server "${port}")
  elif command -v python >/dev/null 2>&1; then
    echo -e "${C_GREEN}Python detectado. Sirviendo ./${WEB_DIR} en: http://localhost:${port}${C_RESET}"
    echo -e "${C_YELLOW}Presiona Ctrl + C cuando quieras detener el servidor.${C_RESET}"
    open_in_browser "http://localhost:${port}"
    (cd "${WEB_DIR_ABS}" && python -m http.server "${port}")
  else
    echo "No se encontró Python. Abriendo ${WEB_DIR}/index.html directamente en el navegador..."
    open_in_browser "${WEB_DIR_ABS}/index.html"
    echo -e "${C_YELLOW}Nota: file:/// solo se ve en tu equipo. Usa --deploy para obtener tu URL pública.${C_RESET}"
  fi
}

run_github_deploy() {
  print_banner "Publicando Ideario Digital gratis en GitHub Pages"

  if ! check_web_files; then
    echo -e "${C_RED}[ERROR] Faltan archivos principales de la aplicación web en ./${WEB_DIR}.${C_RESET}"
    exit 1
  fi

  # Paso 1: Verificar que Git esté instalado
  if ! command -v git >/dev/null 2>&1; then
    echo -e "${C_RED}[ERROR] Git no está instalado en tu sistema.${C_RESET}"
    echo "Instálalo con uno de estos comandos según tu sistema:"
    echo "  Ubuntu / Debian:  sudo apt update && sudo apt install git"
    echo "  Fedora:           sudo dnf install git"
    echo "  Arch:             sudo pacman -S git"
    echo "  macOS:            xcode-select --install"
    exit 1
  fi

  # Asegurar .nojekyll para evitar conflictos con Jekyll en GitHub Pages
  [[ -f "${PROJECT_ROOT}/.nojekyll" ]] || : > "${PROJECT_ROOT}/.nojekyll"

  # Paso 2: Inicializar repositorio Git local en la rama "main"
  if [[ ! -d ".git" ]]; then
    echo -e "${C_CYAN}[1/6] Inicializando repositorio Git local en la rama 'main'...${C_RESET}"
    if ! git init -b main >/dev/null 2>&1; then
      git init
      git checkout -b main
    fi
  else
    echo -e "${C_CYAN}[1/6] Repositorio Git ya existente. Asegurando rama 'main'...${C_RESET}"
    git branch -M main
  fi

  # Paso 3: Verificar que Git tenga nombre y correo configurados
  if [[ -z "$(git config user.name || true)" ]]; then
    if [[ "${NON_INTERACTIVE}" == "true" ]]; then
      echo -e "${C_RED}[ERROR] Falta configurar 'git config user.name'. Ejecuta ./scripts/crear-cuenta-github.sh primero.${C_RESET}"
      exit 1
    fi
    echo ""
    echo -e "${C_YELLOW}Configuración inicial de Git (solo se pide una vez):${C_RESET}"
    read -r -p "Escribe tu nombre (ej. Ana Pérez): " NEW_NAME
    git config user.name "${NEW_NAME}"
  fi
  if [[ -z "$(git config user.email || true)" ]]; then
    if [[ "${NON_INTERACTIVE}" == "true" ]]; then
      echo -e "${C_RED}[ERROR] Falta configurar 'git config user.email'. Ejecuta ./scripts/crear-cuenta-github.sh primero.${C_RESET}"
      exit 1
    fi
    read -r -p "Escribe el correo de tu cuenta de GitHub: " NEW_EMAIL
    git config user.email "${NEW_EMAIL}"
  fi

  # Paso 4: Verificar o configurar el repositorio remoto ("origin")
  REMOTE_URL="$(git remote get-url origin 2>/dev/null || true)"
  GH_USER="${CFG_USER}"
  GH_REPO="${CFG_REPO:-ideario-digital}"

  local gh_ready=false
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    gh_ready=true
  fi

  if [[ -z "${REMOTE_URL}" ]]; then
    echo ""
    echo -e "${C_CYAN}[2/6] Conectando tu proyecto con GitHub...${C_RESET}"

    if [[ "${NON_INTERACTIVE}" != "true" ]]; then
      echo -e "${C_YELLOW}Antes de continuar, crea un repositorio PÚBLICO y VACÍO en: https://github.com/new${C_RESET}"
      echo "(No marques 'Add a README')."
      echo ""

      if [[ -n "${GH_USER}" ]]; then
        read -r -p "Usuario de GitHub [${GH_USER}]: " INPUT_USER
        GH_USER="${INPUT_USER:-${GH_USER}}"
      else
        read -r -p "Escribe tu usuario de GitHub (ej. ana-dev): " GH_USER
      fi

      read -r -p "Nombre de tu repositorio [${GH_REPO}]: " INPUT_REPO
      GH_REPO="${INPUT_REPO:-${GH_REPO}}"
    fi

    if [[ -z "${GH_USER}" || -z "${GH_REPO}" ]]; then
      echo -e "${C_RED}[ERROR] El usuario y el nombre del repositorio son obligatorios.${C_RESET}"
      exit 1
    fi

    if [[ "${gh_ready}" == "true" && "${NON_INTERACTIVE}" != "true" ]]; then
      read -r -p "Se detectó GitHub CLI (gh) autenticado. ¿Crear el repo '${GH_USER}/${GH_REPO}' automáticamente? (s/N): " CREATE_GH
      if [[ "${CREATE_GH}" =~ ^[sSyY]$ ]]; then
        gh repo create "${GH_USER}/${GH_REPO}" --public || true
      fi
    fi

    REMOTE_URL="https://github.com/${GH_USER}/${GH_REPO}.git"
    git remote add origin "${REMOTE_URL}"
    echo -e "${C_GREEN}Remoto configurado: ${REMOTE_URL}${C_RESET}"
  else
    echo -e "${C_CYAN}[2/6] Remoto ya configurado: ${REMOTE_URL}${C_RESET}"
    extract_github_user_repo "${REMOTE_URL}"
    if [[ -n "${CLI_USER}" && -n "${CLI_REPO}" && ( "${CLI_USER}" != "${GH_USER}" || "${CLI_REPO}" != "${GH_REPO}" ) ]]; then
      REMOTE_URL="https://github.com/${CLI_USER}/${CLI_REPO}.git"
      git remote set-url origin "${REMOTE_URL}"
      GH_USER="${CLI_USER}"
      GH_REPO="${CLI_REPO}"
      echo -e "${C_GREEN}Remoto actualizado con tus parámetros: ${REMOTE_URL}${C_RESET}"
    fi
  fi

  # Calcular URLs exactas de GitHub Pages ANTES del commit para actualizar deploy-status.json
  local gh_user_lower gh_repo_lower public_url repo_url settings_pages_url deploy_method
  gh_user_lower="$(printf '%s' "${GH_USER}" | tr '[:upper:]' '[:lower:]')"
  gh_repo_lower="$(printf '%s' "${GH_REPO}" | tr '[:upper:]' '[:lower:]')"

  if [[ -n "${gh_user_lower}" && -n "${gh_repo_lower}" ]]; then
    if [[ "${gh_repo_lower}" == "${gh_user_lower}.github.io" ]]; then
      public_url="https://${gh_user_lower}.github.io/"
    else
      public_url="https://${gh_user_lower}.github.io/${GH_REPO}/"
    fi
    repo_url="https://github.com/${GH_USER}/${GH_REPO}"
    settings_pages_url="https://github.com/${GH_USER}/${GH_REPO}/settings/pages"
  else
    public_url=""
    repo_url="${REMOTE_URL}"
    settings_pages_url="https://github.com"
  fi

  if [[ -f "${PROJECT_ROOT}/.github/workflows/deploy-pages.yml" ]]; then
    deploy_method="github-pages-workflow"
  else
    deploy_method="github-pages-branch"
  fi

  local commit_msg="${CFG_MESSAGE}"
  if [[ -z "${commit_msg}" ]]; then
    if [[ "${NON_INTERACTIVE}" == "true" ]]; then
      commit_msg="Publicar Ideario Digital en GitHub Pages"
    else
      read -r -p "Mensaje breve del cambio (Enter para usar uno automático): " INPUT_MSG
      commit_msg="${INPUT_MSG:-Publicar Ideario Digital en GitHub Pages}"
    fi
  fi

  # Paso 5: Actualizar manifiesto compartido ./codigo/deploy-status.json
  echo ""
  echo -e "${C_CYAN}[3/6] Sincronizando metadatos de publicación en ${WEB_DIR}/deploy-status.json...${C_RESET}"
  write_deploy_status \
    "deployed" \
    "${GH_USER}" \
    "${GH_REPO}" \
    "${public_url}" \
    "${repo_url}" \
    "${settings_pages_url}" \
    "${CFG_PORT:-8000}" \
    "${commit_msg}" \
    "${deploy_method}"

  # Paso 6: Preparar archivos (git add) y crear commit
  echo -e "${C_CYAN}[4/6] Empaquetando archivos (git add . + git commit)...${C_RESET}"
  git add .

  if git diff --cached --quiet; then
    echo "No hay cambios nuevos que guardar. Continuando con el envío..."
  else
    git commit -m "${commit_msg}"
  fi

  # Paso 7: Subir el proyecto a GitHub (git push)
  echo ""
  echo -e "${C_CYAN}[5/6] Subiendo archivos a GitHub (git push -u origin main)...${C_RESET}"
  if ! git push -u origin main; then
    echo ""
    echo -e "${C_RED}[ERROR] No se pudo subir el proyecto a GitHub.${C_RESET}"
    echo "Revisa que:"
    echo "  1. El repositorio '${GH_REPO}' exista en tu cuenta '${GH_USER}'."
    echo "  2. Tengas tus credenciales configuradas (Token HTTPS, llave SSH o 'gh auth login')."
    echo "  3. Tengas conexión a internet."
    exit 1
  fi

  # Paso 8: Activar GitHub Pages automáticamente si 'gh' está autenticado
  local pages_auto_note="Actívalo manualmente en Settings -> Pages si es tu primer deploy."
  if [[ "${gh_ready}" == "true" && -n "${GH_USER}" && -n "${GH_REPO}" ]]; then
    echo -e "${C_CYAN}[6/6] Activando GitHub Pages automáticamente con 'gh'...${C_RESET}"
    if [[ "${deploy_method}" == "github-pages-workflow" ]]; then
      if gh api -X POST "repos/${GH_USER}/${GH_REPO}/pages" -f "build_type=workflow" >/dev/null 2>&1 \
        || gh api -X PUT "repos/${GH_USER}/${GH_REPO}/pages" -f "build_type=workflow" >/dev/null 2>&1; then
        pages_auto_note="Activado automáticamente con GitHub Actions (publicando ./${WEB_DIR})."
      elif gh api -X POST "repos/${GH_USER}/${GH_REPO}/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1; then
        pages_auto_note="Activado automáticamente desde rama main (/ root)."
      fi
    else
      if gh api -X POST "repos/${GH_USER}/${GH_REPO}/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1; then
        pages_auto_note="Activado automáticamente desde rama main (/ root)."
      fi
    fi
  else
    echo -e "${C_CYAN}[6/6] Finalizando registro local de tu URL pública...${C_RESET}"
  fi

  # Guardamos la URL en un archivo local (ignorado en .gitignore)
  cat > "${PROJECT_ROOT}/MI-URL-PUBLICA.txt" <<EOF
Tu URL pública de Ideario Digital:
${public_url}

Repositorio en GitHub:
${repo_url}

Configuración de GitHub Pages:
${settings_pages_url}
EOF

  local clip_msg
  if [[ -n "${public_url}" ]] && copy_to_clipboard "${public_url}"; then
    clip_msg="Sí (ya puedes pegarla con Ctrl + V / Cmd + V)"
  else
    clip_msg="Cópiala manualmente desde la línea verde de arriba"
  fi

  print_banner "¡LISTO! IDEARIO DIGITAL YA ESTÁ EN GITHUB"
  echo ""
  echo -e "  Tu dirección URL pública:"
  echo -e "  ${C_GREEN}${C_BOLD}${public_url:-Revisa Settings -> Pages en GitHub}${C_RESET}"
  echo ""
  echo "  - Estado GitHub Pages:     ${pages_auto_note}"
  echo "  - Copiada al portapapeles: ${clip_msg}"
  echo "  - Guardada también en:     MI-URL-PUBLICA.txt"
  echo "  - Web sincronizada en:     ${WEB_DIR}/deploy-status.json"
  echo ""
  echo -e "${C_YELLOW}  SI ES TU PRIMER DEPLOY SIN 'gh', ACTIVA PAGES EN 3 CLICS:${C_RESET}"
  echo "    1. Abre: ${settings_pages_url}"
  echo "    2. En 'Build and deployment -> Source', elige 'GitHub Actions' (recomendado)"
  echo "       o 'Deploy from a branch' ('main' + '/ (root)')."
  echo "    3. Espera 1-2 minutos y abre tu URL pública para verla y compartirla."
  echo ""

  if [[ "${NON_INTERACTIVE}" != "true" ]]; then
    read -r -p "¿Quieres abrir la configuración de GitHub Pages en tu navegador? (s/N): " OPEN_NAV
    if [[ "${OPEN_NAV}" =~ ^[sSyY]$ ]]; then
      open_in_browser "${settings_pages_url}"
    fi
  fi
}

# ------------------------------------------------------------------------------
# 5. EJECUCIÓN DIRECTA POR FLAG O MENÚ INTERACTIVO
# ------------------------------------------------------------------------------
load_saved_config

if [[ "${ACTION}" == "preview" ]]; then
  run_local_preview
  exit 0
elif [[ "${ACTION}" == "deploy" ]]; then
  run_github_deploy
  exit 0
elif [[ "${ACTION}" == "check" ]]; then
  run_diagnostics
  exit $?
elif [[ "${ACTION}" == "setup" ]]; then
  if [[ -f "${SCRIPT_DIR}/crear-cuenta-github.sh" ]]; then
    chmod +x "${SCRIPT_DIR}/crear-cuenta-github.sh"
    exec "${SCRIPT_DIR}/crear-cuenta-github.sh"
  fi
  echo -e "${C_RED}[ERROR] No se encontró scripts/crear-cuenta-github.sh${C_RESET}"
  exit 1
fi

print_banner "IDEARIO DIGITAL — Asistente de Deploy Linux / macOS (.sh)"
echo "Carpeta del proyecto: ${PROJECT_ROOT}"
echo "Aplicación web:       ./${WEB_DIR}/index.html"
if [[ -n "${CFG_USER}" ]]; then
  echo -e "Configuración activa: ${C_GREEN}${CFG_USER}/${CFG_REPO:-ideario-digital}${C_RESET}"
fi
echo ""
echo "  [1] Vista previa local (probar ./${WEB_DIR} en tu navegador antes de publicar)"
echo "  [2] Publicar GRATIS en GitHub Pages y obtener mi URL pública"
echo "  [3] Verificar proyecto y configuración (diagnóstico)"
echo "  [4] Crear/configurar cuenta de GitHub (asistente paso a paso)"
echo "  [5] Salir"
echo ""
read -r -p "Elige una opción (1, 2, 3, 4 o 5): " OPCION

case "${OPCION}" in
  1)
    run_local_preview
    ;;
  2)
    run_github_deploy
    ;;
  3)
    run_diagnostics
    ;;
  4)
    if [[ -f "${SCRIPT_DIR}/crear-cuenta-github.sh" ]]; then
      chmod +x "${SCRIPT_DIR}/crear-cuenta-github.sh"
      exec "${SCRIPT_DIR}/crear-cuenta-github.sh"
    else
      echo -e "${C_RED}[ERROR] No se encontró scripts/crear-cuenta-github.sh${C_RESET}"
      exit 1
    fi
    ;;
  5)
    echo "¡Hasta pronto! Revisa GUIA-DEPLOY.md si necesitas ayuda."
    exit 0
    ;;
  *)
    echo -e "${C_RED}Opción inválida. Ejecuta ./scripts/deploy.sh y elige una opción del 1 al 5.${C_RESET}"
    exit 1
    ;;
esac
