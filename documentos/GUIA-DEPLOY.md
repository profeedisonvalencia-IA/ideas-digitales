# 🚀 Guía para Novatos: Cómo hacer Deploy Gratis y Obtener tu URL Pública

Esta guía está pensada para personas que **publican su primera página web**. Te explicaremos con lenguaje sencillo cómo pasar tus archivos (`index.html`, `styles.css`, `app.js`) desde tu computadora hasta internet **sin pagar nada** y obtener una dirección URL pública (con candado `HTTPS`) para ver y compartir tu proyecto con cualquier persona.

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
   - [Activar GitHub Pages y obtener tu URL](#activar-github-pages-y-obtener-tu-url-pública)
5. [¿Cómo actualizar mi página cuando hago cambios?](#5-cómo-actualizar-mi-página-cuando-hago-cambios)
6. [Solución de problemas comunes para novatos](#6-solución-de-problemas-comunes-para-novatos)
7. [Otras alternativas gratuitas](#7-otras-alternativas-gratuitas)

---

## 1. ¿Qué es hacer "Deploy"?

Cuando abres `index.html` desde tu computadora, en la barra del navegador aparece algo como:
```text
file:///C:/Users/TuNombre/proyecto/index.html
```
Esa dirección **solo funciona en tu PC**. Si le envías ese texto a un amigo, le dará error porque ese archivo no existe en su computadora.

**Hacer Deploy (despliegue)** significa copiar tus archivos a un **servidor en internet** que está encendido las 24 horas. A cambio, el servidor te entrega una **URL pública**, por ejemplo:
```text
https://tu-usuario.github.io/mi-guia-deploy/
```
¡Cualquier persona en el mundo podrá abrir ese enlace desde su celular o computadora!

---

## 2. Estructura de este proyecto

```text
.
├── index.html          # Página web pedagógica principal (OBLIGATORIO llamarla así)
├── styles.css          # Estilos visuales, modo claro/oscuro y diseño responsive
├── app.js              # Simulador de deploy, generador de URL, checklist y quiz
├── GUIA-DEPLOY.md      # Esta guía paso a paso
├── README.md           # Portada del repositorio para GitHub
├── .gitignore          # Lista de archivos temporales que Git debe ignorar
└── scripts/
    ├── deploy.bat      # Script comentado para Windows (CMD / doble clic)
    ├── deploy.ps1      # Script comentado para Windows (PowerShell)
    └── deploy.sh       # Script comentado para Linux y macOS (Bash)
```

> **Regla de oro para novatos:** El archivo principal **siempre** debe llamarse `index.html` (todo en minúsculas) y estar en la carpeta raíz.

---

## 3. Opción A (La más rápida, sin instalar nada): Netlify Drop

Si quieres obtener una URL pública en **menos de 1 minuto** sin usar la terminal ni instalar Git:

1. Entra a [https://app.netlify.com/drop](https://app.netlify.com/drop) y crea una cuenta gratuita (no pide tarjeta de crédito).
2. Abre la carpeta de este proyecto en tu computadora.
3. **Arrastra y suelta** la carpeta completa dentro del recuadro punteado en la página de Netlify.
4. Espera ~15 segundos.
5. ¡Listo! Netlify te mostrará un enlace como `https://nombre-aleatorio.netlify.app`.
   - Puedes personalizar ese nombre en **Site configuration → Change site name** (por ejemplo: `https://deploy-de-ana.netlify.app`).
   - Copia esa URL y compártela por WhatsApp, correo o LinkedIn.

---

## 4. Opción B (Recomendada para aprender): GitHub Pages + Nuestros Scripts

GitHub Pages es la forma estándar que usan desarrolladores y estudiantes de todo el mundo. Además, cada vez que quieras cambiar algo, solo vuelves a correr el script y tu sitio se actualiza solo.

### Paso 0: Requisitos previos (solo se hace una vez)

1. **Crea una cuenta gratis en GitHub:** Ve a [https://github.com](https://github.com) y regístrate. Recuerda tu **nombre de usuario** (ej. `ana-dev`).
2. **Instala Git:**
   - **Windows:** Descárgalo desde [https://git-scm.com/downloads](https://git-scm.com/downloads) (instala dejando todo en *Siguiente*).
   - **Linux (Ubuntu/Debian):** `sudo apt update && sudo apt install git`
   - **macOS:** `xcode-select --install` o `brew install git`
3. **Configura tu nombre y correo en Git** (una sola vez en tu terminal):
   ```bash
   git config --global user.name "Tu Nombre"
   git config --global user.email "tu-correo@ejemplo.com"
   ```
4. **Crea un repositorio vacío en GitHub:**
   - En GitHub, haz clic en el botón **`+`** (arriba a la derecha) → **New repository**.
   - Ponle un nombre corto sin espacios, por ejemplo: `mi-guia-deploy`.
   - Déjalo en **Public** (en cuentas gratuitas, GitHub Pages requiere repositorio público).
   - **NO** marques "Add a README" (porque ya tenemos los archivos aquí).
   - Haz clic en **Create repository**.

---

### En Windows (Símbolo del Sistema) — `deploy.bat`

1. Puedes hacer **doble clic** directamente sobre `scripts\deploy.bat`, **o** abrir el Símbolo del Sistema (`cmd`) en la carpeta del proyecto y escribir:
   ```bat
   scripts\deploy.bat
   ```
2. Elige la opción **`2`** (*Publicar gratis en GitHub Pages*).
3. Escribe tu **usuario de GitHub** y el **nombre del repositorio** que creaste.
4. El script subirá tus archivos, guardará tu enlace en `MI-URL-PUBLICA.txt` y lo copiará automáticamente a tu portapapeles.

---

### En Windows PowerShell — `deploy.ps1`

1. Haz clic derecho dentro de la carpeta del proyecto → **Abrir en Terminal** (o abre PowerShell y navega con `cd`).
2. Ejecuta:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1
   ```
   *(El parámetro `-ExecutionPolicy Bypass` solo aplica a esta ejecución para que Windows no bloquee tu propio script local).*
3. Sigue las instrucciones en pantalla. Al terminar, verás tu URL resaltada en verde y ya copiada al portapapeles.

---

### En Linux o macOS — `deploy.sh`

1. Abre una terminal en la carpeta raíz del proyecto.
2. Da permiso de ejecución al script (solo es necesario la primera vez) y ejecútalo:
   ```bash
   chmod +x scripts/deploy.sh
   ./scripts/deploy.sh
   ```
3. Elige **`2`** para publicar en GitHub Pages (o **`1`** si primero quieres ver la página localmente en tu navegador).
4. Al finalizar, el script imprimirá tu URL pública y la guardará en `MI-URL-PUBLICA.txt`.

> 💡 **Extra automático:** Si tienes instalada la herramienta oficial de GitHub (`gh` CLI) con sesión iniciada, nuestros scripts pueden incluso **crear el repositorio y activar GitHub Pages automáticamente** sin que tengas que abrir la web de GitHub.

---

### Activar GitHub Pages y obtener tu URL pública

Si es la **primera vez** que subes este repositorio (y no usaste `gh` CLI):

1. Abre tu repositorio en GitHub: `https://github.com/TU-USUARIO/TU-REPO`
2. Haz clic en la pestaña **Settings** (Configuración) en la parte superior.
3. En el menú izquierdo, haz clic en **Pages**.
4. En **Build and deployment → Source**, deja seleccionado **Deploy from a branch**.
5. En **Branch**, selecciona **`main`** y la carpeta **`/ (root)`**, luego pulsa **Save**.
6. Espera entre **1 y 2 minutos** y recarga esa misma página.
7. Verás un recuadro arriba que dice:
   > **Your site is live at `https://TU-USUARIO.github.io/TU-REPO/`**

¡Copia esa dirección URL! Cuando la abras, nuestra propia página detectará que ya está en internet y mostrará un **banner verde arriba con tu URL real lista para copiar y compartir**.

---

## 5. ¿Cómo actualizar mi página cuando hago cambios?

1. Edita cualquier archivo (por ejemplo, cambia un texto en `index.html` o un color en `styles.css`) y guárdalo.
2. Vuelve a ejecutar tu script (`deploy.bat`, `deploy.ps1` o `deploy.sh`) y elige la opción **`2`**.
3. El script recordará tu repositorio automáticamente, creará un nuevo commit y lo subirá a GitHub.
4. En ~1 minuto tu URL pública mostrará los cambios nuevos.

---

## 6. Solución de problemas comunes para novatos

| Problema | Causa probable | Solución |
| :--- | :--- | :--- |
| **Error 404** en GitHub Pages | Todavía está compilando, el repo es privado o falta `index.html`. | Espera 2 minutos, verifica que el repo sea **Public** y que `index.html` esté en la raíz en minúsculas. |
| **No veo mis cambios nuevos** | Caché del navegador (guarda la versión anterior). | Presiona `Ctrl + Shift + R` (Windows/Linux) o `Cmd + Shift + R` (Mac), o abre en modo incógnito. |
| **`git` no se reconoce como comando** | Git no está instalado o no se reinició la terminal tras instalarlo. | Instala Git desde [git-scm.com](https://git-scm.com/downloads) y vuelve a abrir tu terminal. |
| **PowerShell bloquea `deploy.ps1`** | Política de ejecución por defecto de Windows. | Ejecuta: `powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1`. |
| **Permission denied en `deploy.sh`** | El archivo no tiene permiso de ejecución en Linux/macOS. | Ejecuta `chmod +x scripts/deploy.sh` y luego `./scripts/deploy.sh`. |
| **Git pide contraseña y no acepta mi clave de GitHub** | GitHub ya no usa contraseñas tradicionales en terminal. | Usa el inicio de sesión del navegador (Git Credential Manager en Windows) o un **Personal Access Token** / **GitHub CLI (`gh auth login`)**. |

---

## 7. Otras alternativas gratuitas

Cuando ya tengas tu proyecto en GitHub, también puedes conectarlo con 2 clics a:
- **Cloudflare Pages** ([pages.cloudflare.com](https://pages.cloudflare.com)): ancho de banda ilimitado gratis.
- **Vercel** ([vercel.com](https://vercel.com)): URL `*.vercel.app` y despliegues automáticos muy rápidos.
- **Netlify** ([netlify.com](https://netlify.com)): permite tanto arrastrar carpeta como conectar tu repositorio de GitHub.
