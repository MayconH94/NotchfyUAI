# Sauron Notch (NotchfyUAI)

![.NET 8](https://img.shields.io/badge/.NET%208-WPF%20DirectX-512BD4?style=flat-square&logo=dotnet)
![Windows 11](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?style=flat-square&logo=windows)
![Vite](https://img.shields.io/badge/Vite-6.x-646CFF?style=flat-square&logo=vite&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-ES%20Modules-F7DF1E?style=flat-square&logo=javascript&logoColor=black)

Um ecossistema leve e fluido de **Ilha Dinâmica / Notch interativo estilo macOS para Windows** com assistente virtual (**Sauron**), painel de monitoramento em tempo real e um **Gerenciador de Tarefas Kanban (Web)** integrado.

---

## Funcionalidades Implementadas

### 1. Ilha Dinâmica Desktop (`.NET 8 WPF`)
- **Visual macOS Notchy**: modo **Clássico** (colado no topo com curvas côncavas) ou **Flutuante**, com rosto de robô animado, largura/altura ajustáveis e 6 temas (**Padrão**, **Preto & Amarelo ⚡**, **Sauron 🔥**, **Neo Verde 🟢**, **Natalino 🎄**, **Cyber Neon**).
- **Dashboard Bento**:
  - **Tempo de Tela** com gráfico dos últimos 7 dias.
  - **Sistema** com anéis de **CPU**, **RAM**, **Disco** e *sparkline* em tempo real.
  - **Consumo de IA** com anéis separados para **Gemini**, **Claude** e **OpenAI**.
  - **Commits GitHub** com mapa de calor e atalho direto para o repositório.
- **Assistente Virtual & Acessibilidade**: integração com **Google Gemini**, **Anthropic Claude**, **OpenAI** e comandos locais (`limpar pc`, `pomodoro`, `timer`, `anotar`), além de voz e atalho global (`Alt + S`).
- **Modo Amigo & Mídia**: lembretes de hidratação/pausas, auto-ocultação em tela cheia, bandeja Drag & Drop e controle de mídia (**Spotify / YouTube**).

### 2. Gerenciador de Tarefas Kanban (`web-tasks/`)
- **Colunas de Status**: `A Fazer`, `Em Progresso` e `Concluído` com contadores dinâmicos.
- **CRUD completo + Prioridades**: crie, edite, exclua e defina prioridade (**Baixa**, **Média**, **Alta**) em cada card.
- **Drag & Drop fluido**: arraste cards entre colunas ou reordene dentro da mesma coluna.
- **Persistência automática**: estado salvo automaticamente no `localStorage` do navegador.
- **Interface Dark Mode**: minimalista, responsiva e com zero dependências pesadas.

---

## Estrutura de Pastas

```text
ilha-dinamica-wpf/
├── MainWindow.xaml           # Interface principal do Notch (WPF)
├── MainWindow.xaml.cs        # Lógica de UI, animações, hotkeys e tela cheia
├── ControlPanel.xaml         # Painel de Controle completo (Aparência, Widgets, IAs)
├── IlhaDinamica.csproj       # Projeto .NET 8 WPF
├── Services/
│   ├── AssistantService.cs   # Motores de IA (Gemini, Claude, OpenAI) e comandos locais
│   ├── StorageCleaner.cs     # Limpador de arquivos temporários e Lixeira
│   └── SystemMonitor.cs      # Monitoramento nativo de CPU, RAM, Disco e Energia
├── web-tasks/                # Gerenciador de Tarefas Kanban (Vite + Vanilla JS)
│   ├── index.html
│   ├── package.json
│   └── src/
│       ├── main.js           # Estado Kanban, Drag & Drop e localStorage
│       └── style.css         # Tema Dark Mode responsivo
└── README.md
```

---

## Como Instalar e Executar Localmente

### Gerenciador de Tarefas Kanban (`web-tasks`)
```bash
cd web-tasks
npm install
npm run dev
```
Para gerar o build de produção:
```bash
npm run build
```

### App Desktop (`.NET 8 WPF`)
```powershell
dotnet restore
dotnet run
```

---

## Próximos Passos (Roadmap)
- [ ] Sincronizar tarefas do Kanban web diretamente com um widget no Dashboard do Notch.
- [ ] Adicionar filtros por prioridade e busca rápida no quadro Kanban.
- [ ] Assinatura digital (Code Signing) do executável Windows para distribuição comercial.
- [ ] Suporte a múltiplos monitores para posicionamento independente do Notch.
