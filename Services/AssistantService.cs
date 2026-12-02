using System.Data;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;

namespace IlhaDinamica.Services;

public sealed class AssistantConfig
{
    public string Provider { get; set; } = "local"; // local, gemini, claude, openai
    public string ApiKey { get; set; } = "";
    public string Model { get; set; } = "gemini-3.8-flash";
    public string OpenAiBaseUrl { get; set; } = "https://api.openai.com/v1";
    public string AssistantName { get; set; } = "Sauron";
    public string Theme { get; set; } = "default"; // default, sauron, neo, christmas, cyber
    public bool VoiceEnabled { get; set; } = true;
    public string VoiceProfile { get; set; } = "vision"; // vision, friday
    public bool HideInFullscreen { get; set; } = true;
    public string GlobalHotkey { get; set; } = "Alt+Space";
    public bool WellnessEnabled { get; set; } = true;
    public string NotchStyle { get; set; } = "classic"; // classic, floating
    public int NotchWidth { get; set; } = 206;
    public int NotchHeight { get; set; } = 34;
    public string RepoPath { get; set; } = @"C:\Users\mayco\projetos\ilha-dinamica-wpf";
    public string GitHubUrl { get; set; } = "https://github.com/MayconH94/NotchfyUAI";
}

public sealed class WidgetConfig
{
    public bool ScreenTime { get; set; } = true;
    public bool System { get; set; } = true;
    public bool AiTokens { get; set; } = true;
    public bool GitHub { get; set; } = true;
    public bool Clock { get; set; } = true;
    public bool Launch { get; set; } = true;
}

public sealed class NoteItem
{
    public string Text { get; set; } = "";
    public string Created { get; set; } = "";
}

public sealed class AppData
{
    public AssistantConfig Config { get; set; } = new();
    public List<NoteItem> Notes { get; set; } = new();
    public Dictionary<string, long> DailyTokens { get; set; } = new();
    public Dictionary<string, long> ProviderTokens { get; set; } = new();
    public Dictionary<string, long> DailyScreenSeconds { get; set; } = new();
    public WidgetConfig Widgets { get; set; } = new();
    public int WaterToday { get; set; }
    public int BreaksToday { get; set; }
    public string WellnessDate { get; set; } = "";
}

public sealed class AssistantResponse
{
    public string Reply { get; init; } = "";
    public int? StartTimerSeconds { get; init; }
    public string? TimerLabel { get; init; }
    public bool StopTimer { get; init; }
}

public sealed class AssistantService
{
    private static readonly HttpClient Http = new() { Timeout = TimeSpan.FromSeconds(25) };
    private static readonly JsonSerializerOptions JsonOpts = new() { WriteIndented = true, PropertyNameCaseInsensitive = true };

    private readonly string _dataPath;
    private readonly SystemMonitor _monitor;
    private readonly List<(string Role, string Text)> _history = new();

    public AppData Data { get; private set; }

    public AssistantService(SystemMonitor monitor)
    {
        _monitor = monitor;
        _dataPath = Path.Combine(AppContext.BaseDirectory, "data.json");
        Data = LoadData();
    }

    private AppData LoadData()
    {
        try
        {
            if (File.Exists(_dataPath))
            {
                var json = File.ReadAllText(_dataPath, Encoding.UTF8);
                var data = JsonSerializer.Deserialize<AppData>(json, JsonOpts) ?? new AppData();
                if (data.Config.Model == "gemini-2.5-flash")
                    data.Config.Model = "gemini-3.8-flash";
                return data;
            }
        }
        catch { }
        return new AppData();
    }

    public void SaveData()
    {
        try
        {
            File.WriteAllText(_dataPath, JsonSerializer.Serialize(Data, JsonOpts), Encoding.UTF8);
        }
        catch { }
    }

    public void ClearHistory() => _history.Clear();

    public void AddScreenSecond()
    {
        var key = DateTime.Now.ToString("yyyy-MM-dd");
        Data.DailyScreenSeconds[key] = Data.DailyScreenSeconds.GetValueOrDefault(key) + 1;
    }

    public void RecordTokens(string provider, long tokens)
    {
        if (tokens <= 0) return;
        var key = DateTime.Now.ToString("yyyy-MM-dd");
        Data.DailyTokens[key] = Data.DailyTokens.GetValueOrDefault(key) + tokens;
        Data.ProviderTokens[provider] = Data.ProviderTokens.GetValueOrDefault(provider) + tokens;
        SaveData();
    }

