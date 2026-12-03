const STORAGE_KEY = "sauron_kanban_tasks_v1";

const PRIORITY_LABELS = {
  low: "Baixa",
  medium: "Média",
  high: "Alta",
};

const DEFAULT_TASKS = [
  {
    id: crypto.randomUUID(),
    title: "Configurar chave de API (Gemini / Claude)",
    description: "Conectar sua API Key no Painel de Controle do Sauron.",
    priority: "high",
    status: "todo",
  },
  {
    id: crypto.randomUUID(),
    title: "Testar Player de Música e Modo Amigo",
    description: "Validar capas do Spotify e lembretes de água no notch.",
    priority: "medium",
    status: "doing",
  },
  {
    id: crypto.randomUUID(),
    title: "Criar Notch estilo macOS",
    description: "Layout com barra superior, sparkline e temas dinâmicos.",
    priority: "low",
    status: "done",
  },
];

let tasks = loadTasks();
let draggedId = null;

const totalCounter = document.getElementById("total-counter");
const modalBackdrop = document.getElementById("modal-backdrop");
const modalTitle = document.getElementById("modal-title");
const taskForm = document.getElementById("task-form");
const inputId = document.getElementById("task-id");
const inputTitle = document.getElementById("task-title");
const inputDesc = document.getElementById("task-desc");
const inputPriority = document.getElementById("task-priority");
const inputStatus = document.getElementById("task-status");

function loadTasks() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw);
      if (Array.isArray(parsed)) return parsed;
    }
  } catch (_) {}
  return DEFAULT_TASKS;
}

function saveTasks() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(tasks));
}

function escapeHtml(str) {
  return String(str)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

function renderBoard() {
  const statuses = ["todo", "doing", "done"];
  totalCounter.textContent = `${tasks.length} ${tasks.length === 1 ? "tarefa" : "tarefas"}`;

  for (const status of statuses) {
    const listEl = document.querySelector(`[data-list="${status}"]`);
    const countEl = document.querySelector(`[data-count="${status}"]`);
    const colTasks = tasks.filter((t) => t.status === status);

    countEl.textContent = String(colTasks.length);
    listEl.innerHTML = "";

    if (colTasks.length === 0) {
      const empty = document.createElement("div");
      empty.className = "empty-hint";
      empty.textContent = "Arraste tarefas para cá";
      listEl.appendChild(empty);
      continue;
    }

    for (const task of colTasks) {
      const card = document.createElement("article");
      card.className = "task-card";
      card.draggable = true;
      card.dataset.id = task.id;

      card.innerHTML = `
        <div class="task-top">
          <span class="priority-badge priority-${task.priority}">${PRIORITY_LABELS[task.priority] || "Média"}</span>
          <div class="card-actions">
            <button type="button" class="icon-action edit" title="Editar tarefa" aria-label="Editar">✎</button>
            <button type="button" class="icon-action delete" title="Excluir tarefa" aria-label="Excluir">✕</button>
          </div>
        </div>
        <div class="task-title">${escapeHtml(task.title)}</div>
        ${task.description ? `<p class="task-desc">${escapeHtml(task.description)}</p>` : ""}
      `;

      card.querySelector(".edit").addEventListener("click", () => openModal(task));
      card.querySelector(".delete").addEventListener("click", () => {
        tasks = tasks.filter((t) => t.id !== task.id);
        saveTasks();
        renderBoard();
      });

      card.addEventListener("dragstart", (e) => {
        draggedId = task.id;
        card.classList.add("dragging");
        e.dataTransfer.effectAllowed = "move";
        e.dataTransfer.setData("text/plain", task.id);
      });

      card.addEventListener("dragend", () => {
        draggedId = null;
        card.classList.remove("dragging");
        document.querySelectorAll(".column").forEach((c) => c.classList.remove("drag-over"));
      });

      listEl.appendChild(card);
    }
  }
}

function getInsertIndex(listEl, clientY) {
  const cards = [...listEl.querySelectorAll(".task-card:not(.dragging)")];
  for (let i = 0; i < cards.length; i++) {
    const rect = cards[i].getBoundingClientRect();
    const midY = rect.top + rect.height / 2;
    if (clientY < midY) {
      return cards[i].dataset.id;
    }
  }
  return null;
}

function setupDragAndDrop() {
  document.querySelectorAll(".column").forEach((col) => {
    const status = col.dataset.status;
    const listEl = col.querySelector(".task-list");

    col.addEventListener("dragover", (e) => {
      e.preventDefault();
      e.dataTransfer.dropEffect = "move";
      col.classList.add("drag-over");
    });

    col.addEventListener("dragleave", (e) => {
      if (!col.contains(e.relatedTarget)) {
        col.classList.remove("drag-over");
      }
    });

    col.addEventListener("drop", (e) => {
      e.preventDefault();
      col.classList.remove("drag-over");
      const id = draggedId || e.dataTransfer.getData("text/plain");
      if (!id) return;

      const idx = tasks.findIndex((t) => t.id === id);
      if (idx === -1) return;

      const [moved] = tasks.splice(idx, 1);
      moved.status = status;

      const beforeId = getInsertIndex(listEl, e.clientY);
      if (beforeId) {
        const targetIdx = tasks.findIndex((t) => t.id === beforeId);
        tasks.splice(targetIdx === -1 ? tasks.length : targetIdx, 0, moved);
      } else {
        tasks.push(moved);
      }

      saveTasks();
      renderBoard();
    });
  });
}

function openModal(task = null) {
  if (task) {
    modalTitle.textContent = "Editar Tarefa";
    inputId.value = task.id;
    inputTitle.value = task.title;
    inputDesc.value = task.description || "";
    inputPriority.value = task.priority;
    inputStatus.value = task.status;
  } else {
    modalTitle.textContent = "Nova Tarefa";
    inputId.value = "";
    inputTitle.value = "";
    inputDesc.value = "";
    inputPriority.value = "medium";
    inputStatus.value = "todo";
  }
  modalBackdrop.classList.remove("hidden");
  setTimeout(() => inputTitle.focus(), 30);
}

function closeModal() {
  modalBackdrop.classList.add("hidden");
}

document.getElementById("btn-new-task").addEventListener("click", () => openModal());
document.getElementById("btn-cancel").addEventListener("click", closeModal);
modalBackdrop.addEventListener("click", (e) => {
  if (e.target === modalBackdrop) closeModal();
});
window.addEventListener("keydown", (e) => {
  if (e.key === "Escape" && !modalBackdrop.classList.contains("hidden")) closeModal();
});

taskForm.addEventListener("submit", (e) => {
  e.preventDefault();
  const title = inputTitle.value.trim();
  if (!title) return;

  const existingId = inputId.value;
  if (existingId) {
    const task = tasks.find((t) => t.id === existingId);
    if (task) {
      task.title = title;
      task.description = inputDesc.value.trim();
      task.priority = inputPriority.value;
      task.status = inputStatus.value;
    }
  } else {
    tasks.unshift({
      id: crypto.randomUUID(),
      title,
      description: inputDesc.value.trim(),
      priority: inputPriority.value,
      status: inputStatus.value,
    });
  }

  saveTasks();
  renderBoard();
  closeModal();
});

setupDragAndDrop();
renderBoard();
