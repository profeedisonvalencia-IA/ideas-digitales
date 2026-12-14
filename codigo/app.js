(() => {
  'use strict';

  /* ========================================================================
     1. Datos base de la guía, catalizador y ejemplos
     ======================================================================== */

  const STORAGE_KEY = 'ideario-digital-state-v1';
  const THEME_STORAGE_KEY = 'ideario-color-scheme';

  const STAGE_META = {
    borrador: { label: 'Borrador', icon: '✎' },
    validacion: { label: 'En validación', icon: '◎' },
    priorizada: { label: 'Priorizada', icon: '★' },
    mvp: { label: 'MVP / Lanzamiento', icon: '▲' }
  };

  const VALIDATION_STEPS = [
    { id: 'v1', text: 'Entrevistar o encuestar al menos a 5 personas del nicho objetivo.' },
    { id: 'v2', text: 'Confirmar que el problema cuesta tiempo, dinero o frustración frecuente.' },
    { id: 'v3', text: 'Analizar 3 alternativas actuales y definir tu ventaja diferenciadora.' },
    { id: 'v4', text: 'Publicar una página simple o prototipo con propuesta de valor clara.' },
    { id: 'v5', text: 'Conseguir los primeros interesados reales (lista de espera o preventa).' }
  ];

  const GUIDE_PHASES = [
    {
      id: 'fase-1',
      badge: 'Fase 01',
      title: 'Descubrimiento de problemas y nichos rentables',
      duration: '30–45 min',
      goal: 'Las mejores ideas no nacen de «inventar algo genial», sino de observar fricciones repetitivas que las personas ya intentan resolver con hojas de cálculo, procesos manuales o herramientas torpes.',
      prompts: [
        '¿Qué tarea repetitiva te quita más de 2 horas cada semana a ti o a tus colegas?',
        '¿De qué se quejan constantemente los usuarios en reseñas de 2 y 3 estrellas de herramientas populares?',
        '¿Qué grupo profesional tiene presupuesto y urgencia para ahorrar tiempo o evitar errores?'
      ],
      tip: 'Consejo clave: busca dolores «aspirina» (urgentes y medibles) antes que ideas «vitamina» (bonitas pero postergables).',
      actionLabel: 'Abrir catalizador de ideas',
      actionType: 'scroll-catalyst',
      tasks: [
        { id: 'f1-t1', text: 'Listar 3 nichos o comunidades que conozco de primera mano.' },
        { id: 'f1-t2', text: 'Recolectar al menos 5 quejas o preguntas reales en foros, reseñas o entrevistas.' },
        { id: 'f1-t3', text: 'Identificar cómo resuelven hoy el problema (Excel, WhatsApp, plantillas sueltas).' },
        { id: 'f1-t4', text: 'Seleccionar los 2 dolores con mayor frecuencia e impacto económico o de tiempo.' }
      ]
    },
    {
      id: 'fase-2',
      badge: 'Fase 02',
      title: 'Audiencia específica y propuesta de valor',
      duration: '30 min',
      goal: 'Un producto «para todo el mundo» no resuena con nadie. Acota exactamente a quién ayudas, qué resultado concreto entregas y en cuánto tiempo lo perciben.',
      prompts: [
        '¿Cómo describirías a tu cliente ideal en una sola frase sin usar términos genéricos?',
        '¿Cuál es el «antes y después» tangible que consigue tras usar tu producto?',
        '¿Por qué elegiría tu solución frente a buscar tutoriales gratis o usar una herramienta genérica?'
      ],
      tip: 'Fórmula útil: «Ayudo a [nicho concreto] a lograr [resultado medible] sin [fricción principal] mediante [formato digital]».',
      actionLabel: 'Registrar una idea ahora',
      actionType: 'new-idea',
      tasks: [
        { id: 'f2-t1', text: 'Definir el perfil del comprador (rol, contexto y nivel técnico).' },
        { id: 'f2-t2', text: 'Redactar la propuesta de valor en una sola oración clara y verificable.' },
        { id: 'f2-t3', text: 'Identificar 2 canales concretos donde esta audiencia ya busca soluciones.' },
        { id: 'f2-t4', text: 'Anotar las 3 objeciones principales que podrían frenar la compra.' }
      ]
    },
    {
      id: 'fase-3',
      badge: 'Fase 03',
      title: 'Elección del formato digital y monetización',
      duration: '25 min',
      goal: 'Un mismo problema puede resolverse con una plantilla descargable, un mini-curso o un Micro-SaaS. Elige el formato con la mejor relación entre velocidad de creación y valor percibido.',
      prompts: [
        '¿El usuario necesita aprender un método (curso/guía), acelerar una tarea (plantilla/kit) o automatizarla (Micro-SaaS/herramienta)?',
        '¿Tiene sentido empezar con un activo ligero (plantilla o guía) antes de programar software?',
        '¿El modelo de cobro encaja con la frecuencia del problema (pago único vs. suscripción)?'
      ],
      tip: 'Regla de escalera: muchas empresas SaaS exitosas empezaron vendiendo una plantilla, auditoría o guía que validó la demanda en días.',
      actionLabel: 'Probar formatos en el catalizador',
      actionType: 'scroll-catalyst',
      tasks: [
        { id: 'f3-t1', text: 'Elegir el formato digital mínimo viable para entregar el resultado prometido.' },
        { id: 'f3-t2', text: 'Definir el modelo de ingresos (pago único, suscripción, freemium o licencia).' },
        { id: 'f3-t3', text: 'Estimar un rango de precio anclado al valor o tiempo ahorrado.' },
        { id: 'f3-t4', text: 'Confirmar qué herramientas o habilidades necesitas (y cuáles puedes evitar al inicio).' }
      ]
    },
    {
      id: 'fase-4',
      badge: 'Fase 04',
      title: 'Evaluación objetiva y priorización (Método ICE)',
      duration: '20 min',
      goal: 'El entusiasmo inicial suele engañar. Evalúa cada idea del 1 al 10 en Impacto, Confianza y Facilidad para concentrar tu energía en las «Victorias rápidas».',
      prompts: [
        'Impacto (1–10): si funciona, ¿cuánto valor y retorno económico puede generar?',
        'Confianza (1–10): ¿tienes evidencia real de clientes o solo una corazonada?',
        'Facilidad (1–10): ¿puedes lanzar una primera versión útil en menos de 2 semanas?'
      ],
      tip: 'Prioriza primero ideas con ICE ≥ 7.5 situadas en el cuadrante de «Victorias rápidas» para ganar tracción y aprendizaje rápido.',
      actionLabel: 'Ver matriz de priorización',
      actionType: 'scroll-matrix',
      tasks: [
        { id: 'f4-t1', text: 'Registrar al menos 3 ideas candidatas en el gestor para poder compararlas.' },
        { id: 'f4-t2', text: 'Puntuar Impacto, Confianza y Facilidad con criterio honesto.' },
        { id: 'f4-t3', text: 'Revisar la Matriz ICE e identificar tu idea ganadora del cuadrante superior derecho.' },
        { id: 'f4-t4', text: 'Descartar o pausar conscientemente el resto para evitar dispersión.' }
      ]
    },
    {
      id: 'fase-5',
      badge: 'Fase 05',
      title: 'Validación rápida y plan de MVP en 14 días',
      duration: '45 min',
      goal: 'Antes de invertir meses construyendo, busca una señal de compromiso real: respuestas detalladas, correos de interesados o preventas con precio de lanzamiento.',
      prompts: [
        '¿Qué versión mínima resuelve el 80% del problema central en un solo flujo?',
        '¿Qué señal concreta te demostrará que vale la pena seguir (ej. 20 registros o 5 preventas)?',
        '¿Qué funcionalidades secundarias vas a dejar fuera de la versión 1.0?'
      ],
      tip: 'No preguntes «¿te gustaría esto?» (la gente suele decir que sí por cortesía). Pide una acción real: tiempo, correo o reserva.',
      actionLabel: 'Ir al centro de publicación (Deploy)',
      actionType: 'scroll-deploy',
      tasks: [
        { id: 'f5-t1', text: 'Definir el criterio de éxito cuantitativo para validar la idea.' },
        { id: 'f5-t2', text: 'Crear un prototipo clicable, índice de contenidos o landing de una página.' },
        { id: 'f5-t3', text: 'Compartir la propuesta con al menos 10 personas del público objetivo.' },
        { id: 'f5-t4', text: 'Documentar aprendizajes y decidir: lanzar MVP, iterar enfoque o pivotar.' }
      ]
    }
  ];

  const CATALYST_DATA = {
    audience: [
      'Diseñadores y desarrolladores freelance',
      'Pequeñas tiendas e-commerce locales',
      'Docentes y formadores independientes',
      'Equipos remotos de menos de 20 personas',
      'Consultores de marketing y agencias boutique',
      'Creadores de contenido y newsletters',
      'Clínicas privadas y terapeutas independientes',
      'Estudiantes universitarios de carreras STEM',
      'Arquitectos y estudios de interiorismo',
      'Emprendedores SaaS en fase temprana'
    ],
    pain: [
      'pierden horas armando presupuestos y propuestas desde cero cada semana',
      'tienen clientes y seguimiento dispersos entre correos, chats y hojas sueltas',
      'no logran transformar visitas o seguidores en ventas predecibles',
      'sufren bloqueos al documentar procesos repetitivos para delegar',
      'dedican demasiado tiempo a crear reportes periódicos de resultados',
      'cometen errores costosos al estimar tiempos y márgenes de proyecto',
      'tienen dificultad para dar onboarding consistente a nuevos clientes',
      'quieren aprovechar IA práctica sin perder horas aprendiendo prompts complejos'
    ],
    format: [
      { label: 'Plantilla / Kit interactivo (Notion, Figma o Sheets)', value: 'Plantilla / Kit' },
      { label: 'Micro-SaaS enfocado en un solo flujo', value: 'Micro-SaaS' },
      { label: 'Mini-curso accionable con casos reales', value: 'Curso / Formación' },
      { label: 'E-book práctico + banco de recursos listos', value: 'E-book / Guía' },
      { label: 'Calculadora o herramienta web sin registro', value: 'App / Herramienta' },
      { label: 'Comunidad privada + boletín curado semanal', value: 'Comunidad / Newsletter' }
    ]
  };

  const DEFAULT_IDEAS = [
    {
      id: 'idea-sample-1',
      title: 'Kit de Propuestas y Calculadora de Tarifas Freelance',
      audience: 'Diseñadores y desarrolladores freelance',
      format: 'Plantilla / Kit',
      problem: 'Cotizan cada proyecto desde cero, subestiman horas ocultas y pierden clientes por enviar presupuestos poco claros.',
      solution: 'Sistema listo para duplicar con calculadora de tarifa/hora rentable, 5 plantillas de propuesta comercial y guiones de seguimiento.',
      monetization: 'Pago único',
      stage: 'priorizada',
      impact: 8,
      confidence: 9,
      ease: 9,
      notes: 'Validar compartiendo una calculadora gratuita en LinkedIn y comunidades de diseño para captar correos antes del lanzamiento.',
      validation: { v1: true, v2: true, v3: true, v4: false, v5: false },
      createdAt: Date.now() - 86400000 * 3
    },
    {
      id: 'idea-sample-2',
      title: 'Pulso de Onboarding para Agencias Boutique',
      audience: 'Consultores de marketing y agencias boutique',
      format: 'Micro-SaaS',
      problem: 'Cada cliente nuevo tarda semanas en enviar accesos, logos y archivos, retrasando el inicio de las campañas.',
      solution: 'Portal minimalista con enlace único que guía al cliente paso a paso y envía recordatorios automáticos hasta completar el checklist.',
      monetization: 'Suscripción mensual',
      stage: 'validacion',
      impact: 9,
      confidence: 7,
      ease: 6,
      notes: 'Hablar con 8 dueños de agencias pequeñas. Probar primero con un prototipo navegable y precio piloto de $19/mes.',
      validation: { v1: true, v2: true, v3: false, v4: false, v5: false },
      createdAt: Date.now() - 86400000 * 2
    },
    {
      id: 'idea-sample-3',
      title: 'Guía Práctica de Automatización sin Código para Docentes',
      audience: 'Docentes y formadores independientes',
      format: 'Curso / Formación',
      problem: 'Invierten fines de semana corrigiendo cuestionarios, enviando certificados y organizando entregas manualmente.',
      solution: 'Mini-curso en 6 lecciones de 15 minutos con plantillas descargables para automatizar asistencia, retroalimentación y diplomas.',
      monetization: 'Pago único',
      stage: 'mvp',
      impact: 7,
      confidence: 8,
      ease: 8,
      notes: 'Ya existen 14 docentes interesados tras un taller piloto. Grabar la primera versión en 10 días.',
      validation: { v1: true, v2: true, v3: true, v4: true, v5: false },
      createdAt: Date.now() - 86400000
    }
  ];

  /* ========================================================================
     2. Estado de la aplicación y persistencia
     ======================================================================== */

  let state = loadState();
  let activeDetailId = null;
  let pendingConfirmAction = null;

  const catalystState = {
    audienceIdx: 0,
    painIdx: 0,
    formatIdx: 0,
    locks: { audience: false, pain: false, format: false }
  };

  function cloneDefaults() {
    return {
      guideChecks: { 'f1-t1': true },
      ideas: DEFAULT_IDEAS.map((item) => ({
        ...item,
        validation: { ...item.validation }
      }))
    };
  }

  function loadState() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return cloneDefaults();
      const parsed = JSON.parse(raw);
      if (!parsed || !Array.isArray(parsed.ideas) || typeof parsed.guideChecks !== 'object') {
        return cloneDefaults();
      }
      return {
        guideChecks: parsed.guideChecks || {},
        ideas: parsed.ideas.map(normalizeIdea)
      };
    } catch {
      return cloneDefaults();
    }
  }

  function saveState() {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      showToast('No se pudo guardar en el almacenamiento local del navegador.');
    }
  }

  function normalizeIdea(raw) {
    const clamp = (n, fallback) => {
      const num = Number(n);
      if (Number.isNaN(num)) return fallback;
      return Math.min(10, Math.max(1, Math.round(num)));
    };
    const validStage = STAGE_META[raw.stage] ? raw.stage : 'borrador';
    return {
      id: String(raw.id || `idea-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`),
      title: String(raw.title || 'Idea sin título').trim(),
      audience: String(raw.audience || 'Por definir').trim(),
      format: String(raw.format || 'Micro-SaaS').trim(),
      problem: String(raw.problem || '').trim(),
      solution: String(raw.solution || '').trim(),
      monetization: String(raw.monetization || 'Pago único').trim(),
      stage: validStage,
      impact: clamp(raw.impact, 7),
      confidence: clamp(raw.confidence, 7),
      ease: clamp(raw.ease, 7),
      notes: String(raw.notes || '').trim(),
      validation: raw.validation && typeof raw.validation === 'object' ? { ...raw.validation } : {},
      createdAt: Number(raw.createdAt) || Date.now()
    };
  }

  function calcIce(idea) {
    return (idea.impact + idea.confidence + idea.ease) / 3;
  }

  function getQuadrant(idea) {
    const highImpact = idea.impact >= 6;
    const highEase = idea.ease >= 6;
    if (highImpact && highEase) return { label: 'Victoria rápida', isQuickWin: true };
    if (highImpact && !highEase) return { label: 'Apuesta grande', isQuickWin: false };
    if (!highImpact && highEase) return { label: 'Complemento', isQuickWin: false };
    return { label: 'Replantear', isQuickWin: false };
  }

  function countValidationDone(idea) {
    return VALIDATION_STEPS.filter((step) => Boolean(idea.validation?.[step.id])).length;
  }

  function escapeHtml(str) {
    return String(str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  /* ========================================================================
     3. Notificaciones y Región Viva Accesible
     ======================================================================== */

  let toastTimer = null;

  function announce(message) {
    const announcer = document.getElementById('live-announcer');
    if (!announcer) return;
    announcer.textContent = '';
    setTimeout(() => {
      announcer.textContent = message;
    }, 50);
  }

  function showToast(message) {
    const toast = document.getElementById('toast');
    if (!toast) return;
    toast.textContent = message;
    toast.hidden = false;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => {
      toast.hidden = true;
    }, 3400);
  }

  /* ========================================================================
     4. Control de Tema (Dark Mode Toggle — especificación de 2 estados)
     ======================================================================== */

  function initThemeToggle() {
    const meta = document.querySelector('meta[name="color-scheme"]');
    const toggleBtn = document.getElementById('theme-toggle');
    const systemDarkQuery = window.matchMedia('(prefers-color-scheme: dark)');

    const getStoredScheme = () => {
      try {
        const val = localStorage.getItem(THEME_STORAGE_KEY);
        return val === 'light' || val === 'dark' ? val : null;
      } catch {
        return null;
      }
    };

    const applyScheme = (override) => {
      meta.content = override || 'light dark';
    };

    toggleBtn?.addEventListener('click', () => {
      const systemScheme = systemDarkQuery.matches ? 'dark' : 'light';
      const currentRendered = getStoredScheme() || systemScheme;
      const target = currentRendered === 'dark' ? 'light' : 'dark';

      let nextStored = null;
      if (target !== systemScheme) {
        nextStored = target;
      }

      try {
        if (nextStored) {
          localStorage.setItem(THEME_STORAGE_KEY, nextStored);
        } else {
          localStorage.removeItem(THEME_STORAGE_KEY);
        }
      } catch {
        /* Aplicar igualmente aunque no se persista */
      }

      applyScheme(nextStored);
      showToast(
        nextStored
          ? `Tema ${target === 'dark' ? 'oscuro' : 'claro'} activado.`
          : 'Tema sincronizado con la preferencia del sistema.'
      );
    });

    // Sincronizar si el tema cambia en otra pestaña
    window.addEventListener('storage', (event) => {
      if (event.key === THEME_STORAGE_KEY) {
        const val = event.newValue === 'light' || event.newValue === 'dark' ? event.newValue : null;
        applyScheme(val);
      }
    });
  }

  /* ========================================================================
     5. Renderizado de KPIs y Guía Metodológica (<details>/<summary>)
     ======================================================================== */

  function renderKpis() {
    const totalTasks = GUIDE_PHASES.reduce((acc, p) => acc + p.tasks.length, 0);
    const doneTasks = GUIDE_PHASES.reduce(
      (acc, p) => acc + p.tasks.filter((t) => Boolean(state.guideChecks[t.id])).length,
      0
    );
    const percent = totalTasks ? Math.round((doneTasks / totalTasks) * 100) : 0;

    const progressEl = document.getElementById('guide-progress-bar');
    document.getElementById('kpi-guide-percent').textContent = `${percent}%`;
    document.getElementById('kpi-guide-detail').textContent = `${doneTasks} de ${totalTasks} tareas completadas`;
    if (progressEl) {
      progressEl.value = percent;
      progressEl.textContent = `${percent}%`;
    }

    const ideasCount = state.ideas.length;
    document.getElementById('kpi-total-ideas').textContent = String(ideasCount);
    const quickWins = state.ideas.filter((i) => getQuadrant(i).isQuickWin).length;
    document.getElementById('kpi-ideas-detail').textContent =
      ideasCount === 0
        ? 'Registra tu primera idea'
        : `${quickWins} ${quickWins === 1 ? 'victoria rápida' : 'victorias rápidas'}`;

    const sortedByIce = [...state.ideas].sort((a, b) => calcIce(b) - calcIce(a));
    if (sortedByIce.length > 0) {
      const top = sortedByIce[0];
      document.getElementById('kpi-top-score').textContent = calcIce(top).toFixed(1);
      document.getElementById('kpi-top-name').textContent = top.title;
    } else {
      document.getElementById('kpi-top-score').textContent = '—';
      document.getElementById('kpi-top-name').textContent = 'Sin ideas aún';
    }

    const activeValidation = state.ideas.filter((i) => i.stage === 'validacion' || i.stage === 'mvp').length;
    document.getElementById('kpi-mvp-count').textContent = String(activeValidation);
  }

  function renderGuide() {
    const container = document.getElementById('guide-accordion');
    if (!container) return;

    // Preservar qué fases estaban abiertas si se re-renderiza
    const openMap = new Map();
    container.querySelectorAll('details.phase-item').forEach((el) => {
      openMap.set(el.dataset.phaseId, el.open);
    });

    container.innerHTML = GUIDE_PHASES.map((phase, index) => {
      const completed = phase.tasks.filter((t) => Boolean(state.guideChecks[t.id])).length;
      const total = phase.tasks.length;
      const isComplete = completed === total;
      const isOpen = openMap.has(phase.id) ? openMap.get(phase.id) : index === 0;

      const promptsHtml = phase.prompts.map((p) => `<li>${escapeHtml(p)}</li>`).join('');
      const tasksHtml = phase.tasks
        .map((task) => {
          const checked = state.guideChecks[task.id] ? 'checked' : '';
          return `
            <label class="check-row" for="task-${escapeHtml(task.id)}">
              <input type="checkbox" id="task-${escapeHtml(task.id)}" data-task-id="${escapeHtml(task.id)}" ${checked}>
              <span class="check-text">${escapeHtml(task.text)}</span>
            </label>
          `;
        })
        .join('');

      return `
        <details class="phase-item" data-phase-id="${escapeHtml(phase.id)}" ${isOpen ? 'open' : ''}>
          <summary class="phase-summary">
            <span class="phase-badge">${escapeHtml(phase.badge)}</span>
            <span class="phase-title-text">${escapeHtml(phase.title)}</span>
            <span class="phase-status ${isComplete ? 'is-complete' : ''}">
              ${isComplete ? '✓ Completada' : `${completed}/${total} tareas · ${escapeHtml(phase.duration)}`}
            </span>
          </summary>

          <div class="phase-body">
            <div class="phase-overview">
              <p class="phase-goal">${escapeHtml(phase.goal)}</p>
              <div>
                <h3 class="phase-checklist-title">Preguntas disparadoras</h3>
                <ul class="phase-prompts">${promptsHtml}</ul>
              </div>
              <p class="phase-tip">${escapeHtml(phase.tip)}</p>
            </div>

            <div class="phase-checklist-panel">
              <h3 class="phase-checklist-title">Checklist práctico de esta fase</h3>
              <div class="checklist-group">${tasksHtml}</div>
              <div class="phase-footer-action">
                <button type="button" class="btn btn-secondary btn-sm" data-phase-action="${escapeHtml(phase.actionType)}">
                  ${escapeHtml(phase.actionLabel)}
                </button>
              </div>
            </div>
          </div>
        </details>
      `;
    }).join('');

    syncExpandAllButton();
  }

  function syncExpandAllButton() {
    const toggleBtn = document.getElementById('toggle-all-phases');
    const items = document.querySelectorAll('#guide-accordion > details.phase-item');
    if (!toggleBtn || items.length === 0) return;
    const allOpen = Array.from(items).every((d) => d.open);
    toggleBtn.setAttribute('aria-expanded', String(allOpen));
  }

  function initGuideEvents() {
    const container = document.getElementById('guide-accordion');
    const toggleAllBtn = document.getElementById('toggle-all-phases');
    const resetGuideBtn = document.getElementById('reset-guide-btn');

    container?.addEventListener('change', (event) => {
      const input = event.target;
      if (!(input instanceof HTMLInputElement) || !input.dataset.taskId) return;
      state.guideChecks[input.dataset.taskId] = input.checked;
      saveState();

      // Actualizar solo el contador de la fase afectada sin cerrar/recrear nodos
      const details = input.closest('details.phase-item');
      const phase = GUIDE_PHASES.find((p) => p.id === details?.dataset.phaseId);
      if (details && phase) {
        const completed = phase.tasks.filter((t) => Boolean(state.guideChecks[t.id])).length;
        const total = phase.tasks.length;
        const isComplete = completed === total;
        const statusEl = details.querySelector('.phase-status');
        if (statusEl) {
          statusEl.classList.toggle('is-complete', isComplete);
          statusEl.textContent = isComplete
            ? '✓ Completada'
            : `${completed}/${total} tareas · ${phase.duration}`;
        }
      }
      renderKpis();
    });

    container?.addEventListener('click', (event) => {
      const btn = event.target.closest('[data-phase-action]');
      if (!btn) return;
      const action = btn.dataset.phaseAction;
      if (action === 'new-idea') {
        openIdeaModal();
      } else if (action === 'scroll-catalyst') {
        document.getElementById('catalizador')?.scrollIntoView();
      } else if (action === 'scroll-matrix') {
        document.getElementById('matriz')?.scrollIntoView();
      } else if (action === 'scroll-ideas') {
        document.getElementById('ideas')?.scrollIntoView();
      } else if (action === 'scroll-deploy') {
        document.getElementById('publicar')?.scrollIntoView();
      }
    });

    // toggle no burbujea, escuchar en fase de captura
    document.addEventListener(
      'toggle',
      (event) => {
        if (event.target instanceof HTMLDetailsElement && event.target.matches('#guide-accordion > details')) {
          syncExpandAllButton();
        }
      },
      { capture: true }
    );

    toggleAllBtn?.addEventListener('click', () => {
      const shouldExpand = toggleAllBtn.getAttribute('aria-expanded') !== 'true';
      document.querySelectorAll('#guide-accordion > details.phase-item').forEach((details) => {
        details.open = shouldExpand;
      });
      syncExpandAllButton();
    });

    resetGuideBtn?.addEventListener('click', () => {
      openConfirmDialog(
        '¿Reiniciar progreso de la guía?',
        'Se desmarcarán todas las tareas completadas de las 5 fases. Tus ideas guardadas permanecerán intactas.',
        'Reiniciar',
        () => {
          state.guideChecks = {};
          saveState();
          renderGuide();
          renderKpis();
          showToast('Progreso de la guía reiniciado.');
        }
      );
    });
  }

  /* ========================================================================
     6. Catalizador / Combinador de Ideas
     ======================================================================== */

  function pickDifferentIndex(length, current) {
    if (length <= 1) return 0;
    let next = Math.floor(Math.random() * length);
    if (next === current) next = (next + 1) % length;
    return next;
  }

  function renderCatalyst() {
    const audience = CATALYST_DATA.audience[catalystState.audienceIdx];
    const pain = CATALYST_DATA.pain[catalystState.painIdx];
    const formatObj = CATALYST_DATA.format[catalystState.formatIdx];

    document.getElementById('slot-audience').textContent = audience;
    document.getElementById('slot-pain').textContent = `Que ${pain}`;
    document.getElementById('slot-format').textContent = formatObj.label;

    document.getElementById('catalyst-pitch').textContent =
      `Crear un(a) ${formatObj.label.toLowerCase()} para ${audience.toLowerCase()} que ${pain}.`;

    for (const key of ['audience', 'pain', 'format']) {
      const locked = catalystState.locks[key];
      const card = document.querySelector(`.catalyst-card[data-slot="${key}"]`);
      const btn = document.querySelector(`.lock-btn[data-lock="${key}"]`);
      card?.classList.toggle('is-locked', locked);
      if (btn) {
        btn.setAttribute('aria-pressed', String(locked));
        const icon = btn.querySelector('.lock-icon');
        const text = btn.querySelector('.lock-text');
        if (icon) icon.textContent = locked ? '🔒' : '🔓';
        if (text) text.textContent = locked ? 'Bloqueado' : 'Bloquear';
      }
    }
  }

  function initCatalyst() {
    catalystState.audienceIdx = Math.floor(Math.random() * CATALYST_DATA.audience.length);
    catalystState.painIdx = Math.floor(Math.random() * CATALYST_DATA.pain.length);
    catalystState.formatIdx = Math.floor(Math.random() * CATALYST_DATA.format.length);
    renderCatalyst();

    document.querySelectorAll('.lock-btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        const key = btn.dataset.lock;
        if (!key) return;
        catalystState.locks[key] = !catalystState.locks[key];
        renderCatalyst();
      });
    });

    document.getElementById('btn-shuffle-catalyst')?.addEventListener('click', () => {
      const allLocked = Object.values(catalystState.locks).every(Boolean);
      if (allLocked) {
        showToast('Desbloquea al menos una tarjeta para mezclar nuevas combinaciones.');
        return;
      }
      if (!catalystState.locks.audience) {
        catalystState.audienceIdx = pickDifferentIndex(CATALYST_DATA.audience.length, catalystState.audienceIdx);
      }
      if (!catalystState.locks.pain) {
        catalystState.painIdx = pickDifferentIndex(CATALYST_DATA.pain.length, catalystState.painIdx);
      }
      if (!catalystState.locks.format) {
        catalystState.formatIdx = pickDifferentIndex(CATALYST_DATA.format.length, catalystState.formatIdx);
      }
      renderCatalyst();
      announce('Nueva combinación de idea generada.');
    });

    document.getElementById('btn-use-catalyst')?.addEventListener('click', () => {
      const audience = CATALYST_DATA.audience[catalystState.audienceIdx];
      const pain = CATALYST_DATA.pain[catalystState.painIdx];
      const formatObj = CATALYST_DATA.format[catalystState.formatIdx];

      openIdeaModal(null, {
        title: `${formatObj.value} para ${audience}`,
        audience,
        format: formatObj.value,
        problem: `Actualmente ${audience.toLowerCase()} ${pain}.`,
        solution: `Ofrecer un(a) ${formatObj.label.toLowerCase()} listo para usar que reduzca esta fricción desde el primer día.`,
        stage: 'borrador',
        impact: 7,
        confidence: 6,
        ease: 8
      });
    });
  }

  /* ========================================================================
     7. Gestor de Ideas: Listado, Filtros, Ordenamiento y Matriz ICE
     ======================================================================== */

  function getFilteredIdeas() {
    const query = (document.getElementById('search-ideas')?.value || '').trim().toLowerCase();
    const stageFilter = document.getElementById('filter-stage')?.value || 'all';
    const formatFilter = document.getElementById('filter-format')?.value || 'all';
    const sortBy = document.getElementById('sort-ideas')?.value || 'ice-desc';

    const filtered = state.ideas.filter((idea) => {
      if (stageFilter !== 'all' && idea.stage !== stageFilter) return false;
      if (formatFilter !== 'all' && idea.format !== formatFilter) return false;
      if (query) {
        const haystack = `${idea.title} ${idea.audience} ${idea.problem} ${idea.solution} ${idea.notes}`.toLowerCase();
        if (!haystack.includes(query)) return false;
      }
      return true;
    });

    filtered.sort((a, b) => {
      switch (sortBy) {
        case 'ease-desc':
          return b.ease - a.ease || calcIce(b) - calcIce(a);
        case 'impact-desc':
          return b.impact - a.impact || calcIce(b) - calcIce(a);
        case 'newest':
          return b.createdAt - a.createdAt;
        case 'title-asc':
          return a.title.localeCompare(b.title, 'es');
        case 'ice-desc':
        default:
          return calcIce(b) - calcIce(a);
      }
    });

    return filtered;
  }

  function renderIdeas() {
    const grid = document.getElementById('ideas-grid');
    const emptyState = document.getElementById('ideas-empty');
    const summaryEl = document.getElementById('ideas-count-summary');
    if (!grid || !emptyState || !summaryEl) return;

    const ideas = getFilteredIdeas();
    summaryEl.textContent =
      ideas.length === state.ideas.length
        ? `Mostrando ${ideas.length} ${ideas.length === 1 ? 'idea' : 'ideas'}.`
        : `Mostrando ${ideas.length} de ${state.ideas.length} ideas según los filtros activos.`;

    if (ideas.length === 0) {
      grid.innerHTML = '';
      emptyState.hidden = false;
      return;
    }

    emptyState.hidden = true;
    grid.innerHTML = ideas
      .map((idea) => {
        const ice = calcIce(idea);
        const stageInfo = STAGE_META[idea.stage] || STAGE_META.borrador;
        const valDone = countValidationDone(idea);
        const isHighIce = ice >= 7.5;

        return `
          <article class="idea-card" data-idea-id="${escapeHtml(idea.id)}">
            <div class="idea-card-top">
              <div class="badges-row">
                <span class="pill pill-stage-${escapeHtml(idea.stage)}">
                  <span aria-hidden="true">${stageInfo.icon}</span>
                  ${escapeHtml(stageInfo.label)}
                </span>
                <span class="pill pill-format">${escapeHtml(idea.format)}</span>
              </div>
              <span class="ice-badge ${isHighIce ? 'is-high' : ''}" aria-label="Puntaje ICE ${ice.toFixed(1)} de 10">
                ICE ${ice.toFixed(1)}
              </span>
            </div>

            <div>
              <h3 class="idea-title">${escapeHtml(idea.title)}</h3>
              <p class="idea-problem">${escapeHtml(idea.problem)}</p>
            </div>

            <dl class="idea-meta-list">
              <div class="idea-meta-row">
                <dt>Audiencia</dt>
                <dd>${escapeHtml(idea.audience)}</dd>
              </div>
              <div class="idea-meta-row">
                <dt>Ingresos</dt>
                <dd>${escapeHtml(idea.monetization)}</dd>
              </div>
              <div class="idea-meta-row">
                <dt>Validación</dt>
                <dd>${valDone}/${VALIDATION_STEPS.length} pasos</dd>
              </div>
            </dl>

            <div class="ice-mini-bars" aria-label="Desglose ICE: Impacto ${idea.impact}, Confianza ${idea.confidence}, Facilidad ${idea.ease}">
              <div class="ice-mini-item">
                <span class="ice-mini-label"><span>Imp</span><strong>${idea.impact}</strong></span>
                <span class="mini-track"><span class="mini-fill" style="--val: ${idea.impact};"></span></span>
              </div>
              <div class="ice-mini-item">
                <span class="ice-mini-label"><span>Conf</span><strong>${idea.confidence}</strong></span>
                <span class="mini-track"><span class="mini-fill" style="--val: ${idea.confidence};"></span></span>
              </div>
              <div class="ice-mini-item">
                <span class="ice-mini-label"><span>Fac</span><strong>${idea.ease}</strong></span>
                <span class="mini-track"><span class="mini-fill" style="--val: ${idea.ease};"></span></span>
              </div>
            </div>

            <div class="idea-card-actions">
              <button type="button" class="btn btn-secondary btn-sm btn-detail" data-action="detail" data-id="${escapeHtml(idea.id)}">
                Ver / Validar
              </button>
              <button type="button" class="btn btn-ghost btn-sm" data-action="edit" data-id="${escapeHtml(idea.id)}" aria-label="Editar ${escapeHtml(idea.title)}">
                Editar
              </button>
              <button type="button" class="btn btn-ghost btn-sm" data-action="duplicate" data-id="${escapeHtml(idea.id)}" aria-label="Duplicar ${escapeHtml(idea.title)}">
                Duplicar
              </button>
              <button type="button" class="btn btn-ghost btn-sm" data-action="delete" data-id="${escapeHtml(idea.id)}" aria-label="Eliminar ${escapeHtml(idea.title)}">
                Eliminar
              </button>
            </div>
          </article>
        `;
      })
      .join('');
  }

  function renderMatrix() {
    const pointsEl = document.getElementById('matrix-points');
    const tbody = document.getElementById('ranking-tbody');
    if (!pointsEl || !tbody) return;

    const sorted = [...state.ideas].sort((a, b) => calcIce(b) - calcIce(a));

    if (sorted.length === 0) {
      pointsEl.innerHTML = '';
      tbody.innerHTML = '<tr><td colspan="6">Aún no hay ideas registradas para priorizar.</td></tr>';
      return;
    }

    // Evitar solapamiento exacto si dos ideas comparten (ease, impact)
    const coordCounts = new Map();
    pointsEl.innerHTML = sorted
      .map((idea, index) => {
        const key = `${idea.ease}-${idea.impact}`;
        const dupIdx = coordCounts.get(key) || 0;
        coordCounts.set(key, dupIdx + 1);

        const offset = dupIdx * 3.2;
        const x = Math.min(96, Math.max(4, ((idea.ease - 1) / 9) * 100 + (dupIdx % 2 === 0 ? offset : -offset)));
        const y = Math.min(96, Math.max(4, ((idea.impact - 1) / 9) * 100 + (dupIdx > 0 ? offset * 0.6 : 0)));
        const quad = getQuadrant(idea);
        const ice = calcIce(idea).toFixed(1);

        return `
          <button
            type="button"
            class="matrix-dot ${quad.isQuickWin ? 'is-quick-win' : ''}"
            data-dot-id="${escapeHtml(idea.id)}"
            style="--x: ${x.toFixed(1)}%; --y: ${y.toFixed(1)}%; --size: ${idea.confidence};"
            aria-label="#${index + 1} ${escapeHtml(idea.title)}: Impacto ${idea.impact}, Facilidad ${idea.ease}, Confianza ${idea.confidence}, ICE ${ice}. Abrir detalle"
          >
            ${index + 1}
          </button>
        `;
      })
      .join('');

    tbody.innerHTML = sorted
      .map((idea, index) => {
        const ice = calcIce(idea).toFixed(1);
        const quad = getQuadrant(idea);
        return `
          <tr>
            <th scope="row">
              <button type="button" class="rank-link-btn" data-dot-id="${escapeHtml(idea.id)}">
                ${index + 1}. ${escapeHtml(idea.title)}
              </button>
            </th>
            <td>${idea.impact}</td>
            <td>${idea.confidence}</td>
            <td>${idea.ease}</td>
            <td><strong>${ice}</strong></td>
            <td>${escapeHtml(quad.label)}</td>
          </tr>
        `;
      })
      .join('');
  }

  function renderAll() {
    renderKpis();
    renderIdeas();
    renderMatrix();
  }

  /* ========================================================================
     8. Diálogos Modales Nativos (<dialog>) y Validación Accesible
     ======================================================================== */

  function initDialogLightDismissFallback() {
    if ('closedBy' in HTMLDialogElement.prototype) return;

    const isOutside = (event, dialog) => {
      const rect = dialog.getBoundingClientRect();
      return (
        event.clientX < rect.left ||
        event.clientX > rect.right ||
        event.clientY < rect.top ||
        event.clientY > rect.bottom
      );
    };

    document.querySelectorAll('dialog[closedby="any"]').forEach((dialog) => {
      let pressedOutside = false;
      dialog.addEventListener('pointerdown', (e) => {
        pressedOutside = isOutside(e, dialog);
      });
      dialog.addEventListener('pointerup', (e) => {
        if (pressedOutside && isOutside(e, dialog)) {
          dialog.close();
        }
      });
    });
  }

  function initAccessibleValidation(form) {
    if (!form) return;

    const supportsUserInvalid = CSS.supports('selector(:user-invalid)');
    const dirtyState = new WeakMap();
    const flagged = new WeakSet();

    const linkError = (el, shown) => {
      const errorId = el.dataset.error;
      if (!errorId) return;
      const ids = (el.getAttribute('aria-describedby') || '')
        .split(/\s+/)
        .filter((id) => id && id !== errorId);
      if (shown) ids.push(errorId);
      if (ids.length) el.setAttribute('aria-describedby', ids.join(' '));
      else el.removeAttribute('aria-describedby');
    };

    const syncField = (el, forceValidate = false) => {
      if (!el || !el.matches?.('input, select, textarea')) return;

      let invalid = false;
      if (supportsUserInvalid && !forceValidate) {
        invalid = el.matches(':user-invalid');
      } else {
        const isValid = el.validity.valid;
        invalid = !isValid;
        el.classList.toggle('user-invalid-fallback', invalid);
        el.classList.toggle('user-valid-fallback', isValid);
      }

      if (invalid) {
        el.setAttribute('aria-invalid', 'true');
        linkError(el, true);
        flagged.add(el);
      } else if (flagged.has(el) || el.getAttribute('aria-invalid') !== 'true') {
        el.classList.remove('user-invalid-fallback');
        el.setAttribute('aria-invalid', 'false');
        linkError(el, false);
        flagged.delete(el);
      }
    };

    const resetValidationUi = () => {
      form.querySelectorAll('input, select, textarea').forEach((el) => {
        dirtyState.delete(el);
        flagged.delete(el);
        el.classList.remove('user-invalid-fallback', 'user-valid-fallback');
        el.setAttribute('aria-invalid', 'false');
        linkError(el, false);
      });
    };

    resetValidationUi();

    form.addEventListener(
      'blur',
      (e) => {
        const el = e.target;
        if (!el.matches?.('input, select, textarea')) return;
        const st = dirtyState.get(el) || { interacted: false, blurred: false };
        st.blurred = true;
        dirtyState.set(el, st);
        if (supportsUserInvalid) {
          syncField(el);
        } else if (st.interacted) {
          syncField(el, true);
        }
      },
      true
    );

    form.addEventListener('input', (e) => {
      const el = e.target;
      if (!el.matches?.('input, select, textarea')) return;
      const st = dirtyState.get(el) || { interacted: false, blurred: false };
      st.interacted = true;
      dirtyState.set(el, st);
      if (supportsUserInvalid) {
        if (el.getAttribute('aria-invalid') === 'true') syncField(el);
      } else if (st.blurred) {
        syncField(el, true);
      }
    });

    form.addEventListener(
      'reset',
      () => {
        setTimeout(resetValidationUi);
      },
      true
    );

    return { syncField, resetValidationUi };
  }

  let validationController = null;

  function updateIcePreview() {
    const impact = Number(document.getElementById('idea-impact').value);
    const confidence = Number(document.getElementById('idea-confidence').value);
    const ease = Number(document.getElementById('idea-ease').value);

    document.getElementById('out-impact').textContent = String(impact);
    document.getElementById('out-confidence').textContent = String(confidence);
    document.getElementById('out-ease').textContent = String(ease);

    const score = (impact + confidence + ease) / 3;
    const badge = document.getElementById('ice-live-score');
    badge.textContent = score.toFixed(1);
    badge.classList.toggle('is-high', score >= 7.5);
  }

  function openIdeaModal(ideaId = null, prefill = null) {
    const dialog = document.getElementById('idea-dialog');
    const form = document.getElementById('idea-form');
    const titleEl = document.getElementById('idea-dialog-title');
    const submitBtn = document.getElementById('idea-submit-btn');

    form.reset();
    validationController?.resetValidationUi();

    const existing = ideaId ? state.ideas.find((i) => i.id === ideaId) : null;
    const data = existing || prefill || {};

    document.getElementById('idea-id').value = existing ? existing.id : '';
    document.getElementById('idea-title').value = data.title || '';
    document.getElementById('idea-audience').value = data.audience || '';
    document.getElementById('idea-format').value = data.format || 'Micro-SaaS';
    document.getElementById('idea-problem').value = data.problem || '';
    document.getElementById('idea-solution').value = data.solution || '';
    document.getElementById('idea-monetization').value = data.monetization || 'Pago único';
    document.getElementById('idea-stage').value = data.stage || 'borrador';
    document.getElementById('idea-impact').value = String(data.impact ?? 7);
    document.getElementById('idea-confidence').value = String(data.confidence ?? 7);
    document.getElementById('idea-ease').value = String(data.ease ?? 7);
    document.getElementById('idea-notes').value = data.notes || '';

    titleEl.textContent = existing ? 'Editar idea de producto digital' : 'Nueva idea de producto digital';
    submitBtn.textContent = existing ? 'Guardar cambios' : 'Guardar idea';
    updateIcePreview();

    dialog.showModal();
  }

  function openDetailModal(ideaId) {
    const idea = state.ideas.find((i) => i.id === ideaId);
    if (!idea) return;

    activeDetailId = idea.id;
    const dialog = document.getElementById('detail-dialog');
    const stageInfo = STAGE_META[idea.stage] || STAGE_META.borrador;
    const ice = calcIce(idea);
    const quad = getQuadrant(idea);

    document.getElementById('detail-dialog-title').textContent = idea.title;
    document.getElementById('detail-badges').innerHTML = `
      <span class="pill pill-stage-${escapeHtml(idea.stage)}">
        <span aria-hidden="true">${stageInfo.icon}</span> ${escapeHtml(stageInfo.label)}
      </span>
      <span class="pill pill-format">${escapeHtml(idea.format)}</span>
      <span class="ice-badge ${ice >= 7.5 ? 'is-high' : ''}">ICE ${ice.toFixed(1)} · ${escapeHtml(quad.label)}</span>
    `;

    const checklistHtml = VALIDATION_STEPS.map((step) => {
      const checked = idea.validation?.[step.id] ? 'checked' : '';
      return `
        <label class="check-row" for="detail-val-${step.id}">
          <input type="checkbox" id="detail-val-${step.id}" data-val-step="${step.id}" ${checked}>
          <span class="check-text">${escapeHtml(step.text)}</span>
        </label>
      `;
    }).join('');

    const stageOptions = Object.entries(STAGE_META)
      .map(
        ([key, meta]) =>
          `<option value="${key}" ${idea.stage === key ? 'selected' : ''}>${escapeHtml(meta.label)}</option>`
      )
      .join('');

    document.getElementById('detail-content').innerHTML = `
      <div class="detail-stage-bar">
        <label for="detail-stage-select">Etapa de madurez de esta idea:</label>
        <select id="detail-stage-select">${stageOptions}</select>
      </div>

      <div class="detail-grid">
        <div class="detail-box">
          <h2>Audiencia / Nicho</h2>
          <p>${escapeHtml(idea.audience)}</p>
        </div>
        <div class="detail-box">
          <h2>Monetización</h2>
          <p>${escapeHtml(idea.monetization)}</p>
        </div>
        <div class="detail-box">
          <h2>Desglose ICE</h2>
          <p>Impacto <strong>${idea.impact}</strong> · Confianza <strong>${idea.confidence}</strong> · Facilidad <strong>${idea.ease}</strong></p>
        </div>
      </div>

      <div class="detail-box">
        <h2>Problema que resuelve</h2>
        <p>${escapeHtml(idea.problem)}</p>
      </div>

      ${
        idea.solution
          ? `<div class="detail-box"><h2>Propuesta de valor / Solución</h2><p>${escapeHtml(idea.solution)}</p></div>`
          : ''
      }

      ${
        idea.notes
          ? `<div class="detail-box"><h2>Notas e hipótesis</h2><p>${escapeHtml(idea.notes)}</p></div>`
          : ''
      }

      <div>
        <h2 class="phase-checklist-title">Hoja de validación (${countValidationDone(idea)}/${VALIDATION_STEPS.length})</h2>
        <div class="checklist-group">${checklistHtml}</div>
      </div>
    `;

    if (!dialog.open) {
      dialog.showModal();
    }
  }

  function openConfirmDialog(title, message, okLabel, onConfirm) {
    const dialog = document.getElementById('confirm-dialog');
    document.getElementById('confirm-dialog-title').textContent = title;
    document.getElementById('confirm-dialog-message').textContent = message;
    document.getElementById('confirm-dialog-ok').textContent = okLabel;
    pendingConfirmAction = onConfirm;
    dialog.showModal();
  }

  /* ========================================================================
     9. Exportación / Importación (JSON y Markdown)
     ======================================================================== */

  function buildIdeaMarkdown(idea) {
    const ice = calcIce(idea).toFixed(1);
    const quad = getQuadrant(idea).label;
    const stageLabel = STAGE_META[idea.stage]?.label || idea.stage;
    const checks = VALIDATION_STEPS.map(
      (s) => `- [${idea.validation?.[s.id] ? 'x' : ' '}] ${s.text}`
    ).join('\n');

    return [
      `## ${idea.title}`,
      `- **Etapa:** ${stageLabel}`,
      `- **Formato digital:** ${idea.format}`,
      `- **Audiencia:** ${idea.audience}`,
      `- **Monetización:** ${idea.monetization}`,
      `- **Puntaje ICE:** ${ice} (${quad} — Impacto ${idea.impact}, Confianza ${idea.confidence}, Facilidad ${idea.ease})`,
      '',
      `### Problema`,
      idea.problem,
      '',
      idea.solution ? `### Propuesta de valor\n${idea.solution}\n` : '',
      idea.notes ? `### Notas\n${idea.notes}\n` : '',
      `### Checklist de validación`,
      checks
    ]
      .filter(Boolean)
      .join('\n');
  }

  function downloadFile(filename, content, mimeType) {
    const blob = new Blob([content], { type: mimeType });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    document.body.append(a);
    a.click();
    a.remove();
    URL.revokeObjectURL(url);
  }

  function initDataTransfer() {
    document.getElementById('btn-export-json')?.addEventListener('click', () => {
      const payload = {
        exportedAt: new Date().toISOString(),
        app: 'Ideario Digital',
        guideChecks: state.guideChecks,
        ideas: state.ideas
      };
      downloadFile('ideario-digital-respaldo.json', JSON.stringify(payload, null, 2), 'application/json');
      showToast('Respaldo JSON descargado.');
    });

    document.getElementById('btn-export-md')?.addEventListener('click', () => {
      if (state.ideas.length === 0) {
        showToast('Registra al menos una idea para exportar en Markdown.');
        return;
      }
      const sorted = [...state.ideas].sort((a, b) => calcIce(b) - calcIce(a));
      const md = [
        '# Portafolio de Ideas de Productos Digitales',
        `Generado desde **Ideario Digital** (${new Date().toLocaleDateString('es')})`,
        '',
        ...sorted.map((idea) => `${buildIdeaMarkdown(idea)}\n\n---`)
      ].join('\n');
      downloadFile('ideario-productos-digitales.md', md, 'text/markdown;charset=utf-8');
      showToast('Resumen Markdown descargado.');
    });

    document.getElementById('import-json-input')?.addEventListener('change', async (event) => {
      const file = event.target.files?.[0];
      event.target.value = '';
      if (!file) return;

      try {
        const text = await file.text();
        const parsed = JSON.parse(text);
        if (!parsed || !Array.isArray(parsed.ideas)) {
          throw new Error('Formato inválido');
        }
        state = {
          guideChecks: parsed.guideChecks && typeof parsed.guideChecks === 'object' ? parsed.guideChecks : {},
          ideas: parsed.ideas.map(normalizeIdea)
        };
        saveState();
        renderGuide();
        renderAll();
        showToast(`Se importaron ${state.ideas.length} ideas correctamente.`);
      } catch {
        showToast('El archivo JSON no tiene un formato válido de Ideario Digital.');
      }
    });
  }

  /* ========================================================================
     10. Centro de Publicación e Integración con ./scripts (Deploy)
     ======================================================================== */

  const DEPLOY_STORAGE_KEY = 'ideario-digital-deploy-v1';

  const DEPLOY_CHECKLIST_ITEMS = [
    { id: 'd1', text: 'Cuenta gratuita en GitHub creada y Git configurado (scripts/crear-cuenta-github.*).' },
    { id: 'd2', text: 'Repositorio público y vacío creado en github.com/new (sin README).' },
    { id: 'd3', text: 'Vista previa local de ./codigo probada en el navegador (deploy.* --preview).' },
    { id: 'd4', text: 'Proyecto subido con deploy.* --deploy y GitHub Pages activado.' }
  ];

  const GH_USER_RE = /^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,37}[a-zA-Z0-9])?$/;
  const GH_REPO_RE = /^[a-zA-Z0-9._-]{1,100}$/;

  let deployState = loadDeployState();
  let deployManifest = null;
  let currentCommands = { setup: '', preview: '', deploy: '', check: '' };

  function detectDefaultOs() {
    const platform = String(navigator.userAgentData?.platform || navigator.platform || navigator.userAgent || '').toLowerCase();
    if (platform.includes('win')) return 'powershell';
    return 'unix';
  }

  function loadDeployState() {
    const fallback = {
      githubUser: '',
      repoName: 'ideario-digital',
      port: 8000,
      commitMessage: '',
      os: detectDefaultOs(),
      checks: {}
    };
    try {
      const raw = localStorage.getItem(DEPLOY_STORAGE_KEY);
      if (!raw) return fallback;
      const parsed = JSON.parse(raw);
      return {
        githubUser: String(parsed.githubUser || '').trim(),
        repoName: String(parsed.repoName || 'ideario-digital').trim() || 'ideario-digital',
        port: clampPort(parsed.port),
        commitMessage: String(parsed.commitMessage || '').trim(),
        os: ['unix', 'powershell', 'cmd'].includes(parsed.os) ? parsed.os : fallback.os,
        checks: parsed.checks && typeof parsed.checks === 'object' ? { ...parsed.checks } : {}
      };
    } catch {
      return fallback;
    }
  }

  function saveDeployState() {
    try {
      localStorage.setItem(DEPLOY_STORAGE_KEY, JSON.stringify(deployState));
    } catch {
      /* Ignorar si el almacenamiento local no está disponible */
    }
  }

  function clampPort(value) {
    const num = Number(value);
    if (!Number.isFinite(num) || num < 1024 || num > 65535) return 8000;
    return Math.round(num);
  }

  function computePublicUrl(user, repo) {
    const cleanUser = (user || 'tu-usuario').trim().toLowerCase();
    const cleanRepo = (repo || 'ideario-digital').trim();
    if (cleanRepo.toLowerCase() === `${cleanUser}.github.io`) {
      return `https://${cleanUser}.github.io/`;
    }
    return `https://${cleanUser}.github.io/${cleanRepo}/`;
  }

  function quoteForShell(value, os) {
    const clean = String(value || '').replace(/[\r\n]+/g, ' ').trim();
    if (os === 'unix') {
      return `'${clean.replace(/'/g, `'\\''`)}'`;
    }
    if (os === 'powershell') {
      return `'${clean.replace(/'/g, `''`)}'`;
    }
    return `"${clean.replace(/"/g, '')}"`;
  }

  function buildScriptCommands(cfg) {
    const user = cfg.githubUser.trim() || 'tu-usuario';
    const repo = cfg.repoName.trim() || 'ideario-digital';
    const port = clampPort(cfg.port);
    const msg = cfg.commitMessage.trim();

    if (cfg.os === 'powershell') {
      const msgFlag = msg ? ` -Message ${quoteForShell(msg, 'powershell')}` : '';
      return {
        files: {
          setup: 'scripts\\crear-cuenta-github.ps1',
          preview: 'scripts\\deploy.ps1',
          deploy: 'scripts\\deploy.ps1',
          check: 'scripts\\deploy.ps1'
        },
        setup: `powershell -ExecutionPolicy Bypass -File .\\scripts\\crear-cuenta-github.ps1 -User ${user} -Repo ${repo}`,
        preview: `powershell -ExecutionPolicy Bypass -File .\\scripts\\deploy.ps1 -Action preview -Port ${port}`,
        deploy: `powershell -ExecutionPolicy Bypass -File .\\scripts\\deploy.ps1 -Action deploy -User ${user} -Repo ${repo}${msgFlag}`,
        check: `powershell -ExecutionPolicy Bypass -File .\\scripts\\deploy.ps1 -Action check`
      };
    }

    if (cfg.os === 'cmd') {
      const msgFlag = msg ? ` --message ${quoteForShell(msg, 'cmd')}` : '';
      return {
        files: {
          setup: 'scripts\\crear-cuenta-github.bat',
          preview: 'scripts\\deploy.bat',
          deploy: 'scripts\\deploy.bat',
          check: 'scripts\\deploy.bat'
        },
        setup: `scripts\\crear-cuenta-github.bat --user ${user} --repo ${repo}`,
        preview: `scripts\\deploy.bat --preview --port ${port}`,
        deploy: `scripts\\deploy.bat --deploy --user ${user} --repo ${repo}${msgFlag}`,
        check: `scripts\\deploy.bat --check`
      };
    }

    const msgFlag = msg ? ` --message ${quoteForShell(msg, 'unix')}` : '';
    return {
      files: {
        setup: 'scripts/crear-cuenta-github.sh',
        preview: 'scripts/deploy.sh',
        deploy: 'scripts/deploy.sh',
        check: 'scripts/deploy.sh'
      },
      setup: `./scripts/crear-cuenta-github.sh --user ${user} --repo ${repo}`,
      preview: `./scripts/deploy.sh --preview --port ${port}`,
      deploy: `./scripts/deploy.sh --deploy --user ${user} --repo ${repo}${msgFlag}`,
      check: `./scripts/deploy.sh --check`
    };
  }

  async function copyTextWithFallback(text, successMsg) {
    try {
      if (navigator.clipboard && window.isSecureContext) {
        await navigator.clipboard.writeText(text);
        showToast(successMsg);
        announce(successMsg);
        return true;
      }
    } catch {
      /* Continuar al respaldo */
    }
    try {
      const helper = document.createElement('textarea');
      helper.value = text;
      helper.setAttribute('readonly', '');
      helper.style.position = 'fixed';
      helper.style.opacity = '0';
      document.body.append(helper);
      helper.select();
      const copied = document.execCommand('copy');
      helper.remove();
      if (copied) {
        showToast(successMsg);
        announce(successMsg);
        return true;
      }
    } catch {
      /* Sin acceso al portapapeles */
    }
    showToast('No se pudo copiar automáticamente; selecciona y copia el texto manualmente.');
    return false;
  }

  function validateDeployInputs() {
    const userInput = document.getElementById('deploy-user');
    const repoInput = document.getElementById('deploy-repo');
    const userErr = document.getElementById('deploy-user-error');
    const repoErr = document.getElementById('deploy-repo-error');

    const userVal = deployState.githubUser.trim();
    const repoVal = deployState.repoName.trim();

    if (userInput && userErr) {
      if (userVal && !GH_USER_RE.test(userVal)) {
        userInput.setAttribute('aria-invalid', 'true');
        if (userVal.includes('@')) {
          userErr.textContent = '⚠ Ingresaste un correo electrónico. Escribe tu usuario de GitHub (el apodo en github.com/tu-usuario, sin @ ni dominio).';
        } else {
          userErr.textContent = '⚠ Usa solo letras, números y guiones simples (sin espacios, puntos ni @).';
        }
      } else {
        userInput.removeAttribute('aria-invalid');
        userErr.textContent = '';
      }
    }

    if (repoInput && repoErr) {
      if (!repoVal || !GH_REPO_RE.test(repoVal)) {
        repoInput.setAttribute('aria-invalid', 'true');
        repoErr.textContent = '⚠ Usa solo letras, números, puntos, guiones o guiones bajos.';
      } else {
        repoInput.removeAttribute('aria-invalid');
        repoErr.textContent = '';
      }
    }
  }

  function renderDeployBanner() {
    const badge = document.getElementById('deploy-env-badge');
    const summary = document.getElementById('deploy-status-summary');
    const actions = document.getElementById('deploy-status-links');
    if (!badge || !summary || !actions) return;

    const { protocol, hostname, port } = window.location;
    const isFile = protocol === 'file:';
    const isLocalhost = hostname === 'localhost' || hostname === '127.0.0.1' || hostname === '::1';
    const isGitHubPages = hostname.endsWith('.github.io');

    badge.className = 'deploy-pill';
    let envDescription = '';

    if (isGitHubPages) {
      badge.classList.add('is-live');
      badge.textContent = 'En vivo en GitHub Pages';
      envDescription = `Publicado y accesible en <strong>${escapeHtml(window.location.origin + window.location.pathname)}</strong>.`;
    } else if (isLocalhost) {
      badge.classList.add('is-preview');
      badge.textContent = `Vista previa local (:${escapeHtml(port || '80')})`;
      envDescription = 'Sirviendo <code>./codigo</code> en servidor local. Listo para probar antes de subir con <code>./scripts/deploy.*</code>.';
    } else if (isFile) {
      badge.classList.add('is-local');
      badge.textContent = 'Archivo local (file://)';
      envDescription = 'Abierto directamente desde disco. Ejecuta el Paso 1 (<code>--preview</code>) o Paso 2 (<code>--deploy</code>) para publicar.';
    } else {
      badge.classList.add('is-live');
      badge.textContent = 'Publicado en web';
      envDescription = `Ejecutándose en <strong>${escapeHtml(window.location.origin)}</strong>.`;
    }

    const manifestUserValid = Boolean(
      deployManifest?.githubUser && GH_USER_RE.test(String(deployManifest.githubUser).trim())
    );
    const extraParts = [];
    if (deployManifest && deployManifest.status === 'deployed' && deployManifest.publicUrl && manifestUserValid) {
      let formattedDate = '';
      if (deployManifest.lastDeployAt) {
        try {
          formattedDate = new Intl.DateTimeFormat('es', {
            dateStyle: 'medium',
            timeStyle: 'short'
          }).format(new Date(deployManifest.lastDeployAt));
        } catch {
          formattedDate = deployManifest.lastDeployAt;
        }
      }
      extraParts.push(
        `Último deploy registrado: <strong>${escapeHtml(deployManifest.githubUser)}/${escapeHtml(deployManifest.repoName)}</strong>${formattedDate ? ` (${escapeHtml(formattedDate)})` : ''}.`
      );
    } else if (deployManifest && deployManifest.status === 'configured' && manifestUserValid) {
      extraParts.push(
        `Cuenta preparada desde script: <strong>${escapeHtml(deployManifest.githubUser)}/${escapeHtml(deployManifest.repoName)}</strong>. Falta ejecutar <code>--deploy</code>.`
      );
    }

    summary.innerHTML = [envDescription, ...extraParts].join(' ');

    const linkButtons = [];
    if (deployManifest?.publicUrl && manifestUserValid) {
      linkButtons.push(
        `<a class="btn btn-primary btn-sm" href="${escapeHtml(deployManifest.publicUrl)}" target="_blank" rel="noopener noreferrer">Abrir sitio publicado</a>`
      );
    }
    if (deployManifest?.repoUrl && deployManifest.repoUrl.startsWith('http') && manifestUserValid) {
      linkButtons.push(
        `<a class="btn btn-ghost btn-sm" href="${escapeHtml(deployManifest.repoUrl)}" target="_blank" rel="noopener noreferrer">Ver repositorio</a>`
      );
    }
    actions.innerHTML = linkButtons.join('');
  }

  function renderDeployChecklist() {
    const container = document.getElementById('deploy-checklist');
    const counter = document.getElementById('deploy-checklist-counter');
    if (!container) return;

    const done = DEPLOY_CHECKLIST_ITEMS.filter((item) => Boolean(deployState.checks[item.id])).length;
    if (counter) counter.textContent = `${done}/${DEPLOY_CHECKLIST_ITEMS.length}`;

    container.innerHTML = DEPLOY_CHECKLIST_ITEMS.map((item) => {
      const checked = deployState.checks[item.id] ? 'checked' : '';
      return `
        <label class="check-row" for="deploy-check-${escapeHtml(item.id)}">
          <input type="checkbox" id="deploy-check-${escapeHtml(item.id)}" data-deploy-check="${escapeHtml(item.id)}" ${checked}>
          <span class="check-text">${escapeHtml(item.text)}</span>
        </label>
      `;
    }).join('');
  }

  function renderDeploySection() {
    validateDeployInputs();

    const publicUrl = computePublicUrl(deployState.githubUser, deployState.repoName);
    const hasRealUser = Boolean(deployState.githubUser.trim() && GH_USER_RE.test(deployState.githubUser.trim()));
    const cleanRepo = deployState.repoName.trim() || 'ideario-digital';

    const previewEl = document.getElementById('deploy-public-url-preview');
    if (previewEl) previewEl.textContent = publicUrl;

    const pagesLink = document.getElementById('link-github-pages-settings');
    if (pagesLink) {
      pagesLink.href = hasRealUser
        ? `https://github.com/${encodeURIComponent(deployState.githubUser.trim())}/${encodeURIComponent(cleanRepo)}/settings/pages`
        : 'https://github.com/new';
    }

    const tabs = document.querySelectorAll('.os-tab[data-os]');
    const panel = document.getElementById('panel-os-commands');
    tabs.forEach((tab) => {
      const selected = tab.dataset.os === deployState.os;
      tab.setAttribute('aria-selected', String(selected));
      tab.tabIndex = selected ? 0 : -1;
      if (selected && panel) {
        panel.setAttribute('aria-labelledby', tab.id);
      }
    });

    const built = buildScriptCommands(deployState);
    currentCommands = built;

    ['setup', 'preview', 'deploy', 'check'].forEach((key) => {
      const codeEl = document.getElementById(`cmd-code-${key}`);
      const fileEl = document.getElementById(`cmd-file-${key}`);
      if (codeEl) codeEl.textContent = built[key];
      if (fileEl) fileEl.textContent = built.files[key];
    });

    renderDeployBanner();
    renderDeployChecklist();
  }

  async function syncDeployManifest(showFeedback = false) {
    const { hostname, pathname } = window.location;

    // Inferir usuario/repo si ya corre en GitHub Pages
    if (hostname.endsWith('.github.io')) {
      const inferredUser = hostname.replace(/\.github\.io$/i, '');
      const segments = pathname.split('/').filter(Boolean);
      const inferredRepo = segments.length > 0 && segments[0] !== 'codigo' ? segments[0] : `${inferredUser}.github.io`;
      if (!deployState.githubUser && inferredUser) {
        deployState.githubUser = inferredUser;
        deployState.repoName = inferredRepo;
      }
      if (deployState.checks.d4 === undefined) {
        deployState.checks.d4 = true;
      }
    } else if (hostname === 'localhost' || hostname === '127.0.0.1') {
      if (deployState.checks.d3 === undefined) {
        deployState.checks.d3 = true;
      }
    }

    if (window.location.protocol !== 'file:') {
      try {
        const response = await fetch('./deploy-status.json', { cache: 'no-store' });
        if (response.ok) {
          const data = await response.json();
          if (data && typeof data === 'object') {
            deployManifest = data;
            if (data.githubUser && !deployState.githubUser) {
              deployState.githubUser = String(data.githubUser).trim();
            }
            if (data.repoName && (!deployState.repoName || deployState.repoName === 'ideario-digital')) {
              deployState.repoName = String(data.repoName).trim();
            }
            if (data.port) {
              deployState.port = clampPort(data.port);
            }
            if (data.status === 'configured' || data.status === 'deployed') {
              if (deployState.checks.d1 === undefined) deployState.checks.d1 = true;
            }
            if (data.status === 'deployed') {
              if (deployState.checks.d2 === undefined) deployState.checks.d2 = true;
              if (deployState.checks.d4 === undefined) deployState.checks.d4 = true;
            }
            hydrateDeployFormInputs();
            saveDeployState();
            if (showFeedback) {
              showToast('Estado sincronizado desde codigo/deploy-status.json.');
            }
          }
        }
      } catch {
        if (showFeedback) {
          showToast('No se pudo leer deploy-status.json (abre la app con --preview o en GitHub Pages).');
        }
      }
    } else if (showFeedback) {
      showToast('En modo file://, ejecuta el Paso 1 (--preview) para sincronizar deploy-status.json en vivo.');
    }

    renderDeploySection();
  }

  function hydrateDeployFormInputs() {
    const userInput = document.getElementById('deploy-user');
    const repoInput = document.getElementById('deploy-repo');
    const portInput = document.getElementById('deploy-port');
    const msgInput = document.getElementById('deploy-message');

    if (userInput) userInput.value = deployState.githubUser;
    if (repoInput) repoInput.value = deployState.repoName;
    if (portInput) portInput.value = String(deployState.port);
    if (msgInput) msgInput.value = deployState.commitMessage;
  }

  function initDeployCenter() {
    if (!document.getElementById('publicar')) return;

    hydrateDeployFormInputs();
    renderDeploySection();

    const form = document.getElementById('deploy-config-form');
    form?.addEventListener('input', () => {
      deployState.githubUser = String(document.getElementById('deploy-user')?.value || '').trim();
      deployState.repoName = String(document.getElementById('deploy-repo')?.value || '').trim() || 'ideario-digital';
      deployState.port = clampPort(document.getElementById('deploy-port')?.value);
      deployState.commitMessage = String(document.getElementById('deploy-message')?.value || '').trim();
      saveDeployState();
      renderDeploySection();
    });

    // Tabs de sistema operativo con soporte completo de teclado
    const tabList = document.querySelector('.os-tabs[role="tablist"]');
    const tabs = Array.from(document.querySelectorAll('.os-tab[data-os]'));

    tabList?.addEventListener('click', (event) => {
      const tab = event.target.closest('.os-tab[data-os]');
      if (!tab) return;
      deployState.os = tab.dataset.os;
      saveDeployState();
      renderDeploySection();
    });

    tabList?.addEventListener('keydown', (event) => {
      const currentIdx = tabs.indexOf(document.activeElement);
      if (currentIdx === -1) return;
      let nextIdx = -1;
      if (event.key === 'ArrowRight') nextIdx = (currentIdx + 1) % tabs.length;
      else if (event.key === 'ArrowLeft') nextIdx = (currentIdx - 1 + tabs.length) % tabs.length;
      else if (event.key === 'Home') nextIdx = 0;
      else if (event.key === 'End') nextIdx = tabs.length - 1;

      if (nextIdx !== -1) {
        event.preventDefault();
        const nextTab = tabs[nextIdx];
        deployState.os = nextTab.dataset.os;
        saveDeployState();
        renderDeploySection();
        nextTab.focus();
      }
    });

    // Copiar comandos generados
    document.getElementById('panel-os-commands')?.addEventListener('click', (event) => {
      const btn = event.target.closest('[data-copy-cmd]');
      if (!btn) return;
      const key = btn.dataset.copyCmd;
      const commandText = currentCommands[key];
      if (!commandText) return;
      copyTextWithFallback(commandText, 'Comando copiado al portapapeles.');
    });

    // Copiar URL pública
    document.getElementById('btn-copy-public-url')?.addEventListener('click', () => {
      const url = computePublicUrl(deployState.githubUser, deployState.repoName);
      copyTextWithFallback(url, 'URL pública copiada al portapapeles.');
    });

    // Descargar deploy-config.json para que ./scripts/deploy.* lo lea automáticamente
    document.getElementById('btn-download-deploy-config')?.addEventListener('click', () => {
      const payload = {
        projectName: 'Ideario Digital',
        webDir: 'codigo',
        githubUser: deployState.githubUser.trim(),
        repoName: deployState.repoName.trim() || 'ideario-digital',
        port: clampPort(deployState.port),
        commitMessage: deployState.commitMessage.trim() || 'Publicar Ideario Digital en GitHub Pages',
        generatedAt: new Date().toISOString()
      };
      downloadFile('deploy-config.json', `${JSON.stringify(payload, null, 2)}\n`, 'application/json');
      showToast('deploy-config.json descargado. Guárdalo en la raíz del proyecto para que ./scripts lo cargue automáticamente.');
    });

    // Sincronizar estado manualmente
    document.getElementById('btn-refresh-deploy-status')?.addEventListener('click', () => {
      syncDeployManifest(true);
    });

    // Checklist previo al deploy
    document.getElementById('deploy-checklist')?.addEventListener('change', (event) => {
      const input = event.target;
      if (!(input instanceof HTMLInputElement) || !input.dataset.deployCheck) return;
      deployState.checks[input.dataset.deployCheck] = input.checked;
      saveDeployState();
      renderDeployChecklist();
    });

    // Lectura inicial de ./deploy-status.json
    syncDeployManifest(false);
  }

  /* ========================================================================
     11. Eventos principales e inicialización
     ======================================================================== */

  function initEvents() {
    // Botones de crear nueva idea
    ['btn-new-idea-header', 'btn-new-idea-hero', 'btn-new-idea-section'].forEach((id) => {
      document.getElementById(id)?.addEventListener('click', () => openIdeaModal());
    });

    // Cerrar diálogos con botón [data-close-dialog]
    document.querySelectorAll('[data-close-dialog]').forEach((btn) => {
      btn.addEventListener('click', () => {
        btn.closest('dialog')?.close();
      });
    });

    // Sliders ICE en vivo
    ['idea-impact', 'idea-confidence', 'idea-ease'].forEach((id) => {
      document.getElementById(id)?.addEventListener('input', updateIcePreview);
    });

    // Envío del formulario de idea
    const ideaForm = document.getElementById('idea-form');
    validationController = initAccessibleValidation(ideaForm);

    ideaForm?.addEventListener('submit', (event) => {
      event.preventDefault();

      const requiredFields = Array.from(ideaForm.querySelectorAll('input[required], textarea[required]'));
      let firstInvalid = null;

      for (const field of requiredFields) {
        field.value = field.value.trim();
        if (!field.validity.valid) {
          validationController?.syncField(field, true);
          if (!firstInvalid) firstInvalid = field;
        }
      }

      if (firstInvalid) {
        firstInvalid.focus();
        announce('Revisa los campos obligatorios marcados con error antes de guardar.');
        return;
      }

      const formData = new FormData(ideaForm);
      const id = String(formData.get('id') || '').trim();

      if (id) {
        const idx = state.ideas.findIndex((i) => i.id === id);
        if (idx !== -1) {
          state.ideas[idx] = normalizeIdea({
            ...state.ideas[idx],
            title: formData.get('title'),
            audience: formData.get('audience'),
            format: formData.get('format'),
            problem: formData.get('problem'),
            solution: formData.get('solution'),
            monetization: formData.get('monetization'),
            stage: formData.get('stage'),
            impact: formData.get('impact'),
            confidence: formData.get('confidence'),
            ease: formData.get('ease'),
            notes: formData.get('notes')
          });
          showToast('Idea actualizada correctamente.');
        }
      } else {
        const created = normalizeIdea({
          title: formData.get('title'),
          audience: formData.get('audience'),
          format: formData.get('format'),
          problem: formData.get('problem'),
          solution: formData.get('solution'),
          monetization: formData.get('monetization'),
          stage: formData.get('stage'),
          impact: formData.get('impact'),
          confidence: formData.get('confidence'),
          ease: formData.get('ease'),
          notes: formData.get('notes'),
          createdAt: Date.now()
        });
        state.ideas.unshift(created);
        showToast('Nueva idea registrada en tu portafolio.');
      }

      saveState();
      renderAll();
      document.getElementById('idea-dialog')?.close();
    });

    // Filtros y búsqueda
    ['search-ideas', 'filter-stage', 'filter-format', 'sort-ideas'].forEach((id) => {
      document.getElementById(id)?.addEventListener('input', renderIdeas);
      document.getElementById(id)?.addEventListener('change', renderIdeas);
    });

    document.getElementById('btn-clear-filters')?.addEventListener('click', () => {
      document.getElementById('search-ideas').value = '';
      document.getElementById('filter-stage').value = 'all';
      document.getElementById('filter-format').value = 'all';
      document.getElementById('sort-ideas').value = 'ice-desc';
      renderIdeas();
    });

    document.getElementById('btn-load-samples')?.addEventListener('click', () => {
      const existingIds = new Set(state.ideas.map((i) => i.id));
      let added = 0;
      for (const sample of DEFAULT_IDEAS) {
        if (!existingIds.has(sample.id)) {
          state.ideas.push(normalizeIdea(sample));
          added++;
        }
      }
      if (added === 0) {
        showToast('Las ideas de ejemplo ya están presentes en tu lista.');
        return;
      }
      saveState();
      renderAll();
      showToast(`Se restauraron ${added} ideas de ejemplo.`);
    });

    // Acciones en tarjetas de ideas
    document.getElementById('ideas-grid')?.addEventListener('click', (event) => {
      const btn = event.target.closest('[data-action]');
      if (!btn) return;
      const { action, id } = btn.dataset;
      const idea = state.ideas.find((i) => i.id === id);
      if (!idea) return;

      if (action === 'detail') {
        openDetailModal(id);
      } else if (action === 'edit') {
        openIdeaModal(id);
      } else if (action === 'duplicate') {
        const copy = normalizeIdea({
          ...idea,
          id: '',
          title: `${idea.title} (copia)`,
          createdAt: Date.now()
        });
        state.ideas.unshift(copy);
        saveState();
        renderAll();
        showToast('Idea duplicada.');
      } else if (action === 'delete') {
        openConfirmDialog(
          '¿Eliminar esta idea?',
          `Se eliminará «${idea.title}» de tu portafolio local. Esta acción no se puede deshacer.`,
          'Eliminar idea',
          () => {
            state.ideas = state.ideas.filter((i) => i.id !== id);
            saveState();
            renderAll();
            showToast('Idea eliminada.');
          }
        );
      }
    });

    // Clic en puntos o enlaces de la Matriz ICE
    document.getElementById('matriz')?.addEventListener('click', (event) => {
      const trigger = event.target.closest('[data-dot-id]');
      if (!trigger) return;
      openDetailModal(trigger.dataset.dotId);
    });

    // Interacciones dentro del modal de detalle (etapa y checklist de validación)
    const detailContent = document.getElementById('detail-content');
    detailContent?.addEventListener('change', (event) => {
      const idea = state.ideas.find((i) => i.id === activeDetailId);
      if (!idea) return;

      if (event.target.id === 'detail-stage-select') {
        idea.stage = event.target.value;
        saveState();
        renderAll();
        openDetailModal(idea.id);
        showToast(`Etapa actualizada a «${STAGE_META[idea.stage].label}».`);
      } else if (event.target.dataset.valStep) {
        const stepId = event.target.dataset.valStep;
        idea.validation = { ...idea.validation, [stepId]: event.target.checked };
        saveState();
        renderAll();
        const titleEl = detailContent.querySelector('.phase-checklist-title');
        if (titleEl) {
          titleEl.textContent = `Hoja de validación (${countValidationDone(idea)}/${VALIDATION_STEPS.length})`;
        }
      }
    });

    document.getElementById('detail-edit-btn')?.addEventListener('click', () => {
      const idToEdit = activeDetailId;
      document.getElementById('detail-dialog')?.close();
      if (idToEdit) openIdeaModal(idToEdit);
    });

    document.getElementById('detail-copy-md')?.addEventListener('click', async () => {
      const idea = state.ideas.find((i) => i.id === activeDetailId);
      if (!idea) return;
      const md = buildIdeaMarkdown(idea);
      try {
        await navigator.clipboard.writeText(md);
        showToast('Ficha Markdown copiada al portapapeles.');
      } catch {
        downloadFile(`${idea.title.toLowerCase().replace(/[^a-z0-9]+/gi, '-')}.md`, md, 'text/markdown;charset=utf-8');
        showToast('Ficha Markdown descargada.');
      }
    });

    // Confirmación modal: leer returnValue y limpiarlo siempre
    const confirmDialog = document.getElementById('confirm-dialog');
    confirmDialog?.addEventListener('close', () => {
      const choice = confirmDialog.returnValue;
      confirmDialog.returnValue = '';
      if (choice === 'confirm' && typeof pendingConfirmAction === 'function') {
        pendingConfirmAction();
      }
      pendingConfirmAction = null;
    });
  }

  /* ========================================================================
     Arranque
     ======================================================================== */

  document.addEventListener('DOMContentLoaded', () => {
    initThemeToggle();
    initDialogLightDismissFallback();
    renderGuide();
    initGuideEvents();
    initCatalyst();
    initDataTransfer();
    initDeployCenter();
    initEvents();
    renderAll();
  });
})();