    public long GetTotalTokens() => Data.ProviderTokens.Values.Sum();

    public int GetStreakDays()
    {
        int streak = 0;
        for (int i = 0; i < 30; i++)
        {
            var d = DateTime.Now.AddDays(-i).ToString("yyyy-MM-dd");
            if (Data.DailyTokens.GetValueOrDefault(d) > 0 || Data.DailyScreenSeconds.GetValueOrDefault(d) > 0)
                streak++;
            else if (i > 0)
                break;
        }
        return Math.Max(1, streak);
    }

    public List<string> DetectInstalledAiTools()
    {
        var found = new List<string>();
        var home = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
        if (Directory.Exists(Path.Combine(home, ".gemini"))) found.Add("Gemini");
        if (Directory.Exists(Path.Combine(home, ".claude"))) found.Add("Claude");
        if (Directory.Exists(Path.Combine(home, ".copilot"))) found.Add("Copilot");
        if (!string.IsNullOrWhiteSpace(Data.Config.ApiKey))
        {
            var p = Data.Config.Provider == "openai" ? "OpenAI" : "Gemini API";
            if (!found.Contains(p)) found.Add(p);
        }
        return found;
    }

    public async Task<AssistantResponse> AskAsync(string input)
    {
        var text = (input ?? "").Trim();
        if (string.IsNullOrEmpty(text))
            return new AssistantResponse { Reply = "Como posso ajudar?" };

        var localCmd = await TryLocalCommandAsync(text);
        if (localCmd != null)
            return localCmd;

        var cfg = Data.Config;
        if (cfg.Provider == "gemini" && !string.IsNullOrWhiteSpace(cfg.ApiKey))
        {
            var reply = await AskGeminiAsync(text, cfg.ApiKey.Trim(), string.IsNullOrWhiteSpace(cfg.Model) ? "gemini-3.8-flash" : cfg.Model.Trim());
            return new AssistantResponse { Reply = reply };
        }

        if (cfg.Provider == "claude" && !string.IsNullOrWhiteSpace(cfg.ApiKey))
        {
            var reply = await AskClaudeAsync(text, cfg.ApiKey.Trim(), string.IsNullOrWhiteSpace(cfg.Model) ? "claude-sonnet-4-20250514" : cfg.Model.Trim());
            return new AssistantResponse { Reply = reply };
        }

        if (cfg.Provider == "openai" && !string.IsNullOrWhiteSpace(cfg.ApiKey))
        {
            var reply = await AskOpenAiAsync(
                text,
                cfg.ApiKey.Trim(),
                string.IsNullOrWhiteSpace(cfg.Model) ? "gpt-4o-mini" : cfg.Model.Trim(),
                string.IsNullOrWhiteSpace(cfg.OpenAiBaseUrl) ? "https://api.openai.com/v1" : cfg.OpenAiBaseUrl.Trim()
            );
            return new AssistantResponse { Reply = reply };
        }

        return new AssistantResponse { Reply = LocalReply(text) };
    }

