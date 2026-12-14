# 🧭 Paso a paso: Crear tu cuenta en GitHub, publicar GRATIS en GitHub Pages y obtener tu URL pública

Esta guía te lleva **desde cero absoluto** (sin cuenta previa ni experiencia) hasta tener **Ideario Digital** (`./codigo`) publicado en internet **100 % gratis**, con candado `HTTPS` y una **URL pública** lista para abrir desde cualquier celular o computadora.

> 💡 **Costo total:** `$0` (no necesitas tarjeta de crédito).  
> ⏱️ **Tiempo estimado:** 5 a 10 minutos la primera vez.
>
> ⚡ **¿Prefieres un asistente interactivo desde la terminal?** Ejecuta el script de tu sistema para que abra el registro oficial, configure Git y te guíe paso a paso:
> - **Windows (CMD / doble clic):** `scripts\crear-cuenta-github.bat`
> - **Windows (PowerShell):** `powershell -ExecutionPolicy Bypass -File .\scripts\crear-cuenta-github.ps1`
> - **Linux / macOS:** `chmod +x scripts/crear-cuenta-github.sh && ./scripts/crear-cuenta-github.sh`

---

## 🗺️ Resumen del recorrido

```text
1. Crear cuenta gratis en GitHub
        ↓
2. Crear un repositorio público y vacío (o dejar que 'gh' lo cree por ti)
        ↓
3. Instalar y configurar Git (solo 1 vez)
        ↓
4. Autenticarte en GitHub (para permitir subir archivos)
        ↓
5. Ejecutar el script del proyecto → Opción [2]
        ↓
6. Activar GitHub Pages en Settings → Pages (Source: GitHub Actions)
        ↓
7. ¡Abrir y compartir tu URL pública!
   https://TU-USUARIO.github.io/TU-REPOSITORIO/
```

---

## Paso 1: Crear tu cuenta GRATIS en GitHub

