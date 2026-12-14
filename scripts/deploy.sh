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
# 2. DETECTAR CARPETA RAÍZ Y RUTAS DE CONFIGURACIÓN
# ------------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

CONFIG_FILE="${PROJECT_ROOT}/deploy-config.json"
SOURCE_FILE="${PROJECT_ROOT}/.deploy-source"
WEB_DIR=""
WEB_DIR_ABS=""
STATUS_FILE=""
DISCOVERED_DIRS=()

# ------------------------------------------------------------------------------
# 3. ARGUMENTOS DE LÍNEA DE COMANDOS (generados también por la app web)
# ------------------------------------------------------------------------------
ACTION=""
CLI_DIR=""
CLI_USER=""
CLI_REPO=""
CLI_PORT=""
CLI_MESSAGE=""
NON_INTERACTIVE=false

print_help() {
  cat <<'EOF'
Uso: ./scripts/deploy.sh [opciones]

Asistente integrado para publicar sitios estáticos (HTML + CSS + JS -> GitHub Pages):
  (sin argumentos)       Abre el menú interactivo (permite elegir carpeta web).
  --preview              Inicia la vista previa local de la carpeta web elegida.
  --deploy               Publica en GitHub Pages y guarda la carpeta activa en .deploy-source.
  --check                Verifica archivos web, workflow, Git y autenticación.
  --setup                Abre el asistente crear-cuenta-github.sh.
  --dir, --source <dir>  Carpeta con index.html, styles.css y app.js (ej. codigo, codigo1, .).
  --user <usuario>       Usuario de GitHub (ej. ana-dev).
  --repo <repositorio>   Nombre del repositorio (ej. ideario-digital).
  --port <puerto>        Puerto para vista previa local (por defecto: 8000).
  --message "<texto>"    Mensaje del commit para Git.
  --non-interactive      Usa los parámetros/configuración sin pausas interactivas.
  -h, --help             Muestra esta ayuda.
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
    --dir|--source)
      CLI_DIR="${2:-}"
      shift 2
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

to_lower() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

get_gh_auth_user() {
  command -v gh >/dev/null 2>&1 || return 0
  local user=""
  user="$(gh auth status 2>&1 | sed -nE 's/.*Logged in to [^[:space:]]+[[:space:]]+(account|as)[[:space:]]+([A-Za-z0-9-]+).*/\2/p' | head -n 1 || true)"
  if [[ -z "${user}" ]]; then
    user="$(gh api user --jq .login 2>/dev/null || true)"
  fi
  user="$(printf '%s' "${user}" | tr -d '\r\n ')"
  if [[ -n "${user}" && "${user}" =~ ^[A-Za-z0-9]([A-Za-z0-9-]{0,37}[A-Za-z0-9])?$ ]]; then
    printf '%s' "${user}"
  fi
}