    private async Task<AssistantResponse?> TryLocalCommandAsync(string text)
    {
        var low = text.ToLowerInvariant().Trim();

        // Storage cleaner commands
        if (low.Contains("analisar espaço") || low.Contains("analisar espaco") || low.Contains("ver lixo") || low.Contains("armazenamento"))
        {
            var r = await StorageCleaner.AnalyzeAsync();
            return new AssistantResponse
            {
                Reply = $"Análise de Armazenamento:\n• Arquivos temporários: {StorageCleaner.FormatBytes(r.TempBytes)} ({r.TempFiles} arquivos)\n• Lixeira: {StorageCleaner.FormatBytes(r.RecycleBinBytes)} ({r.RecycleBinItems} itens)\n• Total liberável: {StorageCleaner.FormatBytes(r.TotalCleanableBytes)}\n• Livre no disco: {StorageCleaner.FormatBytes(r.DiskFreeBytes)} de {StorageCleaner.FormatBytes(r.DiskTotalBytes)}\n\nDigite \"limpar pc\" para liberar esse espaço!"
            };
        }

        if (low.Contains("limpar pc") || low.Contains("limpar armazenamento") || low.Contains("liberar espaço") || low.Contains("liberar espaco") || low.Contains("limpar temp"))
        {
            var r = await StorageCleaner.CleanAsync(emptyRecycleBin: true);
            return new AssistantResponse
            {
                Reply = $"Limpeza concluída!\n• Espaço liberado: {StorageCleaner.FormatBytes(r.BytesFreed)}\n• Arquivos removidos: {r.FilesDeleted} (+ Lixeira: {StorageCleaner.FormatBytes(r.RecycleBinBytes)})\n• Livre agora no disco: {StorageCleaner.FormatBytes(r.DiskFreeBytes)}"
            };
        }

        if (low.Contains("pomodoro"))
        {
            return new AssistantResponse
            {
                Reply = "Pomodoro de 25 minutos iniciado! Ele continuará visível na ilha.",
                StartTimerSeconds = 25 * 60,
                TimerLabel = "Pomodoro"
            };
        }

        var mTimer = Regex.Match(low, @"(?:timer|alarme|cron[oô]metro|lembrete)\s+(?:de\s+)?(\d+)\s*(s|seg|segundos?|m|min|minutos?|h|horas?)");
        if (mTimer.Success && int.TryParse(mTimer.Groups[1].Value, out int val))
        {
            var unit = mTimer.Groups[2].Value;
            int secs = unit.StartsWith("h") ? val * 3600 : unit.StartsWith("m") ? val * 60 : val;
            string desc = unit.StartsWith("h") ? $"{val}h" : unit.StartsWith("m") ? $"{val} min" : $"{val}s";
            return new AssistantResponse
            {
                Reply = $"Timer de {desc} iniciado! Acompanhe pela ilha dinâmica.",
                StartTimerSeconds = Math.Max(1, secs),
                TimerLabel = $"Timer {desc}"
            };
        }

        if (low is "parar timer" or "cancelar timer" or "stop timer")
        {
            return new AssistantResponse { Reply = "Timer cancelado.", StopTimer = true };
        }

        var mNote = Regex.Match(text, @"^(?:anotar|nota|lembrar(?:\s+de)?)\s+(.+)$", RegexOptions.IgnoreCase);
        if (mNote.Success)
        {
            var noteText = mNote.Groups[1].Value.Trim();
            Data.Notes.Add(new NoteItem { Text = noteText, Created = DateTime.Now.ToString("dd/MM HH:mm") });
            SaveData();
            return new AssistantResponse { Reply = $"Anotado: \"{noteText}\"" };
        }

        if (low is "notas" or "ver notas" or "minhas notas" or "listar notas")
        {
            if (Data.Notes.Count == 0)
                return new AssistantResponse { Reply = "Você ainda não tem notas salvas. Digite \"anotar ...\" para criar uma." };

            var lines = Data.Notes.TakeLast(8).Select(n => $"• {n.Text} ({n.Created})");
            return new AssistantResponse { Reply = "Suas notas:\n" + string.Join("\n", lines) };
        }

        if (low is "limpar notas" or "apagar notas")
        {
            Data.Notes.Clear();
            SaveData();
            return new AssistantResponse { Reply = "Todas as notas foram apagadas." };
        }

        if (low.StartsWith("abrir "))
        {
            var target = low["abrir ".Length..].Trim();
            var apps = new Dictionary<string, (string Exe, string Msg)>
            {
                ["calculadora"] = ("calc.exe", "Calculadora aberta."),
                ["bloco de notas"] = ("notepad.exe", "Bloco de Notas aberto."),
                ["notepad"] = ("notepad.exe", "Bloco de Notas aberto."),
                ["explorer"] = ("explorer.exe", "Explorador de Arquivos aberto."),
                ["arquivos"] = ("explorer.exe", "Explorador de Arquivos aberto."),
                ["terminal"] = ("wt.exe", "Terminal aberto.")
            };

            foreach (var kv in apps)
            {
                if (target.Contains(kv.Key))
                {
                    try
                    {
                        Process.Start(new ProcessStartInfo(kv.Value.Exe) { UseShellExecute = true });
                        return new AssistantResponse { Reply = kv.Value.Msg };
                    }
                    catch (Exception ex)
                    {
                        return new AssistantResponse { Reply = $"Não consegui abrir {kv.Key}: {ex.Message}" };
                    }
                }
            }

            var webs = new Dictionary<string, string>
            {
                ["youtube"] = "https://www.youtube.com",
                ["github"] = "https://github.com",
                ["google"] = "https://www.google.com",
                ["gmail"] = "https://mail.google.com",
                ["spotify"] = "https://open.spotify.com",
                ["whatsapp"] = "https://web.whatsapp.com"
            };

            foreach (var kv in webs)
            {
                if (target.Contains(kv.Key))
                {
                    Process.Start(new ProcessStartInfo(kv.Value) { UseShellExecute = true });
                    return new AssistantResponse { Reply = $"Abrindo {CultureInfo.CurrentCulture.TextInfo.ToTitleCase(kv.Key)} no navegador." };
                }
            }
        }

        var mSearch = Regex.Match(text, @"^(?:pesquisar|buscar|google)\s+(.+)$", RegexOptions.IgnoreCase);
        if (mSearch.Success)
        {
            var q = Uri.EscapeDataString(mSearch.Groups[1].Value.Trim());
            Process.Start(new ProcessStartInfo($"https://www.google.com/search?q={q}") { UseShellExecute = true });
            return new AssistantResponse { Reply = $"Pesquisando por \"{mSearch.Groups[1].Value.Trim()}\" no Google." };
        }

        return null;
    }

