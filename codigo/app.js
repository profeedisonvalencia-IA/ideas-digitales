'use strict';

const STORAGE_KEY = 'ideario-simple-v1';

const form = document.getElementById('idea-form');
const input = document.getElementById('idea-input');
const errorEl = document.getElementById('idea-error');
const listEl = document.getElementById('idea-list');
const countEl = document.getElementById('idea-count');
const emptyEl = document.getElementById('empty-state');

const defaultIdeas = [
  { id: 1, text: 'Mini guía en PDF para crear tu primera web', done: false },
  { id: 2, text: 'Plantilla de finanzas personales en hoja de cálculo', done: true }
];

let ideas = loadIdeas();

function loadIdeas() {
  try {
    const saved = localStorage.getItem(STORAGE_KEY);
    return saved ? JSON.parse(saved) : [...defaultIdeas];
  } catch {
    return [...defaultIdeas];
  }
}

function saveIdeas() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(ideas));
  } catch {
    // Ignorar si el almacenamiento local no está disponible
  }
}

function showError(message) {
  errorEl.textContent = message;
  errorEl.hidden = false;
  input.setAttribute('aria-invalid', 'true');
}

function clearError() {
  errorEl.textContent = '';
  errorEl.hidden = true;
  input.removeAttribute('aria-invalid');
}

function renderIdeas() {
  listEl.textContent = '';

  const total = ideas.length;
  countEl.textContent = total === 1 ? '1 idea' : `${total} ideas`;
  emptyEl.hidden = total > 0;

  for (const idea of ideas) {
    const li = document.createElement('li');
    li.className = idea.done ? 'idea-item is-done' : 'idea-item';

    const checkWrap = document.createElement('div');
    checkWrap.className = 'idea-check';

    const checkbox = document.createElement('input');
    checkbox.type = 'checkbox';
    checkbox.id = `idea-${idea.id}`;
    checkbox.checked = idea.done;
    checkbox.addEventListener('change', () => {
      idea.done = checkbox.checked;
      saveIdeas();
      renderIdeas();
    });

    const label = document.createElement('label');
    label.htmlFor = checkbox.id;
    label.textContent = idea.text;

    const deleteBtn = document.createElement('button');
    deleteBtn.type = 'button';
    deleteBtn.className = 'btn-delete';
    deleteBtn.textContent = 'Eliminar';
    deleteBtn.setAttribute('aria-label', `Eliminar idea: ${idea.text}`);
    deleteBtn.addEventListener('click', () => {
      ideas = ideas.filter((item) => item.id !== idea.id);
      saveIdeas();
      renderIdeas();
    });

    checkWrap.append(checkbox, label);
    li.append(checkWrap, deleteBtn);
    listEl.append(li);
  }
}

input.addEventListener('input', () => {
  if (input.value.trim().length >= 3) {
    clearError();
  }
});

form.addEventListener('submit', (event) => {
  event.preventDefault();
  const text = input.value.trim();

  if (text.length < 3) {
    showError('Escribe una idea de al menos 3 caracteres.');
    input.focus();
    return;
  }

  ideas.unshift({ id: Date.now(), text, done: false });
  saveIdeas();
  renderIdeas();
  clearError();
  form.reset();
  input.focus();
});

renderIdeas();
