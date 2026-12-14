# 🧭 Paso a paso: Crear tu cuenta en GitHub, publicar GRATIS en GitHub Pages y obtener tu URL pública

Esta guía te lleva **desde cero absoluto** (sin cuenta previa ni experiencia) hasta tener este proyecto publicado en internet **100 % gratis**, con candado `HTTPS` y una **URL pública** lista para abrir desde cualquier celular o computadora.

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
2. Crear un repositorio público y vacío
        ↓
3. Instalar y configurar Git (solo 1 vez)
        ↓
4. Autenticarte en GitHub (para permitir subir archivos)
        ↓
5. Ejecutar el script del proyecto → Opción [2]
        ↓
6. Activar GitHub Pages en Settings → Pages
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
   - **Username (Nombre de usuario):** elige un nombre corto, sin espacios ni tildes (por ejemplo, `ana-dev` o `carlos-web`).
     > ⚠️ **Consejo importante:** Tu nombre de usuario formará parte de tu URL pública: `https://tu-usuario.github.io/...`. Elige algo fácil de leer y compartir.
   - **Country/Region:** selecciona tu país.
3. Pulsa **Create account** y resuelve la verificación de seguridad (rompecabezas visual).
4. Revisa tu bandeja de entrada (o carpeta de spam), copia el **código de 8 dígitos** que envió GitHub y pégalo en la pantalla de verificación.
5. Si GitHub te muestra preguntas de personalización o planes, elige siempre la opción gratuita (**Free** / *Continue for free* / *Skip personalization*).
6. ¡Listo! Ya tienes tu cuenta. **Anota tu nombre de usuario** (lo necesitarás en los siguientes pasos).

---

## Paso 2: Crear tu repositorio público y vacío

Un **repositorio** es la carpeta en la nube donde vivirá tu página web.