normalize_github_user() {
  local raw="$1"
  raw="${raw#"${raw%%[![:space:]]*}"}"
  raw="${raw%"${raw##*[![:space:]]}"}"

  if [[ "${raw}" =~ ^https?://(www\.)?github\.com/([^/]+) ]]; then
    raw="${BASH_REMATCH[2]}"
  elif [[ "${raw}" =~ ^(www\.)?github\.com/([^/]+) ]]; then
    raw="${BASH_REMATCH[2]}"
  fi

  if [[ "${raw}" == @* && "${raw}" != *@*.* ]]; then
    raw="${raw#@}"
  fi

  printf '%s' "${raw}"
}

is_valid_github_user() {
  local u="$1"
  [[ -n "${u}" ]] || return 1
  [[ "${u}" =~ ^[A-Za-z0-9]([A-Za-z0-9-]{0,37}[A-Za-z0-9])?$ ]] || return 1
  [[ "${u}" != *--* ]] || return 1
  return 0
}

explain_invalid_github_user() {
  local bad_user="$1"
  local detected_user="${2:-}"
  echo ""
  if [[ -z "${bad_user}" ]]; then
    echo -e "${C_RED}[ERROR] El usuario de GitHub no puede estar vacío.${C_RESET}"
  elif [[ "${bad_user}" == *"@"* ]]; then
    echo -e "${C_RED}[ERROR] '${bad_user}' parece un correo electrónico, no un usuario de GitHub.${C_RESET}"
    echo -e "${C_YELLOW}  -> Aquí debes escribir tu nombre de usuario (apodo corto) de GitHub,${C_RESET}"
    echo -e "${C_YELLOW}     el que aparece en tu perfil: https://github.com/tu-usuario${C_RESET}"
    echo -e "${C_YELLOW}     (sin '@', sin puntos y sin dominio de correo como '@gmail.com').${C_RESET}"
  else
    echo -e "${C_RED}[ERROR] '${bad_user}' no es un usuario válido de GitHub.${C_RESET}"
    echo -e "${C_YELLOW}  -> Usa solo letras, números y guiones simples (máx. 39 caracteres,${C_RESET}"
    echo -e "${C_YELLOW}     sin espacios, puntos, '@', ni guiones al inicio o al final).${C_RESET}"
  fi
  if [[ -n "${detected_user}" ]]; then
    echo -e "${C_GREEN}  Sugerencia: tu sesión activa en GitHub CLI (gh) es '${C_BOLD}${detected_user}${C_RESET}${C_GREEN}'.${C_RESET}"
  fi
  echo ""
}

normalize_github_repo() {
  local raw="$1"
  raw="${raw#"${raw%%[![:space:]]*}"}"
  raw="${raw%"${raw##*[![:space:]]}"}"
  if [[ "${raw}" =~ github\.com[:/][^/]+/([^/]+)$ ]]; then
    raw="${BASH_REMATCH[1]}"
  fi
  raw="${raw%.git}"
  raw="${raw%/}"
  printf '%s' "${raw}"
}

is_valid_github_repo() {
  local r="$1"
  [[ -n "${r}" ]] || return 1
  [[ "${r}" != "." && "${r}" != ".." ]] || return 1
  (( ${#r} <= 100 )) || return 1
  [[ "${r}" =~ ^[A-Za-z0-9._-]+$ ]] || return 1
  return 0
}

explain_invalid_github_repo() {
  local bad_repo="$1"
  echo ""
  if [[ -z "${bad_repo}" ]]; then
    echo -e "${C_RED}[ERROR] El nombre del repositorio no puede estar vacío.${C_RESET}"
  else
    echo -e "${C_RED}[ERROR] '${bad_repo}' no es un nombre de repositorio válido en GitHub.${C_RESET}"
    echo -e "${C_YELLOW}  -> Usa solo letras, números, puntos, guiones (-) o guiones bajos (_), sin espacios ni '/'.${C_RESET}"
  fi
  echo ""
}

prompt_github_user_repo() {
  local detected_user="$1"
  local default_user="${GH_USER}"
  local default_repo="${GH_REPO:-ideario-digital}"

  if ! is_valid_github_user "${default_user}"; then
    default_user="${detected_user}"
  fi
  if ! is_valid_github_repo "${default_repo}"; then
    default_repo="ideario-digital"
  fi

  if [[ "${NON_INTERACTIVE}" == "true" ]]; then
    GH_USER="$(normalize_github_user "${GH_USER:-${detected_user}}")"
    GH_REPO="$(normalize_github_repo "${GH_REPO:-ideario-digital}")"
    if ! is_valid_github_user "${GH_USER}"; then
      explain_invalid_github_user "${GH_USER}" "${detected_user}"
      exit 1
    fi
    if ! is_valid_github_repo "${GH_REPO}"; then
      explain_invalid_github_repo "${GH_REPO}"
      exit 1
    fi
    return 0
  fi

  if [[ -n "${detected_user}" ]]; then
    echo -e "${C_GREEN}Usuario detectado automáticamente desde GitHub CLI (gh): ${C_BOLD}${detected_user}${C_RESET}"
  fi

  while true; do
    local input_user=""
    if [[ -n "${default_user}" ]]; then
      read -r -p "Usuario de GitHub (NO tu correo) [${default_user}]: " input_user
      input_user="${input_user:-${default_user}}"
    else
      read -r -p "Escribe tu usuario de GitHub (NO tu correo; ej. ana-dev): " input_user
    fi

    local normalized_user
    normalized_user="$(normalize_github_user "${input_user}")"
    if is_valid_github_user "${normalized_user}"; then
      if [[ "${normalized_user}" != "${input_user}" ]]; then
        echo -e "${C_CYAN}[INFO] Normalizado a usuario de GitHub: '${normalized_user}'${C_RESET}"
      fi
      GH_USER="${normalized_user}"
      break
    fi
    explain_invalid_github_user "${input_user}" "${detected_user}"
  done

  while true; do
    local input_repo=""
    read -r -p "Nombre de tu repositorio [${default_repo}]: " input_repo
    input_repo="${input_repo:-${default_repo}}"

    local normalized_repo
    normalized_repo="$(normalize_github_repo "${input_repo}")"
    if is_valid_github_repo "${normalized_repo}"; then
      if [[ "${normalized_repo}" != "${input_repo}" ]]; then
        echo -e "${C_CYAN}[INFO] Normalizado a nombre de repositorio: '${normalized_repo}'${C_RESET}"
      fi
      GH_REPO="${normalized_repo}"
      break
    fi
    explain_invalid_github_repo "${input_repo}"
  done
}

ensure_gh_repo() {
  local user="$1"
  local repo="$2"
  local auth_user="$3"

  if gh repo view "${user}/${repo}" >/dev/null 2>&1; then
    echo -e "${C_GREEN}El repositorio '${user}/${repo}' ya existe en GitHub. Lo conectaremos directamente.${C_RESET}"
    return 0
  fi

  if [[ -n "${auth_user}" && "$(to_lower "${user}")" != "$(to_lower "${auth_user}")" ]]; then
    echo -e "${C_YELLOW}[AVISO] Estás autenticado en 'gh' como '${auth_user}', pero indicaste '${user}'.${C_RESET}"
    echo -e "${C_YELLOW}        Si '${user}' no es una organización donde tengas permisos, GitHub rechazará la creación.${C_RESET}"
  fi

  local create_gh=""
  read -r -p "Se detectó GitHub CLI (gh) autenticado. ¿Crear el repo público '${user}/${repo}' automáticamente? (S/n): " create_gh
  if [[ -z "${create_gh}" || "${create_gh}" =~ ^[sSyY]$ ]]; then
    local gh_err=""
    if gh_err="$(gh repo create "${user}/${repo}" --public 2>&1)"; then
      echo -e "${C_GREEN}Repositorio '${user}/${repo}' creado correctamente en GitHub.${C_RESET}"
      return 0
    fi

    if [[ "${gh_err}" == *"already exists"* || "${gh_err}" == *"Name already exists"* ]]; then
      echo -e "${C_GREEN}El repositorio '${user}/${repo}' ya existía en GitHub. Continuando...${C_RESET}"
      return 0
    fi

    echo ""
    echo -e "${C_RED}[ERROR] No se pudo crear el repositorio '${user}/${repo}' en GitHub.${C_RESET}"
    echo -e "${C_YELLOW}Detalle de GitHub CLI:${C_RESET} ${gh_err}"
    echo ""
    echo "Cómo solucionarlo:"
    if [[ -n "${auth_user}" && "$(to_lower "${user}")" != "$(to_lower "${auth_user}")" ]]; then
      echo "  1. Tu sesión de 'gh' pertenece al usuario '${auth_user}', no a '${user}'."
      echo "     Vuelve a ejecutar con tu usuario real:"
      echo "       ./scripts/deploy.sh --deploy --user ${auth_user} --repo ${repo}"
    else
      echo "  1. Verifica que '${user}' sea exactamente tu usuario de GitHub (https://github.com/${user})."
    fi
    echo "  2. También puedes crearlo manualmente en https://github.com/new (público y vacío) y volver a ejecutar este script."
    echo "  3. Si tu sesión expiró, reautentícate con: gh auth login"
    return 1
  fi

  return 0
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

  if [[ -n "${CFG_USER}" ]] && ! is_valid_github_user "${CFG_USER}"; then
    CFG_USER=""
  fi
  if [[ -n "${CFG_REPO}" ]] && ! is_valid_github_repo "${CFG_REPO}"; then
    CFG_REPO=""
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

normalize_web_dir() {
  local raw="$1"
  raw="${raw#"${raw%%[![:space:]]*}"}"
  raw="${raw%"${raw##*[![:space:]]}"}"
  raw="${raw//\\//}"
  while [[ "${raw}" == ./* ]]; do
    raw="${raw#./}"
  done
  while [[ "${raw}" == */ && "${raw}" != "/" ]]; do
    raw="${raw%/}"
  done
  if [[ -z "${raw}" || "${raw}" == "." ]]; then
    printf '.'
    return 0
  fi
  printf '%s' "${raw}"
}

is_safe_web_dir() {
  local dir="$1"
  [[ -n "${dir}" ]] || return 1
  [[ "${dir}" != /* && "${dir}" != *".."* ]] || return 1
  local target_abs
  if [[ "${dir}" == "." ]]; then
    target_abs="${PROJECT_ROOT}"
  else
    target_abs="${PROJECT_ROOT}/${dir}"
  fi
  [[ -d "${target_abs}" && -f "${target_abs}/index.html" ]]
}

set_web_dir() {
  local dir
  dir="$(normalize_web_dir "$1")"
  if ! is_safe_web_dir "${dir}"; then
    return 1
  fi
  WEB_DIR="${dir}"
  if [[ "${WEB_DIR}" == "." ]]; then
    WEB_DIR_ABS="${PROJECT_ROOT}"
  else
    WEB_DIR_ABS="${PROJECT_ROOT}/${WEB_DIR}"
  fi
  STATUS_FILE="${WEB_DIR_ABS}/deploy-status.json"
  return 0
}

save_web_dir() {
  printf '%s\n' "${WEB_DIR}" > "${SOURCE_FILE}"
}

discover_web_dirs() {
  DISCOVERED_DIRS=()
  local entry base
  for entry in "${PROJECT_ROOT}"/*; do
    [[ -d "${entry}" ]] || continue
    base="$(basename "${entry}")"
    case "${base}" in
      .*|scripts|documentos|node_modules) continue ;;
    esac
    if [[ -f "${entry}/index.html" ]]; then
      DISCOVERED_DIRS+=("${base}")
    fi
  done
  if [[ -f "${PROJECT_ROOT}/index.html" ]]; then
    DISCOVERED_DIRS+=(".")
  fi
}

describe_web_dir_files() {
  local dir="$1"
  local abs_dir="${PROJECT_ROOT}/${dir}"
  [[ "${dir}" == "." ]] && abs_dir="${PROJECT_ROOT}"
  local tags=()
  [[ -f "${abs_dir}/index.html" ]] && tags+=("index.html")
  [[ -f "${abs_dir}/styles.css" ]] && tags+=("styles.css")
  [[ -f "${abs_dir}/app.js" ]] && tags+=("app.js")
  local IFS=", "
  printf '%s' "${tags[*]}"
}

resolve_initial_web_dir() {
  discover_web_dirs

  if [[ -n "${CLI_DIR}" ]]; then
    if ! set_web_dir "${CLI_DIR}"; then
      echo -e "${C_RED}[ERROR] La carpeta '${CLI_DIR}' no existe o no contiene un archivo 'index.html'.${C_RESET}"
      if [[ ${#DISCOVERED_DIRS[@]} -gt 0 ]]; then
        echo -e "${C_YELLOW}Carpetas válidas detectadas:${C_RESET} ${DISCOVERED_DIRS[*]}"
      fi
      exit 1
    fi
    return 0
  fi

  local saved_dir=""
  if [[ -f "${CONFIG_FILE}" ]]; then
    saved_dir="$(read_json_field "${CONFIG_FILE}" "webDir")"
    if [[ -n "${saved_dir}" ]] && set_web_dir "${saved_dir}"; then
      return 0
    fi
  fi

  if [[ -f "${SOURCE_FILE}" ]]; then
    saved_dir="$(tr -d '\r\n' < "${SOURCE_FILE}" || true)"
    if [[ -n "${saved_dir}" ]] && set_web_dir "${saved_dir}"; then
      return 0
    fi
  fi

  if set_web_dir "codigo"; then
    return 0
  fi

  if [[ ${#DISCOVERED_DIRS[@]} -gt 0 ]]; then
    set_web_dir "${DISCOVERED_DIRS[0]}"
    return 0
  fi

  echo -e "${C_RED}[ERROR] No se encontró ninguna carpeta con 'index.html' en: ${PROJECT_ROOT}${C_RESET}"
  echo "Crea una carpeta (ej. 'codigo' o 'codigo1') con tu archivo index.html y vuelve a intentarlo."
  exit 1
}

select_web_dir_interactive() {
  local prompt_title="${1:-Selecciona la carpeta con tu código HTML, CSS y JS}"
  discover_web_dirs

  echo ""
  echo -e "${C_CYAN}${prompt_title}:${C_RESET}"
  local idx=1
  local d marker files_desc
  for d in "${DISCOVERED_DIRS[@]}"; do
    marker=""
    [[ "${d}" == "${WEB_DIR}" ]] && marker=" ${C_GREEN}(actual)${C_RESET}"
    files_desc="$(describe_web_dir_files "${d}")"
    echo -e "  [${idx}] ${C_BOLD}${d}${C_RESET}  (${files_desc})${marker}"
    idx=$((idx + 1))
  done
  echo "  También puedes escribir el nombre de cualquier subcarpeta (ej. codigo1)."
  echo ""

  while true; do
    local choice=""
    read -r -p "Carpeta a usar [${WEB_DIR}] (número, nombre o Enter para mantener): " choice
    if [[ -z "${choice}" ]]; then
      break
    fi

    local chosen_dir="${choice}"
    if [[ "${choice}" =~ ^[0-9]+$ ]]; then
      local pos=$((choice - 1))
      if (( pos >= 0 && pos < ${#DISCOVERED_DIRS[@]} )); then
        chosen_dir="${DISCOVERED_DIRS[${pos}]}"
      else
        echo -e "${C_RED}[ERROR] Número fuera de rango. Elige entre 1 y ${#DISCOVERED_DIRS[@]}, o escribe el nombre de la carpeta.${C_RESET}"
        continue
      fi
    fi

    if set_web_dir "${chosen_dir}"; then
      save_web_dir
      echo -e "${C_GREEN}Carpeta web activa: ./${WEB_DIR}${C_RESET}"
      break
    else
      echo -e "${C_RED}[ERROR] No se encontró '${chosen_dir}/index.html'. Escribe una carpeta válida.${C_RESET}"
    fi
  done
}

check_web_files() {
  if [[ ! -f "${WEB_DIR_ABS}/index.html" ]]; then
    echo -e "${C_RED}  [FALTA] ${WEB_DIR}/index.html (archivo principal obligatorio)${C_RESET}"
    return 1
  fi
  return 0
}

run_diagnostics() {
  print_banner "DIAGNÓSTICO DE INTEGRACIÓN Y DEPLOY — Ideario Digital"
  echo "  Carpeta raíz:       ${PROJECT_ROOT}"
  echo "  Carpeta web activa: ./${WEB_DIR}/"
  if [[ ${#DISCOVERED_DIRS[@]} -gt 0 ]]; then
    echo "  Carpetas detectadas: ${DISCOVERED_DIRS[*]}"
  fi
  echo ""

  local ok=0
  if [[ -f "${WEB_DIR_ABS}/index.html" ]]; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} ${WEB_DIR}/index.html"
  else
    echo -e "  ${C_RED}[FALTA]${C_RESET} ${WEB_DIR}/index.html"
    ok=1
  fi

  for f in "styles.css" "app.js"; do
    if [[ -f "${WEB_DIR_ABS}/${f}" ]]; then
      echo -e "  ${C_GREEN}[OK]${C_RESET} ${WEB_DIR}/${f}"
    else
      echo -e "  ${C_YELLOW}[INFO]${C_RESET} No se encontró ${WEB_DIR}/${f} (opcional si usas otros nombres o CSS/JS embebido)"
    fi
  done

  if [[ -f "${SOURCE_FILE}" ]]; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} .deploy-source -> $(tr -d '\r\n' < "${SOURCE_FILE}")"
  else
    echo -e "  ${C_YELLOW}[INFO]${C_RESET} .deploy-source se creará automáticamente al seleccionar o publicar"
  fi

  if [[ -f "${PROJECT_ROOT}/.github/workflows/deploy-pages.yml" ]]; then
    echo -e "  ${C_GREEN}[OK]${C_RESET} .github/workflows/deploy-pages.yml (publica ./${WEB_DIR} automáticamente)"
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
      local gh_diag_user
      gh_diag_user="$(get_gh_auth_user)"
      if [[ -n "${gh_diag_user}" ]]; then
        echo -e "  ${C_GREEN}[OK]${C_RESET} GitHub CLI (gh) instalado y autenticado como '${C_BOLD}${gh_diag_user}${C_RESET}'"
      else
        echo -e "  ${C_GREEN}[OK]${C_RESET} GitHub CLI (gh) instalado y autenticado"
      fi
    else
      echo -e "  ${C_YELLOW}[AVISO]${C_RESET} GitHub CLI (gh) instalado pero sin sesión ('gh auth login')"
    fi
  else
    echo -e "  ${C_YELLOW}[INFO]${C_RESET} GitHub CLI (gh) no instalado (opcional; puedes usar Git normal)"
  fi

  local remote_url
  remote_url="$(git remote get-url origin 2>/dev/null || true)"
  if [[ -n "${remote_url}" ]]; then
    local diag_user="" diag_repo=""
    GH_USER=""
    GH_REPO=""
    extract_github_user_repo "${remote_url}"
    diag_user="${GH_USER}"
    diag_repo="${GH_REPO}"
    if [[ -n "${diag_user}" ]] && ! is_valid_github_user "${diag_user}"; then
      echo -e "  ${C_RED}[ERROR]${C_RESET} Remoto Git 'origin' contiene un usuario inválido ('${diag_user}'): ${remote_url}"
      echo -e "          Corrige ejecutando: ./scripts/deploy.sh --deploy --user <tu-usuario> --repo ${diag_repo:-ideario-digital}"
      ok=1
    elif [[ -n "${diag_repo}" ]] && ! is_valid_github_repo "${diag_repo}"; then
      echo -e "  ${C_RED}[ERROR]${C_RESET} Remoto Git 'origin' contiene un repositorio inválido ('${diag_repo}'): ${remote_url}"
      ok=1
    else
      echo -e "  ${C_GREEN}[OK]${C_RESET} Remoto Git 'origin': ${remote_url}"
    fi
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
  if [[ "${NON_INTERACTIVE}" != "true" && -z "${CLI_DIR}" && ${#DISCOVERED_DIRS[@]} -gt 1 ]]; then
    select_web_dir_interactive "Elige qué carpeta de código deseas previsualizar"
  fi

  print_banner "Iniciando vista previa local (./${WEB_DIR})"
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
  if [[ "${NON_INTERACTIVE}" != "true" && -z "${CLI_DIR}" && ${#DISCOVERED_DIRS[@]} -gt 1 ]]; then
    select_web_dir_interactive "Elige qué carpeta de código (HTML + CSS + JS) deseas publicar"
  fi

  print_banner "Publicando ./${WEB_DIR} gratis en GitHub Pages"

  if ! check_web_files; then
    echo -e "${C_RED}[ERROR] Falta 'index.html' en la carpeta seleccionada (./${WEB_DIR}).${C_RESET}"
    exit 1
  fi

  # Validar parámetros --user y --repo antes de tocar Git
  if [[ -n "${CLI_USER}" ]]; then
    local norm_cli_user
    norm_cli_user="$(normalize_github_user "${CLI_USER}")"
    if ! is_valid_github_user "${norm_cli_user}"; then
      explain_invalid_github_user "${CLI_USER}"
      exit 1
    fi
    CLI_USER="${norm_cli_user}"
    CFG_USER="${norm_cli_user}"
  fi
  if [[ -n "${CLI_REPO}" ]]; then
    local norm_cli_repo
    norm_cli_repo="$(normalize_github_repo "${CLI_REPO}")"
    if ! is_valid_github_repo "${norm_cli_repo}"; then
      explain_invalid_github_repo "${CLI_REPO}"
      exit 1
    fi
    CLI_REPO="${norm_cli_repo}"
    CFG_REPO="${norm_cli_repo}"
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
  local gh_auth_user=""
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    gh_ready=true
    gh_auth_user="$(get_gh_auth_user)"
  fi

  if [[ -z "${REMOTE_URL}" ]]; then
    echo ""
    echo -e "${C_CYAN}[2/6] Conectando tu proyecto con GitHub...${C_RESET}"

    if [[ "${NON_INTERACTIVE}" != "true" ]]; then
      if [[ "${gh_ready}" != "true" ]]; then
        echo -e "${C_YELLOW}Antes de continuar, crea un repositorio PÚBLICO y VACÍO en: https://github.com/new${C_RESET}"
        echo "(No marques 'Add a README')."
        echo ""
      fi
    fi

    prompt_github_user_repo "${gh_auth_user}"

    if [[ "${gh_ready}" == "true" && "${NON_INTERACTIVE}" != "true" ]]; then
      if ! ensure_gh_repo "${GH_USER}" "${GH_REPO}" "${gh_auth_user}"; then
        exit 1
      fi
    fi

    REMOTE_URL="https://github.com/${GH_USER}/${GH_REPO}.git"
    git remote add origin "${REMOTE_URL}"
    echo -e "${C_GREEN}Remoto configurado: ${REMOTE_URL}${C_RESET}"
  else
    echo -e "${C_CYAN}[2/6] Remoto ya configurado: ${REMOTE_URL}${C_RESET}"
    local remote_user="" remote_repo=""
    GH_USER=""
    GH_REPO=""
    extract_github_user_repo "${REMOTE_URL}"
    remote_user="${GH_USER}"
    remote_repo="${GH_REPO}"

    if [[ -n "${CLI_USER}" || -n "${CLI_REPO}" ]]; then
      GH_USER="$(normalize_github_user "${CLI_USER:-${remote_user}}")"
      GH_REPO="$(normalize_github_repo "${CLI_REPO:-${remote_repo:-ideario-digital}}")"
      if ! is_valid_github_user "${GH_USER}"; then
        explain_invalid_github_user "${GH_USER}" "${gh_auth_user}"
        exit 1
      fi
      if ! is_valid_github_repo "${GH_REPO}"; then
        explain_invalid_github_repo "${GH_REPO}"
        exit 1
      fi
      if [[ "${GH_USER}" != "${remote_user}" || "${GH_REPO}" != "${remote_repo}" ]]; then
        if [[ "${gh_ready}" == "true" && "${NON_INTERACTIVE}" != "true" ]]; then
          if ! ensure_gh_repo "${GH_USER}" "${GH_REPO}" "${gh_auth_user}"; then
            exit 1
          fi
        fi
        REMOTE_URL="https://github.com/${GH_USER}/${GH_REPO}.git"
        git remote set-url origin "${REMOTE_URL}"
        echo -e "${C_GREEN}Remoto actualizado con tus parámetros: ${REMOTE_URL}${C_RESET}"
      fi
    elif ! is_valid_github_user "${remote_user}" || ! is_valid_github_repo "${remote_repo}"; then
      echo -e "${C_YELLOW}[AVISO] El remoto actual 'origin' contiene datos inválidos (${REMOTE_URL}).${C_RESET}"
      if ! is_valid_github_user "${remote_user}"; then
        explain_invalid_github_user "${remote_user}" "${gh_auth_user}"
      else
        explain_invalid_github_repo "${remote_repo}"
      fi
      if [[ "${NON_INTERACTIVE}" == "true" ]]; then
        echo "Corrige el remoto ejecutando: ./scripts/deploy.sh --deploy --user <tu-usuario> --repo ${remote_repo:-ideario-digital}"
        exit 1
      fi
      echo -e "${C_CYAN}Corrijamos la configuración del repositorio remoto:${C_RESET}"
      GH_USER="${gh_auth_user}"
      GH_REPO="${remote_repo:-ideario-digital}"
      prompt_github_user_repo "${gh_auth_user}"
      if [[ "${gh_ready}" == "true" ]]; then
        if ! ensure_gh_repo "${GH_USER}" "${GH_REPO}" "${gh_auth_user}"; then
          exit 1
        fi
      fi
      REMOTE_URL="https://github.com/${GH_USER}/${GH_REPO}.git"
      git remote set-url origin "${REMOTE_URL}"
      echo -e "${C_GREEN}Remoto corregido: ${REMOTE_URL}${C_RESET}"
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

  # Paso 5: Guardar carpeta seleccionada (.deploy-source) y sincronizar deploy-status.json si aplica
  echo ""
  echo -e "${C_CYAN}[3/6] Guardando carpeta web activa ('${WEB_DIR}') en .deploy-source...${C_RESET}"
  save_web_dir
  if [[ -f "${STATUS_FILE}" || "${WEB_DIR}" == "codigo" ]]; then
    echo -e "${C_CYAN}      Sincronizando metadatos de publicación en ${WEB_DIR}/deploy-status.json...${C_RESET}"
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
  fi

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
    echo -e "${C_RED}[ERROR] No se pudo subir el proyecto a GitHub (${REMOTE_URL}).${C_RESET}"
    if [[ "${gh_ready}" == "true" ]]; then
      if [[ -n "${gh_auth_user}" && "$(to_lower "${GH_USER}")" != "$(to_lower "${gh_auth_user}")" ]]; then
        echo -e "${C_YELLOW}Causa probable:${C_RESET} tu sesión de GitHub CLI pertenece a '${gh_auth_user}', pero el remoto apunta a '${GH_USER}'."
        echo "  Corrige el remoto ejecutando:"
        echo "    ./scripts/deploy.sh --deploy --user ${gh_auth_user} --repo ${GH_REPO}"
      elif ! gh repo view "${GH_USER}/${GH_REPO}" >/dev/null 2>&1; then
        echo -e "${C_YELLOW}Causa probable:${C_RESET} el repositorio '${GH_USER}/${GH_REPO}' aún no existe en GitHub."
        echo "  Créalo ahora con:"
        echo "    gh repo create ${GH_USER}/${GH_REPO} --public"
        echo "  y vuelve a ejecutar ./scripts/deploy.sh"
      fi
    fi
    echo ""
    echo "Revisa también que:"
    echo "  1. El repositorio '${GH_REPO}' exista en https://github.com/${GH_USER}/${GH_REPO} (público y vacío)."
    echo "  2. El usuario '${GH_USER}' sea tu apodo de GitHub (NO tu correo electrónico)."
    echo "  3. Tengas tus credenciales configuradas ('gh auth login', Token HTTPS o llave SSH)."
    echo "  4. Si necesitas cambiar de usuario o repositorio, ejecuta:"
    echo "       ./scripts/deploy.sh --deploy --user <tu-usuario> --repo <tu-repo>"
    echo "  5. Si el repo ya tenía archivos (ej. un README), sincroniza antes con:"
    echo "       git pull --rebase origin main"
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
  echo "  - Carpeta web publicada:   ./${WEB_DIR} (guardada en .deploy-source)"
  echo "  - Estado GitHub Pages:     ${pages_auto_note}"
  echo "  - Copiada al portapapeles: ${clip_msg}"
  echo "  - Guardada también en:     MI-URL-PUBLICA.txt"
  if [[ -f "${STATUS_FILE}" ]]; then
    echo "  - Web sincronizada en:     ${WEB_DIR}/deploy-status.json"
  fi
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
resolve_initial_web_dir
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

while true; do
  print_banner "ASISTENTE DE DEPLOY — Linux / macOS (.sh)"
  echo "Carpeta del proyecto: ${PROJECT_ROOT}"
  echo -e "Carpeta web activa:   ${C_GREEN}./${WEB_DIR}/${C_RESET} (index.html)"
  if [[ ${#DISCOVERED_DIRS[@]} -gt 1 ]]; then
    echo "Carpetas disponibles: ${DISCOVERED_DIRS[*]}"
  fi
  if [[ -n "${CFG_USER}" ]]; then
    echo -e "Configuración activa: ${C_GREEN}${CFG_USER}/${CFG_REPO:-ideario-digital}${C_RESET}"
  fi
  echo ""
  echo "  [1] Vista previa local (probar ./${WEB_DIR} en tu navegador antes de publicar)"
  echo "  [2] Publicar GRATIS en GitHub Pages y obtener mi URL pública"
  echo "  [3] Cambiar carpeta de código web (actual: ./${WEB_DIR})"
  echo "  [4] Verificar proyecto y configuración (diagnóstico)"
  echo "  [5] Crear/configurar cuenta de GitHub (asistente paso a paso)"
  echo "  [6] Salir"
  echo ""
  read -r -p "Elige una opción (1-6): " OPCION

  case "${OPCION}" in
    1)
      run_local_preview
      break
      ;;
    2)
      run_github_deploy
      break
      ;;
    3)
      select_web_dir_interactive "Cambiar carpeta activa de código HTML, CSS y JS"
      load_saved_config
      ;;
    4)
      run_diagnostics
      break
      ;;
    5)
      if [[ -f "${SCRIPT_DIR}/crear-cuenta-github.sh" ]]; then
        chmod +x "${SCRIPT_DIR}/crear-cuenta-github.sh"
        exec "${SCRIPT_DIR}/crear-cuenta-github.sh"
      else
        echo -e "${C_RED}[ERROR] No se encontró scripts/crear-cuenta-github.sh${C_RESET}"
        exit 1
      fi
      ;;
    6)
      echo "¡Hasta pronto! Revisa documentos/GUIA-DEPLOY.md si necesitas ayuda."
      exit 0
      ;;
    *)
      echo -e "${C_RED}Opción inválida. Elige un número del 1 al 6.${C_RESET}"
      ;;
  esac
done