    private string LocalReply(string text)
    {
        var low = text.ToLowerInvariant();
        var now = DateTime.Now;

        if (low.Contains("hora") || low.Contains("horário"))
            return $"Agora são {now:HH:mm}.";

        if (low.Contains("dia") || low.Contains("data") || low.Contains("hoje"))
            return $"Hoje é {now.ToString("dddd, dd/MM/yyyy", new CultureInfo("pt-BR"))}.";

        if (low.Contains("cpu") || low.Contains("ram") || low.Contains("memória") || low.Contains("memoria") || low.Contains("bateria") || low.Contains("status") || low.Contains("pc"))
        {
            var s = _monitor.GetStats();
            string bat = s.BatteryPercent.HasValue
                ? $"{s.BatteryPercent}% ({(s.Charging ? "carregando" : "na bateria")})"
                : "Desktop (AC)";
            return $"Status do Sistema:\n• CPU: {s.CpuPercent}%\n• RAM: {s.RamUsedGb} / {s.RamTotalGb} GB ({s.RamPercent}%)\n• Energia: {bat}";
        }

        var mCalc = Regex.Match(low, @"(?:calcular|quanto [eé]|calcule)?\s*([\d\s+\-*/().,]+)$");
        if (mCalc.Success && Regex.IsMatch(mCalc.Groups[1].Value, @"[+\-*/]"))
        {
            try
            {
                var expr = mCalc.Groups[1].Value.Replace(",", ".").Trim();
                var result = new DataTable().Compute(expr, null);
                return $"Resultado: {result}";
            }
            catch { }
        }

        if (low is "oi" or "olá" or "ola" or "e aí" or "bom dia" or "boa tarde" or "boa noite")
        {
            return $"Olá! Eu sou a {Data.Config.AssistantName}, rodando nativamente em .NET 8 WPF. Posso iniciar timers/pomodoro, monitorar CPU/RAM, salvar notas, abrir apps ou usar Gemini/OpenAI (configure na engrenagem).";
        }

        if (low.Contains("ajuda") || low.Contains("comandos"))
        {
            return "Comandos locais disponíveis:\n• limpar pc / analisar espaço\n• timer 5 min ou pomodoro\n• status pc / cpu / ram\n• anotar <texto> e ver notas\n• abrir youtube / abrir calculadora / pesquisar <algo>\n• calcular 25 * 48\n\nPara conversas livres com IA, configure Gemini ou OpenAI nas Configurações.";
        }

        return "Estou no modo local (sem API de IA configurada). Tente comandos como \"status pc\", \"timer 5 min\", \"anotar ...\", \"abrir youtube\", ou adicione sua chave Gemini/OpenAI nas Configurações!";
    }