1. Con tu sesión iniciada en GitHub, entra directamente a **[https://github.com/new](https://github.com/new)** (o haz clic en el botón **`+`** arriba a la derecha → **New repository**).
2. Completa solo estos campos:
   - **Repository name:** escribe un nombre corto sin espacios, por ejemplo:
     ```text
     mi-guia-deploy
     ```
     *(Truco pro: si nombras el repositorio exactamente `tu-usuario.github.io`, tu URL final será directamente `https://tu-usuario.github.io/` sin subcarpeta).*
   - **Visibility:** deja marcado **Public** (en cuentas gratuitas, GitHub Pages requiere que el repositorio sea público).
3. **MUY IMPORTANTE — Deja el repositorio completamente vacío:**
   - **NO** actives *Add a README file*.
   - **NO** selecciones *.gitignore* ni *License*.
   *(Este proyecto ya trae sus propios archivos `README.md` y `.gitignore`; si agregas otros en GitHub, al subir podría darte un conflicto).*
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
**Ventaja extra:** los scripts de este proyecto detectan `gh` automáticamente y pueden **crear el repositorio y activar GitHub Pages sin que tengas que entrar a la web**.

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
   - `Username for 'https://github.com':` escribe tu **usuario de GitHub**.
   - `Password for 'https://...@github.com':` **pega el token `ghp_...`** (en la terminal no se ven puntitos ni asteriscos al pegar; es normal, solo presiona `Enter`).

---

## Paso 5: Publicar GRATIS en GitHub Pages usando el script del proyecto

Desde la carpeta raíz de este proyecto (donde está `index.html`), ejecuta el asistente de tu sistema operativo:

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

1. En el menú principal, escribe **`2`** y presiona `Enter`:
   ```text
   [2] Publicar GRATIS en GitHub Pages y obtener mi URL pública
   ```
2. Si aún no configuraste tu nombre/correo en Git, el script te los pedirá.
3. Escribe tu **usuario de GitHub** (ej. `ana-dev`) y el **nombre de tu repositorio** (ej. `mi-guia-deploy`).
4. Cuando pida un mensaje para el cambio, puedes escribir algo breve (ej. `Primera publicación`) o simplemente presionar **`Enter`** para usar el mensaje automático.
5. El script ejecutará `git add`, `git commit` y `git push -u origin main`.
6. Al finalizar, verás en pantalla:
   - Tu **URL pública** resaltada en verde.
   - Copiada automáticamente a tu portapapeles (cuando el sistema lo permite).
   - Guardada en el archivo local **`MI-URL-PUBLICA.txt`** (ignorado por `.gitignore`, solo para tu consulta).

<details>
<summary><strong>Alternativa: ¿Prefieres subir los archivos SIN usar Git ni la terminal? (100 % navegador)</strong></summary>

Si prefieres no instalar Git ahora mismo:
1. Abre tu repositorio vacío en `https://github.com/TU-USUARIO/TU-REPOSITORIO`.
2. Haz clic en el enlace **uploading an existing file**.
3. Arrastra dentro del recuadro los archivos principales del proyecto: `index.html`, `styles.css`, `app.js` (y opcionalmente `README.md`, `GUIA-DEPLOY.md`, `paso_a_paso.md`).
4. Baja, deja el mensaje de commit por defecto y haz clic en el botón verde **Commit changes**.
5. Continúa directamente al **Paso 6** para activar GitHub Pages.

</details>

---

## Paso 6: Activar GitHub Pages (solo la primera vez)

> *(Si usaste GitHub CLI `gh`, el script ya intentó activar Pages automáticamente; igual puedes abrir el enlace para comprobarlo).*

1. Abre la configuración de Pages de tu repositorio:
   ```text
   https://github.com/TU-USUARIO/TU-REPOSITORIO/settings/pages
   ```
   *(También puedes llegar desde tu repositorio haciendo clic en la pestaña **Settings** → menú izquierdo **Pages**).*
2. En **Build and deployment → Source**, verifica que diga **Deploy from a branch**.
3. En **Branch**:
   - Primer desplegable: selecciona **`main`**.
   - Segundo desplegable: selecciona **`/ (root)`**.
   - Haz clic en **Save**.
4. Espera entre **1 y 2 minutos** mientras GitHub construye y publica tu sitio.
   - *(Opcional)* Puedes ver el progreso en tiempo real en la pestaña **Actions** de tu repositorio hasta que aparezca un check verde ✔️.
5. Recarga la página **Settings → Pages**. Arriba aparecerá un recuadro con tu enlace activo:
   ```text
   Your site is live at https://tu-usuario.github.io/mi-guia-deploy/
   ```

---

## Paso 7: Verifica y comparte tu URL pública 🎉

1. Haz clic en **Visit site** o abre tu dirección en el navegador:
   ```text
   https://tu-usuario.github.io/mi-guia-deploy/
   ```
2. Al abrirla, esta propia página detectará automáticamente que ya está publicada en internet y mostrará un **banner verde en la parte superior** con tu URL real lista para copiar y compartir por WhatsApp, correo o redes sociales.

### ¿Cómo actualizar mi página en el futuro?

Cada vez que modifiques `index.html`, `styles.css` o `app.js`:

1. Guarda tus cambios.
2. Vuelve a ejecutar el script de tu sistema y elige nuevamente la opción **`2`**.
3. El script recordará tu repositorio automáticamente y subirá la nueva versión.
4. Espera ~1 minuto y recarga tu URL pública.

---

## 🛠️ Solución rápida de problemas comunes

| Qué pasó | Por qué ocurre | Cómo resolverlo |
| :--- | :--- | :--- |
| **Error 404 (There isn't a GitHub Pages site here)** | GitHub Pages aún está publicando, el repo es privado o falta `index.html` en la raíz. | Espera 2 minutos, recarga con `Ctrl + Shift + R` y verifica que el repo sea **Public** y que `index.html` esté en minúsculas en la raíz. |
| **`Authentication failed` o rechaza mi contraseña** | GitHub no acepta tu contraseña web en la terminal. | Usa **GitHub CLI (`gh auth login`)** o un **Personal Access Token (`ghp_...`)** (ver [Paso 4](#paso-4-autenticarte-en-github-para-que-git-push-funcione)). |
| **`rejected` / `Updates were rejected` al hacer push** | Creaste el repositorio marcando *Add a README* y ya tenía un commit inicial en GitHub. | Crea un repositorio nuevo completamente **vacío** o ejecuta `git pull --rebase origin main` y vuelve a correr el script. |
| **No veo los cambios que acabo de subir** | El navegador guardó la versión anterior en caché. | Haz recarga forzada (`Ctrl + Shift + R` en Windows/Linux o `Cmd + Shift + R` en macOS) o prueba en una ventana de incógnito. |
| **PowerShell bloquea `deploy.ps1`** | Política de seguridad de scripts de Windows. | Ejecuta `powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1`. |
| **`Permission denied` al ejecutar `deploy.sh`** | El archivo no tiene permiso de ejecución en Linux/macOS. | Ejecuta `chmod +x scripts/deploy.sh` y luego `./scripts/deploy.sh`. |

---

## ✅ Checklist rápido

- [ ] Creé mi cuenta gratuita en [github.com/signup](https://github.com/signup) y verifiqué mi correo.
- [ ] Creé un repositorio **Public** y **vacío** en [github.com/new](https://github.com/new).
- [ ] Instalé Git y configuré `user.name` y `user.email`.
- [ ] Configuré mi acceso a GitHub (navegador, `gh auth login` o Personal Access Token).
- [ ] Ejecuté el script del proyecto y elegí **`[2] Publicar GRATIS en GitHub Pages y obtener mi URL pública`**.
- [ ] Activé GitHub Pages en **Settings → Pages** (`main` + `/ (root)` → **Save**).
- [ ] Abrí mi URL `https://tu-usuario.github.io/tu-repositorio/` y comprobé que funciona.
