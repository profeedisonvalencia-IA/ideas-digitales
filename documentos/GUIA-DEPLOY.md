# 🚀 Guía para Novatos: Cómo hacer Deploy Gratis y Obtener tu URL Pública

Esta guía está pensada para personas que **publican su primera página web**. Te explicaremos con lenguaje sencillo cómo pasar los archivos de **Ideario Digital** (`codigo/index.html`, `codigo/styles.css`, `codigo/app.js`) desde tu computadora hasta internet **sin pagar nada** y obtener una dirección URL pública (con candado `HTTPS`) para ver y compartir tu proyecto con cualquier persona.

---

## 📚 Tabla de contenidos

1. [¿Qué es hacer "Deploy"?](#1-qué-es-hacer-deploy)
2. [Estructura de este proyecto](#2-estructura-de-este-proyecto)
3. [Opción A (La más rápida, sin instalar nada): Netlify Drop](#3-opción-a-la-más-rápida-sin-instalar-nada-netlify-drop)
4. [Opción B (Recomendada para aprender): GitHub Pages + Nuestros Scripts](#4-opción-b-recomendada-para-aprender-github-pages--nuestros-scripts)
   - [Paso 0: Requisitos previos](#paso-0-requisitos-previos-solo-se-hace-una-vez)
   - [Ejecutar el script en Windows (.bat)](#en-windows-símbolo-del-sistema--deploybat)
   - [Ejecutar el script en Windows PowerShell (.ps1)](#en-windows-powershell--deployps1)
   - [Ejecutar el script en Linux o macOS (.sh)](#en-linux-o-macos--deploysh)
   - [Comandos directos y diagnóstico (`--check`)](#comandos-directos-y-diagnóstico---check)
   - [Activar GitHub Pages y obtener tu URL](#activar-github-pages-y-obtener-tu-url-pública)
5. [¿Cómo actualizar mi página cuando hago cambios?](#5-cómo-actualizar-mi-página-cuando-hago-cambios)
6. [Solución de problemas comunes para novatos](#6-solución-de-problemas-comunes-para-novatos)
7. [Otras alternativas gratuitas](#7-otras-alternativas-gratuitas)

---

## 1. ¿Qué es hacer "Deploy"?

Cuando abres `codigo/index.html` desde tu computadora, en la barra del navegador aparece algo como:
```text
file:///C:/Users/TuNombre/proyecto/codigo/index.html
```
Esa dirección **solo funciona en tu PC**. Si le envías ese texto a un amigo, le dará error porque ese archivo no existe en su computadora.

**Hacer Deploy (despliegue)** significa copiar tus archivos a un **servidor en internet** que está encendido las 24 horas. A cambio, el servidor te entrega una **URL pública**, por ejemplo:
```text
https://tu-usuario.github.io/ideario-digital/
```
¡Cualquier persona en el mundo podrá abrir ese enlace desde su celular o computadora!

---

## 2. Estructura de este proyecto

```text
.
├── .deploy-source              # Guarda la carpeta web seleccionada (ej. codigo o codigoA)
├── .github/workflows/
│   └── deploy-pages.yml        # Workflow oficial que publica la carpeta de .deploy-source
├── .gitignore                  # Lista de archivos temporales que Git debe ignorar
├── .nojekyll                   # Evita conflictos con Jekyll en GitHub Pages
├── codigo/                     # Carpeta de código web (index.html, styles.css, app.js)
├── codigoA/                    # Otra carpeta de código web opcional (puedes tener varias)
├── documentos/
│   ├── GUIA-DEPLOY.md          # Esta guía paso a paso
│   └── paso_a_paso.md          # Tutorial desde cero absoluto (incluye crear cuenta en GitHub)
└── scripts/
    ├── crear-cuenta-github.bat # Asistente de cuenta GitHub para Windows (CMD)
    ├── crear-cuenta-github.ps1 # Asistente de cuenta GitHub para Windows (PowerShell)
    ├── crear-cuenta-github.sh  # Asistente de cuenta GitHub para Linux / macOS
    ├── deploy.bat              # Script de vista previa, selector de carpeta y deploy (CMD)
    ├── deploy.ps1              # Script de vista previa, selector de carpeta y deploy (PowerShell)
    └── deploy.sh               # Script de vista previa, selector de carpeta y deploy (Linux / macOS)
```

> **Regla de oro para novatos:** El archivo principal de tu carpeta web **siempre** debe llamarse `index.html` (todo en minúsculas). Puedes tener varias carpetas con proyectos HTML + CSS + JS (por ejemplo `codigo/`, `codigoA/`, `mi-web/`) y elegir cuál previsualizar o publicar desde el asistente. El archivo `.deploy-source` le indica automáticamente a `.github/workflows/deploy-pages.yml` qué carpeta publicar en GitHub Pages.

---

## 3. Opción A (La más rápida, sin instalar nada): Netlify Drop

Si quieres obtener una URL pública en **menos de 1 minuto** sin usar la terminal ni instalar Git:

1. Entra a [https://app.netlify.com/drop](https://app.netlify.com/drop) y crea una cuenta gratuita (no pide tarjeta de crédito).
2. Abre la carpeta de este proyecto en tu computadora y localiza la subcarpeta **`codigo`** (la que contiene `index.html`, `styles.css` y `app.js`).
3. **Arrastra y suelta la carpeta `codigo`** dentro del recuadro punteado en la página de Netlify.
4. Espera ~15 segundos.
5. ¡Listo! Netlify te mostrará un enlace como `https://nombre-aleatorio.netlify.app`.
   - Puedes personalizar ese nombre en **Site configuration → Change site name** (por ejemplo: `https://ideario-de-ana.netlify.app`).
   - Copia esa URL y compártela por WhatsApp, correo o LinkedIn.

---

## 4. Opción B (Recomendada para aprender): GitHub Pages + Nuestros Scripts

GitHub Pages es la forma estándar que usan desarrolladores y estudiantes de todo el mundo. Además, cada vez que quieras cambiar algo, solo vuelves a correr el script y tu sitio se actualiza solo mediante GitHub Actions.

### Paso 0: Requisitos previos (solo se hace una vez)

1. **Crea una cuenta gratis en GitHub:** Ve a [https://github.com/signup](https://github.com/signup) y regístrate.
   - **Recuerda tu nombre de usuario (apodo)**, el que aparece en `https://github.com/tu-usuario` (ej. `ana-dev`).
   - ⚠️ **No lo confundas con tu correo electrónico** (por ejemplo, `ana@gmail.com` **no** es tu usuario de GitHub).
2. **Instala Git:**
   - **Windows:** Descárgalo desde [https://git-scm.com/downloads](https://git-scm.com/downloads) (instala dejando todo en *Siguiente*).
   - **Linux (Ubuntu/Debian):** `sudo apt update && sudo apt install git`
   - **Linux (Fedora):** `sudo dnf install git`
   - **macOS:** `xcode-select --install` o `brew install git`
3. **Configura tu nombre y correo en Git** (una sola vez en tu terminal):
   ```bash
   git config --global user.name "Tu Nombre"
   git config --global user.email "tu-correo@ejemplo.com"
   ```
4. **Crea un repositorio vacío en GitHub** *(opcional si usas GitHub CLI `gh`, ya que el script puede crearlo por ti)*:
   - En GitHub, entra a [https://github.com/new](https://github.com/new) (o botón **`+`** → **New repository**).
   - Ponle un nombre corto sin espacios, por ejemplo: `ideario-digital`.
   - Déjalo en **Public** (en cuentas gratuitas, GitHub Pages requiere repositorio público).
   - **NO** marques "Add a README" (porque ya tenemos los archivos aquí).
   - Haz clic en **Create repository**.

---

### En Windows (Símbolo del Sistema) — `deploy.bat`

1. Puedes hacer **doble clic** directamente sobre `scripts\deploy.bat`, **o** abrir el Símbolo del Sistema (`cmd`) en la carpeta raíz del proyecto y escribir:
   ```bat
   scripts\deploy.bat
   ```
2. Elige la opción **`2`** (*Publicar GRATIS en GitHub Pages y obtener mi URL pública*).
3. Escribe tu **usuario de GitHub** (NO tu correo; si `gh` está autenticado, se detectará automáticamente) y el **nombre del repositorio** (por defecto `ideario-digital`).
4. El script validará tus datos, sincronizará `codigo\deploy-status.json`, subirá tus archivos, guardará tu enlace en `MI-URL-PUBLICA.txt` y lo copiará automáticamente a tu portapapeles.

---

### En Windows PowerShell — `deploy.ps1`

1. Haz clic derecho dentro de la carpeta raíz del proyecto → **Abrir en Terminal** (o abre PowerShell y navega con `cd`).
2. Ejecuta:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1
   ```
   *(El parámetro `-ExecutionPolicy Bypass` solo aplica a esta ejecución para que Windows no bloquee tu propio script local).*
3. Sigue las instrucciones en pantalla (opción **`2`** para publicar). Al terminar, verás tu URL resaltada en verde y ya copiada al portapapeles.

---

### En Linux o macOS — `deploy.sh`

1. Abre una terminal en la carpeta raíz del proyecto.
2. Da permiso de ejecución al script (solo es necesario la primera vez) y ejecútalo:
   ```bash
   chmod +x scripts/deploy.sh
   ./scripts/deploy.sh
   ```
3. Elige **`2`** para publicar en GitHub Pages (o **`1`** si primero quieres ver la página localmente en `http://localhost:8000`).
4. Al finalizar, el script imprimirá tu URL pública y la guardará en `MI-URL-PUBLICA.txt`.

> 💡 **Extras automáticos de los scripts:**
> - **Selector de carpeta web (`codigo`, `codigoA`, etc.):** Los scripts detectan automáticamente todas las carpetas que contienen `index.html`. Cuando hay más de una, te dejan elegir cuál previsualizar o publicar (o cambiarla desde la opción `[3]` del menú) y guardan tu elección en `.deploy-source` para que GitHub Actions publique exactamente esa carpeta.
> - **Autodetección con GitHub CLI (`gh`):** Si tienes instalada la herramienta oficial `gh` con sesión iniciada (`gh auth login`), los scripts detectan automáticamente tu **usuario real de GitHub**, verifican si el repositorio existe, ofrecen **crearlo en público** y **activan GitHub Pages con GitHub Actions** automáticamente.
> - **Validación y protección contra errores:** Los scripts validan el usuario y el nombre del repositorio antes de tocar Git o `deploy-status.json` (por ejemplo, si escribes por error un correo con `@`, te avisan claramente y te dejan corregirlo). Si ya habías guardado un remoto `origin` inválido en un intento previo, también lo detectan y te ayudan a repararlo.

---

### Comandos directos y diagnóstico (`--check`)

Además del menú interactivo (opciones `[1]` Vista previa, `[2]` Publicar, `[3]` Cambiar carpeta de código web, `[4]` Diagnóstico, `[5]` Configurar cuenta, `[6]` Salir), puedes ejecutar acciones directas desde la terminal indicando la carpeta con `--dir` / `-Dir`:

- **Verificar estado del proyecto, carpetas detectadas, Git, `gh` y remoto `origin`:**
  - Linux / macOS: `./scripts/deploy.sh --check --dir codigo`
  - PowerShell: `powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action check -Dir codigo`
  - Windows CMD: `scripts\deploy.bat --check --dir codigo`
- **Publicar una carpeta específica (o corregir usuario/repositorio):**
  - Linux / macOS: `./scripts/deploy.sh --deploy --dir codigoA --user tu-usuario --repo ideario-digital`
  - PowerShell: `powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action deploy -Dir codigoA -User tu-usuario -Repo ideario-digital`
  - Windows CMD: `scripts\deploy.bat --deploy --dir codigoA --user tu-usuario --repo ideario-digital`
- **Vista previa local rápida de la carpeta elegida:**
  - Linux / macOS: `./scripts/deploy.sh --preview --dir codigo --port 8000`
  - PowerShell: `powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Action preview -Dir codigo -Port 8000`
  - Windows CMD: `scripts\deploy.bat --preview --dir codigo --port 8000`

---

### Activar GitHub Pages y obtener tu URL pública

Si es la **primera vez** que subes este repositorio (y no se activó automáticamente con `gh` CLI):

1. Abre tu repositorio en GitHub: `https://github.com/TU-USUARIO/TU-REPO`
2. Haz clic en la pestaña **Settings** (Configuración) en la parte superior.
3. En el menú izquierdo, haz clic en **Pages**.
4. En **Build and deployment → Source**, selecciona **GitHub Actions** *(recomendado, porque `.github/workflows/deploy-pages.yml` publica automáticamente la carpeta `./codigo`)*.
5. Espera entre **1 y 2 minutos** (puedes ver el progreso en la pestaña **Actions** hasta que aparezca un check verde ✔️) y recarga **Settings → Pages**.
6. Verás un recuadro arriba que dice:
   > **Your site is live at `https://TU-USUARIO.github.io/TU-REPO/`**

¡Copia esa dirección URL! Cuando la abras, nuestra propia página detectará que ya está en internet y mostrará un **banner verde arriba con tu URL real lista para copiar y compartir**.

---

## 5. ¿Cómo actualizar mi página cuando hago cambios?

1. Edita cualquier archivo dentro de `codigo/` (por ejemplo, `codigo/index.html`, `codigo/styles.css` o `codigo/app.js`) y guárdalo.
2. Vuelve a ejecutar tu script (`deploy.bat`, `deploy.ps1` o `deploy.sh`) y elige la opción **`2`**.
3. El script recordará tu repositorio automáticamente, actualizará `codigo/deploy-status.json`, creará un nuevo commit y lo subirá a GitHub.
4. En ~1 minuto GitHub Actions terminará de publicar y tu URL pública mostrará los cambios nuevos.

---

## 6. Solución de problemas comunes para novatos

| Problema | Causa probable | Solución |
| :--- | :--- | :--- |
| **`HTTP 404: Not Found` o `Repository not found` al crear/subir** | Se escribió un **correo electrónico** (con `@`) en vez del usuario de GitHub, el usuario no coincide con tu cuenta de `gh`, o el repositorio aún no existe. | Usa tu **apodo de GitHub** (el de `github.com/tu-usuario`, sin `@`). Si un intento anterior dejó el remoto `origin` mal configurado, ejecuta `./scripts/deploy.sh --check` o vuelve a correr el script (`--deploy --user TU-USUARIO --repo TU-REPO`) para corregirlo automáticamente. |
| **Error 404** en GitHub Pages | Todavía está compilando, el repo es privado o Pages no está configurado en **GitHub Actions**. | Espera 2 minutos, verifica que el repo sea **Public**, que **Settings → Pages → Source** esté en **GitHub Actions** y revisa la pestaña **Actions**. |
| **No veo mis cambios nuevos** | Caché del navegador (guarda la versión anterior). | Presiona `Ctrl + Shift + R` (Windows/Linux) o `Cmd + Shift + R` (Mac), o abre en modo incógnito. |
| **`rejected` / `fetch first` al hacer `git push`** | El repositorio en GitHub ya tenía archivos iniciales (por ejemplo, un `README`). | Sincroniza primero con `git pull --rebase origin main` y vuelve a ejecutar el script de deploy. |
| **`git` no se reconoce como comando** | Git no está instalado o no se reinició la terminal tras instalarlo. | Instala Git desde [git-scm.com](https://git-scm.com/downloads) y vuelve a abrir tu terminal. |
| **PowerShell bloquea `deploy.ps1`** | Política de ejecución por defecto de Windows. | Ejecuta: `powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1`. |
| **Permission denied en `deploy.sh`** | El archivo no tiene permiso de ejecución en Linux/macOS. | Ejecuta `chmod +x scripts/deploy.sh` y luego `./scripts/deploy.sh`. |
| **Git pide contraseña y no acepta mi clave de GitHub** | GitHub ya no usa contraseñas tradicionales en terminal. | Usa el inicio de sesión del navegador (Git Credential Manager en Windows) o un **Personal Access Token** / **GitHub CLI (`gh auth login`)**. |

---

## 7. Otras alternativas gratuitas

Cuando ya tengas tu proyecto en GitHub, también puedes conectarlo con 2 clics a:
- **Cloudflare Pages** ([pages.cloudflare.com](https://pages.cloudflare.com)): ancho de banda ilimitado gratis (indica `codigo` como directorio de salida).
- **Vercel** ([vercel.com](https://vercel.com)): URL `*.vercel.app` y despliegues automáticos muy rápidos (indica `codigo` como Root Directory / Output Directory).
- **Netlify** ([netlify.com](https://netlify.com)): permite arrastrar la carpeta `codigo` o conectar tu repositorio de GitHub indicando `codigo` como *Publish directory*.