    private async Task<string> AskGeminiAsync(string text, string apiKey, string model)
    {
        _history.Add(("user", text));
        var url = $"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={apiKey}";

        var contents = _history.TakeLast(10).Select(h => new
        {
            role = h.Role,
            parts = new[] { new { text = h.Text } }
        });

        var payload = new
        {
            system_instruction = new
            {
                parts = new[] { new { text = $"Você é {Data.Config.AssistantName}, uma assistente virtual concisa e útil em uma Ilha Dinâmica no Windows. Responda em português de forma clara e objetiva." } }
            },
            contents
        };

        try
        {
            using var content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json");
            using var resp = await Http.PostAsync(url, content);
            var body = await resp.Content.ReadAsStringAsync();

            using var doc = JsonDocument.Parse(body);
            if (!resp.IsSuccessStatusCode)
            {
                var err = doc.RootElement.TryGetProperty("error", out var e) && e.TryGetProperty("message", out var m)
                    ? m.GetString()
                    : body;
                return $"Erro na API Gemini: {err}";
            }

            var reply = doc.RootElement.GetProperty("candidates")[0]
                .GetProperty("content").GetProperty("parts")[0]
                .GetProperty("text").GetString() ?? "";

            if (doc.RootElement.TryGetProperty("usageMetadata", out var um) &&
                um.TryGetProperty("totalTokenCount", out var tt) &&
                tt.TryGetInt64(out long totalTokens))
            {
                RecordTokens("gemini", totalTokens);
            }

            _history.Add(("model", reply));
            return reply;
        }
        catch (Exception ex)
        {
            return $"Erro ao conectar ao Gemini: {ex.Message}";
        }
    }

    private async Task<string> AskClaudeAsync(string text, string apiKey, string model)
    {
        var url = "https://api.anthropic.com/v1/messages";
        var messages = _history.TakeLast(8).Select(h => new
        {
            role = h.Role == "model" ? "assistant" : "user",
            content = h.Text
        }).ToList();
        messages.Add(new { role = "user", content = text });

        var payload = new
        {
            model,
            max_tokens = 1024,
            system = $"Você é {Data.Config.AssistantName}, uma assistente virtual concisa e útil em uma Ilha Dinâmica no Windows. Responda em português de forma clara e objetiva.",
            messages
        };

        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Post, url);
            req.Headers.Add("x-api-key", apiKey);
            req.Headers.Add("anthropic-version", "2023-06-01");
            req.Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json");

            using var resp = await Http.SendAsync(req);
            var body = await resp.Content.ReadAsStringAsync();
            using var doc = JsonDocument.Parse(body);
            if (!resp.IsSuccessStatusCode)
            {
                var err = doc.RootElement.TryGetProperty("error", out var e) && e.TryGetProperty("message", out var m)
                    ? m.GetString()
                    : body;
                return $"Erro na API Claude: {err}";
            }

            var reply = doc.RootElement.GetProperty("content")[0].GetProperty("text").GetString() ?? "";
            if (doc.RootElement.TryGetProperty("usage", out var u))
            {
                long inp = u.TryGetProperty("input_tokens", out var it) ? it.GetInt64() : 0;
                long outp = u.TryGetProperty("output_tokens", out var ot) ? ot.GetInt64() : 0;
                RecordTokens("claude", inp + outp);
            }

            _history.Add(("user", text));
            _history.Add(("model", reply));
            return reply;
        }
        catch (Exception ex)
        {
            return $"Erro ao conectar ao Claude: {ex.Message}";
        }
    }

    private async Task<string> AskOpenAiAsync(string text, string apiKey, string model, string baseUrl)
    {
        _history.Add(("user", text));
        var url = $"{baseUrl.TrimEnd('/')}/chat/completions";

        var messages = new List<object>
        {
            new { role = "system", content = $"Você é {Data.Config.AssistantName}, uma assistente virtual concisa e útil em uma Ilha Dinâmica no Windows. Responda em português de forma clara e objetiva." }
        };
        foreach (var h in _history.TakeLast(10))
        {
            messages.Add(new { role = h.Role == "model" ? "assistant" : "user", content = h.Text });
        }

        var payload = new { model, messages };

        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Post, url);
            req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", apiKey);
            req.Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json");

            using var resp = await Http.SendAsync(req);
            var body = await resp.Content.ReadAsStringAsync();

            using var doc = JsonDocument.Parse(body);
            if (!resp.IsSuccessStatusCode)
            {
                var err = doc.RootElement.TryGetProperty("error", out var e) && e.TryGetProperty("message", out var m)
                    ? m.GetString()
                    : body;
                return $"Erro na API OpenAI: {err}";
            }

            var reply = doc.RootElement.GetProperty("choices")[0]
                .GetProperty("message").GetProperty("content").GetString() ?? "";

            if (doc.RootElement.TryGetProperty("usage", out var u) &&
                u.TryGetProperty("total_tokens", out var tt) &&
                tt.TryGetInt64(out long totalTokens))
            {
                RecordTokens("openai", totalTokens);
            }

            _history.Add(("model", reply));
            return reply;
        }
        catch (Exception ex)
        {
            return $"Erro ao conectar à API: {ex.Message}";
        }
    }
}