1. Abre tu navegador y entra a **[https://github.com/signup](https://github.com/signup)**.
2. Completa los campos que te pide el formulario:
   - **Email (Correo electrónico):** usa un correo al que tengas acceso ahora mismo (te enviarán un código de verificación).
   - **Password (Contraseña):** crea una contraseña segura (mínimo 15 caracteres, o al menos 8 caracteres combinando letras minúsculas y un número).
   - **Username (Nombre de usuario):** elige un apodo corto, solo con letras, números y guiones simples, sin espacios, puntos ni `@` (por ejemplo, `ana-dev` o `carlos-web`).
     > ⚠️ **Consejo importante:** Tu **nombre de usuario** es lo que aparece en `https://github.com/tu-usuario` y formará parte de tu URL pública (`https://tu-usuario.github.io/...`). **No lo confundas con tu correo electrónico** (`tu-correo@gmail.com`).
   - **Country/Region:** selecciona tu país.
3. Pulsa **Create account** y resuelve la verificación de seguridad (rompecabezas visual).
4. Revisa tu bandeja de entrada (o carpeta de spam), copia el **código de 8 dígitos** que envió GitHub y pégalo en la pantalla de verificación.
5. Si GitHub te muestra preguntas de personalización o planes, elige siempre la opción gratuita (**Free** / *Continue for free* / *Skip personalization*).
6. ¡Listo! Ya tienes tu cuenta. **Anota tu nombre de usuario (apodo)**, lo necesitarás en los siguientes pasos.

---

## Paso 2: Crear tu repositorio público y vacío

Un **repositorio** es la carpeta en la nube donde vivirá tu página web.

> 💡 Si vas a usar **GitHub CLI (`gh auth login`)** en el Paso 4, puedes saltarte este paso manual: el script de deploy detectará tu usuario de `gh` y te ofrecerá crear el repositorio público automáticamente.

1. Con tu sesión iniciada en GitHub, entra directamente a **[https://github.com/new](https://github.com/new)** (o haz clic en el botón **`+`** arriba a la derecha → **New repository**).
2. Completa solo estos campos:
   - **Repository name:** escribe un nombre corto sin espacios, por ejemplo:
     ```text
     ideario-digital
     ```
     *(Truco pro: si nombras el repositorio exactamente `tu-usuario.github.io`, tu URL final será directamente `https://tu-usuario.github.io/` sin subcarpeta).*
   - **Visibility:** deja marcado **Public** (en cuentas gratuitas, GitHub Pages requiere que el repositorio sea público).
3. **MUY IMPORTANTE — Deja el repositorio completamente vacío:**
   - **NO** actives *Add a README file*.
   - **NO** selecciones *.gitignore* ni *License*.
   *(Este proyecto ya trae su propio `.gitignore` y el workflow `.github/workflows/deploy-pages.yml`; si agregas archivos iniciales en GitHub, al subir podría darte un conflicto).*
4. Haz clic en el botón verde **Create repository**.

---

## Paso 3: Instalar y configurar Git (solo se hace una vez)

**Git** es la herramienta que sube los archivos desde tu computadora hacia GitHub.

### 3.1. Comprueba si ya tienes Git instalado

Abre una terminal y ejecuta:

```bash
git --version
```

- Si responde algo como `git version 2.x.x`, **ya lo tienes instalado** (pasa al punto 3.2).
- Si dice que no se reconoce el comando, instálalo según tu sistema:
  - **Windows:** descárgalo desde **[https://git-scm.com/downloads](https://git-scm.com/downloads)** y ejecuta el instalador dejando todas las opciones por defecto (*Siguiente → Siguiente → Instalar*). Al terminar, **cierra y vuelve a abrir tu terminal**.
  - **Linux (Ubuntu / Debian):**
    ```bash
    sudo apt update && sudo apt install git
    ```
  - **Linux (Fedora):**
    ```bash
    sudo dnf install git
    ```
  - **Linux (Arch):**
    ```bash
    sudo pacman -S git
    ```
  - **macOS:**
    ```bash
    xcode-select --install
    ```

### 3.2. Configura tu nombre y correo en Git

Ejecuta estos dos comandos reemplazando los textos por tu nombre y el **mismo correo** con el que creaste tu cuenta de GitHub:

```bash
git config --global user.name "Tu Nombre"
git config --global user.email "tu-correo@ejemplo.com"
```

---

## Paso 4: Autenticarte en GitHub (para que `git push` funcione)

> ⚠️ **Importante:** Por seguridad, GitHub **NO acepta tu contraseña normal** cuando subes código desde la terminal. Usa una de estas tres opciones según tu sistema:

### Opción A — Windows (más fácil, automática)
Git para Windows incluye **Git Credential Manager**. Cuando el script suba tus archivos en el Paso 5, se abrirá una ventana emergente: haz clic en **Sign in with your browser**, inicia sesión en GitHub y autoriza el acceso.

### Opción B — Linux, macOS o Windows con GitHub CLI (`gh`) ⭐ Recomendada
Si instalas la herramienta oficial **[GitHub CLI (`gh`)](https://cli.github.com/)** y ejecutas:

```bash
gh auth login
```

Elige: `GitHub.com` → `HTTPS` → `Yes` (autenticar Git) → `Login with a web browser`.  
**Ventajas extra:** los scripts de este proyecto detectan `gh` automáticamente para:
- **Rellenar tu usuario real de GitHub** sin riesgo de confundirlo con tu correo.
- **Comprobar o crear el repositorio público** en GitHub desde la terminal.
- **Activar GitHub Pages con GitHub Actions** automáticamente al terminar el envío.

### Opción C — Personal Access Token (funciona en cualquier sistema)
Si la terminal te pide `Username` y `Password` al hacer `git push`:

1. En GitHub, entra a **[https://github.com/settings/tokens](https://github.com/settings/tokens)** (o foto de perfil → **Settings** → **Developer settings** → **Personal access tokens** → **Tokens (classic)**).
2. Haz clic en **Generate new token** → **Generate new token (classic)**.
3. En **Note**, escribe un recordatorio, por ejemplo: `Deploy GitHub Pages`.
4. En **Expiration**, elige la duración que prefieras (por ejemplo, `90 days`).
5. En **Select scopes**, marca la casilla **`repo`**.
6. Baja hasta el final y pulsa **Generate token**.
7. **Copia el código que empieza con `ghp_...`** (solo se muestra una vez).
8. Cuando Git te pida:
   - `Username for 'https://github.com':` escribe tu **usuario de GitHub** (apodo, NO tu correo).
   - `Password for 'https://...@github.com':` **pega el token `ghp_...`** (en la terminal no se ven puntitos ni asteriscos al pegar; es normal, solo presiona `Enter`).

---

## Paso 5: Publicar GRATIS en GitHub Pages usando el script del proyecto

Desde la carpeta raíz de este proyecto (donde están las carpetas `codigo/`, `scripts/` y `documentos/`), ejecuta el asistente de tu sistema operativo:

- **Windows (Símbolo del Sistema / doble clic):**
  ```bat
  scripts\deploy.bat
  ```
- **Windows (PowerShell):**
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1
  ```
- **Linux o macOS:**
  ```bash
  chmod +x scripts/deploy.sh
  ./scripts/deploy.sh
  ```

### Qué responder dentro del asistente

1. En el menú principal, escribe **`2`** y presiona `Enter` *(también puedes elegir **`1`** para vista previa local, **`3`** para cambiar la carpeta de código web activa o **`4`** para diagnóstico `--check`)*:
   ```text
   [2] Publicar GRATIS en GitHub Pages y obtener mi URL pública
   ```
2. Si el proyecto tiene más de una carpeta con `index.html` (por ejemplo `codigo` y `codigoA`), el asistente te mostrará la lista detectada para que elijas cuál publicar (o presiones `Enter` para mantener la actual). Tu elección se guarda en `.deploy-source` y también puedes pasarla directo con `--dir <carpeta>` (o `-Dir <carpeta>` en PowerShell).
3. Si aún no configuraste tu nombre/correo en Git, el script te los pedirá.
4. Confirma o escribe tu **usuario de GitHub (NO tu correo)** (ej. `ana-dev`) y el **nombre de tu repositorio** (por defecto `ideario-digital`).
   - Si tienes sesión activa en `gh`, el script detectará y sugerirá tu usuario automáticamente.
   - Si escribes por error un correo electrónico con `@` o caracteres no permitidos, el script te avisará al instante y te pedirá corregirlo antes de modificar Git o `.deploy-source`.
   - Si en un intento anterior quedó guardado un remoto `origin` inválido, el script lo detectará y te guiará para repararlo.
5. Si `gh` está autenticado y el repositorio todavía no existe, te ofrecerá crearlo en público automáticamente (y se detendrá con un mensaje claro si GitHub reporta algún error).
6. Cuando pida un mensaje para el cambio, puedes escribir algo breve (ej. `Primera publicación`) o simplemente presionar **`Enter`** para usar el mensaje automático.
7. El script guardará la carpeta seleccionada en `.deploy-source` (y sincronizará `deploy-status.json` si aplica) y ejecutará `git add .`, `git commit` y `git push -u origin main`.
8. Al finalizar, verás en pantalla:
   - Tu **URL pública** resaltada en verde.
   - La carpeta web publicada (ej. `./codigo` o `./codigoA`).
   - Copiada automáticamente a tu portapapeles (cuando el sistema lo permite).
   - Guardada en el archivo local **`MI-URL-PUBLICA.txt`** (ignorado por `.gitignore`, solo para tu consulta).

<details>
<summary><strong>Alternativa: ¿Prefieres subir los archivos SIN usar Git ni la terminal? (100 % navegador)</strong></summary>

Si prefieres no instalar Git ahora mismo:
1. Abre tu repositorio vacío en `https://github.com/TU-USUARIO/TU-REPOSITORIO`.
2. Haz clic en el enlace **uploading an existing file**.
3. Arrastra dentro del recuadro los archivos que están **dentro de la carpeta `codigo/`**: `index.html`, `styles.css`, `app.js` y `deploy-status.json`.
4. Baja, deja el mensaje de commit por defecto y haz clic en el botón verde **Commit changes**.
5. En el **Paso 6**, elige **Deploy from a branch** → **`main`** + **`/ (root)`** → **Save** (porque subiste los archivos de `codigo/` directamente a la raíz del repositorio).

</details>

---

## Paso 6: Activar GitHub Pages (solo la primera vez)

> *(Si usaste GitHub CLI `gh`, el script ya intentó activar Pages automáticamente con GitHub Actions; igual puedes abrir el enlace para comprobarlo).*

1. Abre la configuración de Pages de tu repositorio:
   ```text
   https://github.com/TU-USUARIO/TU-REPOSITORIO/settings/pages
   ```
   *(También puedes llegar desde tu repositorio haciendo clic en la pestaña **Settings** → menú izquierdo **Pages**).*
2. En **Build and deployment → Source**, elige **GitHub Actions** *(recomendado: nuestro archivo `.github/workflows/deploy-pages.yml` lee `.deploy-source` y publica automáticamente la carpeta web seleccionada, como `./codigo` o `./codigoA`)*.
   - *(Solo usa **Deploy from a branch** → **`main`** + **`/ (root)`** si subiste manualmente los archivos de `codigo/` a la raíz del repositorio sin el workflow).*
3. Espera entre **1 y 2 minutos** mientras GitHub construye y publica tu sitio.
   - *(Opcional)* Puedes ver el progreso en tiempo real en la pestaña **Actions** de tu repositorio hasta que aparezca un check verde ✔️.
4. Recarga la página **Settings → Pages**. Arriba aparecerá un recuadro con tu enlace activo:
   ```text
   Your site is live at https://tu-usuario.github.io/ideario-digital/
   ```

---

## Paso 7: Verifica y comparte tu URL pública 🎉

1. Haz clic en **Visit site** o abre tu dirección en el navegador:
   ```text
   https://tu-usuario.github.io/ideario-digital/
   ```
2. Al abrirla, la propia aplicación **Ideario Digital** detectará automáticamente que ya está publicada en internet y mostrará el estado **En vivo en GitHub Pages** en la sección de publicación, con tu URL lista para copiar y compartir.

### ¿Cómo actualizar mi página en el futuro?

Cada vez que modifiques `codigo/index.html`, `codigo/styles.css` o `codigo/app.js`:

1. Guarda tus cambios.
2. Vuelve a ejecutar el script de tu sistema y elige nuevamente la opción **`2`**.
3. El script recordará tu repositorio automáticamente, actualizará `codigo/deploy-status.json` y subirá la nueva versión.
4. Espera ~1 minuto y recarga tu URL pública.

---

## 🛠️ Solución rápida de problemas comunes

| Qué pasó | Por qué ocurre | Cómo resolverlo |
| :--- | :--- | :--- |
| **`HTTP 404: Not Found` o `Repository not found`** | Se ingresó un **correo electrónico** (con `@`) en vez del usuario de GitHub, el usuario no coincide con tu sesión de `gh`, o el repositorio todavía no existe. | Usa tu **apodo de GitHub** (sin `@`, ej. `ana-dev`). Ejecuta `--check` para diagnosticar o corrige el remoto directamente con `./scripts/deploy.sh --deploy --user TU-USUARIO --repo TU-REPO` (o vuelve a abrir el menú interactivo para que el script repare `origin`). |
| **Error 404 (`There isn't a GitHub Pages site here`)** | GitHub Pages aún está publicando, el repo es privado o **Source** no está en **GitHub Actions**. | Espera 2 minutos, recarga con `Ctrl + Shift + R` y verifica que el repo sea **Public**, que **Settings → Pages → Source** esté en **GitHub Actions** y que el workflow en **Actions** esté en verde ✔️. |
| **`Authentication failed` o rechaza mi contraseña** | GitHub no acepta tu contraseña web en la terminal. | Usa **GitHub CLI (`gh auth login`)** o un **Personal Access Token (`ghp_...`)** (ver [Paso 4](#paso-4-autenticarte-en-github-para-que-git-push-funcione)). |
| **`rejected` / `Updates were rejected` al hacer push** | Creaste el repositorio marcando *Add a README* y ya tenía un commit inicial en GitHub. | Crea un repositorio nuevo completamente **vacío** o ejecuta `git pull --rebase origin main` y vuelve a correr el script. |
| **No veo los cambios que acabo de subir** | El navegador guardó la versión anterior en caché. | Haz recarga forzada (`Ctrl + Shift + R` en Windows/Linux o `Cmd + Shift + R` en macOS) o prueba en una ventana de incógnito. |
| **PowerShell bloquea `deploy.ps1`** | Política de seguridad de scripts de Windows. | Ejecuta `powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1`. |
| **`Permission denied` al ejecutar `deploy.sh`** | El archivo no tiene permiso de ejecución en Linux/macOS. | Ejecuta `chmod +x scripts/deploy.sh` y luego `./scripts/deploy.sh`. |

---

## ✅ Checklist rápido

- [ ] Creé mi cuenta gratuita en [github.com/signup](https://github.com/signup) y anoté mi **nombre de usuario (apodo, NO mi correo)**.
- [ ] Instalé Git y configuré `user.name` y `user.email`.
- [ ] Configuré mi acceso a GitHub (navegador, `gh auth login` o Personal Access Token).
- [ ] Creé un repositorio **Public** y **vacío** en [github.com/new](https://github.com/new) (o dejé que el script lo creara con `gh`).
- [ ] Ejecuté el script del proyecto y elegí **`[2] Publicar GRATIS en GitHub Pages y obtener mi URL pública`**.
- [ ] Verifiqué que GitHub Pages esté activo en **Settings → Pages** (**Source: GitHub Actions**).
- [ ] Abrí mi URL `https://tu-usuario.github.io/tu-repositorio/` y comprobé que funciona.
