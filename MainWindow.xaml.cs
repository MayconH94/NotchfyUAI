using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Net.Http;
using System.Net.NetworkInformation;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Markup;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Shapes;
using System.Windows.Threading;
using System.Xml;
using IlhaDinamica.Services;
using Path = System.IO.Path;

namespace IlhaDinamica;

public partial class MainWindow : Window
{
    private enum IslandMode { Compact, Activity, Expanded }
    private enum ExpandedTab { Dashboard, Notifs, AiHub, PcCheck, Music, Chat, Settings }

    [DllImport("user32.dll")] private static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);
    [DllImport("user32.dll")] private static extern bool UnregisterHotKey(IntPtr hWnd, int id);
    [DllImport("user32.dll")] private static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] private static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetClassName(IntPtr hWnd, StringBuilder lpClassName, int nMaxCount);
    [DllImport("user32.dll")] private static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);

    [StructLayout(LayoutKind.Sequential)]
    private struct RECT { public int Left, Top, Right, Bottom; }

    private const int HotkeyId = 9001;
    private readonly SystemMonitor _monitor = new();
    private readonly AssistantService _assistant;
    private readonly DispatcherTimer _tickTimer = new() { Interval = TimeSpan.FromSeconds(1) };
    private readonly DispatcherTimer _blinkTimer = new() { Interval = TimeSpan.FromSeconds(4.2) };
    private readonly Random _rng = new();

    private IslandMode _mode = IslandMode.Compact;
    private ExpandedTab _tab = ExpandedTab.Dashboard;
    private IntPtr _hwnd = IntPtr.Zero;
    private int _timerTotal;
    private int _timerRemaining;
    private bool _timerRunning;
    private string _timerLabel = "Timer";
    private bool _wellnessActive;
    private string _wellnessType = "";
    private int _wellnessSecondsLeft;
    private int _wellnessCycleIdx;
    private bool _isHiddenFullscreen;
    private bool _isSending;
    private int _saveTickCounter;
    private int _gitTickCounter = 99;
    private int _gitTotal;
    private int _gitToday;
    private string _gitUrl = "https://github.com/MayconH94/NotchfyUAI";
    private Dictionary<string, long> _gitDayMap = new();
    private readonly List<string> _shelfPaths = new();
    private readonly HashSet<string> _seenScreenshots = new(StringComparer.OrdinalIgnoreCase);
    private readonly List<(string App, string Title, string Body, string Time, string FilePath)> _notifItems = new();
    private int _unreadNotifs;
    private string _hubProvider = "gemini";

    public MainWindow()
    {
        InitializeComponent();
        _assistant = new AssistantService(_monitor);
        WireEvents();
    }

    private void WireEvents()
    {
        Loaded += Window_Loaded;
        Closed += (_, _) =>
        {
            if (_hwnd != IntPtr.Zero) UnregisterHotKey(_hwnd, HotkeyId);
            _assistant.SaveData();
        };
        PreviewKeyDown += Window_PreviewKeyDown;

        CompactView.MouseLeftButtonUp += (_, _) => SwitchMode(IslandMode.Expanded);
        ActivityOrbBtn.MouseLeftButtonUp += (_, _) => SwitchMode(IslandMode.Expanded);
        ActivityInfoBtn.MouseLeftButtonUp += (_, _) => SwitchMode(IslandMode.Expanded);
        BtnCollapse.Click += (_, _) => SwitchMode(IslandMode.Compact);
        BtnClose.Click += (_, _) => { _assistant.SaveData(); Close(); };

        IslandBorder.MouseEnter += (_, _) =>
        {
            if (_mode == IslandMode.Compact)
            {
                var ease = new BackEase { EasingMode = EasingMode.EaseOut, Amplitude = 0.3 };
                IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(_assistant.Data.Config.NotchWidth + 16, TimeSpan.FromMilliseconds(220)) { EasingFunction = ease });
            }
        };
        IslandBorder.MouseLeave += (_, _) =>
        {
            if (_mode == IslandMode.Compact)
            {
                var ease = new CubicEase { EasingMode = EasingMode.EaseOut };
                IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(_assistant.Data.Config.NotchWidth, TimeSpan.FromMilliseconds(220)) { EasingFunction = ease });
            }
        };

        BtnTimerToggle.Click += (_, _) =>
        {
            if (_wellnessActive)
            {
                if (_wellnessType == "water") _assistant.Data.WaterToday++; else _assistant.Data.BreaksToday++;
                _wellnessActive = false; _wellnessSecondsLeft = 0;
                _assistant.SaveData(); SwitchMode(IslandMode.Compact); UpdateLiveStatus();
                return;
            }
            if (_timerRemaining > 0) { _timerRunning = !_timerRunning; UpdateLiveStatus(); }
        };
        BtnTimerStop.Click += (_, _) =>
        {
            if (_wellnessActive) { _wellnessActive = false; _wellnessSecondsLeft = 0; SwitchMode(IslandMode.Compact); UpdateLiveStatus(); return; }
            _timerRunning = false; _timerRemaining = 0; _timerTotal = 0; UpdateLiveStatus();
        };

        NavDashboardBtn.Click += (_, _) => SwitchTab(ExpandedTab.Dashboard);
        NavNotifsBtn.Click += (_, _) => { _unreadNotifs = 0; NavNotifsTxt.Text = "Avisos"; SwitchTab(ExpandedTab.Notifs); RenderNotifsFeed(); };
        NavAiHubBtn.Click += (_, _) => { SwitchTab(ExpandedTab.AiHub); RenderAiHub(_hubProvider); };
        NavPcCheckBtn.Click += (_, _) => { SwitchTab(ExpandedTab.PcCheck); RunPcCheckup(); };
        NavMusicBtn.Click += (_, _) => SwitchTab(ExpandedTab.Music);
        NavChatBtn.Click += (_, _) => SwitchTab(ExpandedTab.Chat);
        NavCleanBtn.Click += async (_, _) => { SwitchTab(ExpandedTab.Chat); await SendMessageAsync("limpar pc"); };
        NavSettingsBtn.Click += (_, _) => SwitchTab(ExpandedTab.Settings);

        BtnClearNotifs.Click += (_, _) => { _notifItems.Clear(); _unreadNotifs = 0; NavNotifsTxt.Text = "Avisos"; RenderNotifsFeed(); };
        BtnRunPcCheck.Click += (_, _) => RunPcCheckup();
        HubTabGemini.Click += (_, _) => RenderAiHub("gemini");
        HubTabClaude.Click += (_, _) => RenderAiHub("claude");
        HubTabOpenAi.Click += (_, _) => RenderAiHub("openai");

        BtnMediaPrev.Click += (_, _) => SendMediaKey(0xB1);
        BtnMediaPlayPause.Click += (_, _) => SendMediaKey(0xB3);
        BtnMediaNext.Click += (_, _) => SendMediaKey(0xB0);

        DashGitCard.MouseLeftButtonUp += (_, _) => { try { Process.Start(new ProcessStartInfo(_gitUrl) { UseShellExecute = true }); } catch { } };
        DashAiCard.MouseLeftButtonUp += (_, _) =>
        {
            bool noApi = _assistant.Data.Config.Provider == "local" || string.IsNullOrWhiteSpace(_assistant.Data.Config.ApiKey);
            SwitchTab(noApi ? ExpandedTab.Settings : ExpandedTab.Chat);
        };
        AiStatusPill.MouseLeftButtonUp += (_, _) => SwitchTab(ExpandedTab.Settings);

        TileCleanBtn.Click += async (_, _) => { SwitchTab(ExpandedTab.Chat); await SendMessageAsync("limpar pc"); };
        TilePomoBtn.Click += async (_, _) => { SwitchTab(ExpandedTab.Chat); await SendMessageAsync("pomodoro"); };
        TileCalcBtn.Click += (_, _) => { try { Process.Start(new ProcessStartInfo("calc.exe") { UseShellExecute = true }); } catch { } };
        TileFilesBtn.Click += (_, _) => { try { Process.Start(new ProcessStartInfo("explorer.exe") { UseShellExecute = true }); } catch { } };
        TileChatBtn.Click += (_, _) => SwitchTab(ExpandedTab.Chat);

        BtnSend.Click += async (_, _) => await SendMessageAsync(ChatInput.Text);
        ChatInput.KeyDown += async (_, e) => { if (e.Key == Key.Enter) { e.Handled = true; await SendMessageAsync(ChatInput.Text); } };
        ChatInput.TextChanged += (_, _) => InputPlaceholder.Visibility = string.IsNullOrEmpty(ChatInput.Text) ? Visibility.Visible : Visibility.Collapsed;

        foreach (var chip in new[] { ChipClean, ChipPomo, ChipStatus, ChipNotes, ChipHelp })
            chip.Click += async (s, _) => { if (s is Button b && b.Tag is string cmd) await SendMessageAsync(cmd); };

        CfgTheme.SelectionChanged += (_, _) => { if (CfgTheme.SelectedItem is ComboBoxItem it && it.Tag is string t) ApplyTheme(t); };
        CfgProvider.SelectionChanged += (_, _) => UpdateSettingsVisibility();
        BtnOpenAiStudio.Click += (_, _) => { try { Process.Start(new ProcessStartInfo("https://aistudio.google.com/apikey") { UseShellExecute = true }); } catch { } };
        BtnTestWellness.Click += (_, _) => TriggerWellnessNotification();
        BtnTestApi.Click += async (_, _) => await TestApiAsync();
        BtnOpenControlPanel.Click += (_, _) => OpenControlPanel();
        BtnCancelSettings.Click += (_, _) => SwitchTab(ExpandedTab.Dashboard);
        BtnClearChat.Click += (_, _) => { _assistant.ClearHistory(); ChatMessages.Children.Clear(); AddMessage("assistant", "Histórico limpo. Como posso ajudar?"); SwitchTab(ExpandedTab.Chat); };
        BtnSaveSettings.Click += (_, _) => SaveSettingsFromPanel();
        BtnClearShelf.Click += (_, _) => { _shelfPaths.Clear(); RebuildShelfUi(); };

        BtnTtsToggle.Click += (_, _) =>
        {
            _assistant.Data.Config.VoiceEnabled = !_assistant.Data.Config.VoiceEnabled;
            TxtTtsIcon.Text = _assistant.Data.Config.VoiceEnabled ? "🔊" : "🔇";
            _assistant.SaveData();
        };

        IslandBorder.DragEnter += IslandBorder_DragEnter;
        IslandBorder.DragLeave += (_, _) => DropOverlay.Visibility = Visibility.Collapsed;
        IslandBorder.Drop += IslandBorder_Drop;
    }

    private void Window_Loaded(object sender, RoutedEventArgs e)
    {
        Left = (SystemParameters.PrimaryScreenWidth - Width) / 2.0;
        Top = 0;

        foreach (var orb in new[] { (NeoOrbit1, 8.0), (NeoOrbit2, 12.0) })
        {
            var anim = new DoubleAnimation(0, 360, TimeSpan.FromSeconds(orb.Item2)) { RepeatBehavior = RepeatBehavior.Forever };
            orb.Item1.BeginAnimation(RotateTransform.AngleProperty, anim);
        }

        _blinkTimer.Tick += (_, _) =>
        {
            var blink = new DoubleAnimation(5.5, 1.2, TimeSpan.FromMilliseconds(110)) { AutoReverse = true };
            foreach (var eye in new[] { CompactEyeL, CompactEyeR, ActivityEyeL, ActivityEyeR, HeaderEyeL, HeaderEyeR })
                eye.BeginAnimation(HeightProperty, blink);
        };
        _blinkTimer.Start();

        _hwnd = new WindowInteropHelper(this).Handle;
        HwndSource.FromHwnd(_hwnd)?.AddHook(WndProc);
        ApplyGlobalHotkey();

        InitScreenshotWatcher();
        ApplyConfigToUi();
        ApplyNotchStyle();
        ApplyWidgetsVisibility();
        AddMessage("assistant", $"Olá! Eu sou {_assistant.Data.Config.AssistantName}. Use Alt + Espaço para abrir ou recolher de qualquer lugar.");

        _tickTimer.Tick += TickTimer_Tick;
        _tickTimer.Start();
        UpdateLiveStatus();
    }

    private IntPtr WndProc(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
    {
        if (msg == 0x0312 && wParam.ToInt32() == HotkeyId)
        {
            if (_isHiddenFullscreen)
            {
                _isHiddenFullscreen = false;
                IsHitTestVisible = true;
                BeginAnimation(OpacityProperty, new DoubleAnimation(1, TimeSpan.FromMilliseconds(180)));
            }
            if (_mode == IslandMode.Expanded) SwitchMode(IslandMode.Compact);
            else { SwitchMode(IslandMode.Expanded); Activate(); }
            handled = true;
        }
        return IntPtr.Zero;
    }

    private void ApplyGlobalHotkey()
    {
        if (_hwnd == IntPtr.Zero) return;
        UnregisterHotKey(_hwnd, HotkeyId);
        string hk = _assistant.Data.Config.GlobalHotkey;
        if (hk == "None" || string.IsNullOrWhiteSpace(hk)) return;
        uint mods = 0x4000;
        uint vk = 0x20;
        if (hk == "Ctrl+Shift+Space") { mods |= 0x0002 | 0x0004; vk = 0x20; }
        else if (hk == "Alt+S") { mods |= 0x0001; vk = 0x53; }
        else { mods |= 0x0001; vk = 0x20; }
        RegisterHotKey(_hwnd, HotkeyId, mods, vk);
    }

    private static void SendMediaKey(byte vk)
    {
        keybd_event(vk, 0, 0, UIntPtr.Zero);
        keybd_event(vk, 0, 2, UIntPtr.Zero);
    }

    private void ApplyConfigToUi()
    {
        var cfg = _assistant.Data.Config;
        CfgName.Text = cfg.AssistantName;
        CfgApiKey.Password = cfg.ApiKey;
        CfgModel.Text = cfg.Model;
        CfgBaseUrl.Text = cfg.OpenAiBaseUrl;
        CfgWellness.IsChecked = cfg.WellnessEnabled;
        TxtTtsIcon.Text = cfg.VoiceEnabled ? "🔊" : "🔇";

        foreach (ComboBoxItem it in CfgTheme.Items) if (it.Tag?.ToString() == cfg.Theme) { CfgTheme.SelectedItem = it; break; }
        foreach (ComboBoxItem it in CfgVoiceProfile.Items) if (it.Tag?.ToString() == cfg.VoiceProfile) { CfgVoiceProfile.SelectedItem = it; break; }
        foreach (ComboBoxItem it in CfgProvider.Items) if (it.Tag?.ToString() == cfg.Provider) { CfgProvider.SelectedItem = it; break; }

        ApplyTheme(cfg.Theme);
        UpdateSettingsVisibility();
    }

    private void ApplyNotchStyle()
    {
        bool isFloat = _assistant.Data.Config.NotchStyle == "floating";
        Top = isFloat ? 10 : 0;
        LeftNotchEar.Visibility = isFloat ? Visibility.Collapsed : Visibility.Visible;
        RightNotchEar.Visibility = isFloat ? Visibility.Collapsed : Visibility.Visible;
        IslandBorder.BorderThickness = isFloat ? new Thickness(1) : new Thickness(1, 0, 1, 1);
        SwitchMode(_mode);
    }

    private void ApplyWidgetsVisibility()
    {
        var w = _assistant.Data.Widgets;
        CardScreenTime.Visibility = w.ScreenTime ? Visibility.Visible : Visibility.Collapsed;
        CardSystem.Visibility = w.System ? Visibility.Visible : Visibility.Collapsed;
        DashAiCard.Visibility = w.AiTokens ? Visibility.Visible : Visibility.Collapsed;
        DashGitCard.Visibility = w.GitHub ? Visibility.Visible : Visibility.Collapsed;
        CardClock.Visibility = w.Clock ? Visibility.Visible : Visibility.Collapsed;
        CardLaunch.Visibility = w.Launch ? Visibility.Visible : Visibility.Collapsed;
    }

    private void ApplyTheme(string theme)
    {
        string bg, bd, a1, a2, o1;
        string name = _assistant.Data.Config.AssistantName;
        switch (theme)
        {
            case "sauron": bg = "#F8050507"; bd = "#60DC2626"; a1 = "#50DC2626"; a2 = "#25991B1B"; o1 = "#EF4444"; break;
            case "neo": bg = "#F8050A07"; bd = "#6022C55E"; a1 = "#4522C55E"; a2 = "#2016A34A"; o1 = "#4ADE80"; break;
            case "christmas": bg = "#F5081A12"; bd = "#55FBBF24"; a1 = "#45DC2626"; a2 = "#2216A34A"; o1 = "#EF4444"; break;
            case "cyber": bg = "#F5060B18"; bd = "#5022D3EE"; a1 = "#4022D3EE"; a2 = "#2010B981"; o1 = "#22D3EE"; break;
            default: bg = "#F509090C"; bd = "#22FFFFFF"; a1 = "#388B5CF6"; a2 = "#1838BDF8"; o1 = "#38BDF8"; break;
        }
        CompactLabel.Text = theme == "christmas" ? $"{name} 🎄" : name;
        AssistantTitle.Text = CompactLabel.Text;

        var bgBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString(bg));
        IslandBorder.Background = bgBrush;
        LeftNotchEar.Fill = bgBrush;
        RightNotchEar.Fill = bgBrush;
        var bdBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString(bd));
        IslandBorder.BorderBrush = bdBrush;

        var eyeBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString(o1));
        foreach (var eye in new[] { CompactEyeL, CompactEyeR, ActivityEyeL, ActivityEyeR, HeaderEyeL, HeaderEyeR }) eye.Fill = eyeBrush;
        foreach (var v in new[] { CompactBotVisor, ActivityOrbBtn, HeaderBotVisor }) v.BorderBrush = bdBrush;

        var aurora = new RadialGradientBrush { Center = new Point(0.5, 0), GradientOrigin = new Point(0.5, 0), RadiusX = 0.7, RadiusY = 1 };
        aurora.GradientStops.Add(new GradientStop((Color)ColorConverter.ConvertFromString(a1), 0));
        aurora.GradientStops.Add(new GradientStop((Color)ColorConverter.ConvertFromString(a2), 0.5));
        aurora.GradientStops.Add(new GradientStop(Colors.Transparent, 1));
        AuroraGlow.Background = aurora;
    }

    private void TickTimer_Tick(object? sender, EventArgs e)
    {
        _assistant.AddScreenSecond();
        _saveTickCounter++;
        if (_saveTickCounter >= 30) { _saveTickCounter = 0; _assistant.SaveData(); }

        var today = DateTime.Now.ToString("yyyy-MM-dd");
        long secToday = _assistant.Data.DailyScreenSeconds.GetValueOrDefault(today);
        if ((secToday % 2) == 0)
        {
            PollScreenshots();
            UpdateFullscreenAutoHide();
        }
        if (_assistant.Data.Config.WellnessEnabled && secToday > 0 && (secToday % 2700) == 0)
            TriggerWellnessNotification();

        if (_wellnessActive)
        {
            _wellnessSecondsLeft--;
            if (_wellnessSecondsLeft <= 0)
            {
                _wellnessActive = false;
                if (_mode == IslandMode.Activity) SwitchMode(IslandMode.Compact);
            }
        }

        if (_timerRunning && _timerRemaining > 0)
        {
            _timerRemaining--;
            if (_timerRemaining == 0)
            {
                _timerRunning = false;
                AddMessage("assistant", $"⏰ {_timerLabel} finalizado!");
                if (_mode == IslandMode.Activity) SwitchMode(IslandMode.Compact);
            }
        }
        UpdateLiveStatus();
    }

    private void UpdateFullscreenAutoHide()
    {
        if (!_assistant.Data.Config.HideInFullscreen)
        {
            if (_isHiddenFullscreen)
            {
                _isHiddenFullscreen = false;
                IsHitTestVisible = true;
                BeginAnimation(OpacityProperty, new DoubleAnimation(1, TimeSpan.FromMilliseconds(180)));
            }
            return;
        }

        bool isFull = false;
        try
        {
            var fg = GetForegroundWindow();
            if (fg != IntPtr.Zero && fg != _hwnd)
            {
                GetWindowThreadProcessId(fg, out uint pid);
                if (pid != (uint)Environment.ProcessId)
                {
                    var sb = new StringBuilder(128);
                    GetClassName(fg, sb, sb.Capacity);
                    string cls = sb.ToString();
                    if (cls is not ("#32769" or "Progman" or "WorkerW" or "Shell_TrayWnd" or "Shell_SecondaryTrayWnd"))
                    {
                        if (GetWindowRect(fg, out var r))
                        {
                            double sw = SystemParameters.PrimaryScreenWidth;
                            double sh = SystemParameters.PrimaryScreenHeight;
                            isFull = (r.Right - r.Left >= sw - 2) && (r.Bottom - r.Top >= sh - 2) && r.Left <= 2 && r.Top <= 2;
                        }
                    }
                }
            }
        }
        catch { }

        if (isFull && !_isHiddenFullscreen)
        {
            _isHiddenFullscreen = true;
            IsHitTestVisible = false;
            BeginAnimation(OpacityProperty, new DoubleAnimation(0, TimeSpan.FromMilliseconds(180)));
        }
        else if (!isFull && _isHiddenFullscreen)
        {
            _isHiddenFullscreen = false;
            IsHitTestVisible = true;
            BeginAnimation(OpacityProperty, new DoubleAnimation(1, TimeSpan.FromMilliseconds(220)));
        }
    }

    private void TriggerWellnessNotification()
    {
        if (_timerRemaining > 0) return;
        var items = new[]
        {
            ("water", "💧 Beba água!", "Hidrate-se", "Ei amigo, hora de beber um copo de água!"),
            ("stretch", "🧘 Alongamento!", "1 min de pausa", "Hora de levantar e alongar os braços e o pescoço!"),
            ("break", "☕ Pausa estratégica", "Descanse os olhos", "Que tal uma pausa rápida para descansar os olhos?")
        };
        var pick = items[_wellnessCycleIdx++ % items.Length];
        _wellnessActive = true;
        _wellnessType = pick.Item1;
        _wellnessSecondsLeft = 20;
        ActivityTitle.Text = pick.Item2;
        ActivityTime.Text = pick.Item3;
        TxtTimerToggle.Text = "✓";
        ActivityProgressFill.Width = 175;
        if (_mode == IslandMode.Compact) SwitchMode(IslandMode.Activity);
        AddMessage("assistant", $"{pick.Item2} — {pick.Item4}");
    }

    private void UpdateLiveStatus()
    {
        var now = DateTime.Now;
        CompactClock.Text = now.ToString("HH:mm");
        DashClock.Text = now.ToString("HH:mm");
        DashDate.Text = now.ToString("dddd · dd MMM yyyy", new CultureInfo("pt-BR"));

        var stats = _monitor.GetStats();
        SysBadge.Text = $"CPU {stats.CpuPercent}% · RAM {stats.RamPercent}%";
        CpuGaugeTxt.Text = $"{(int)Math.Round(stats.CpuPercent)}";
        RamGaugeTxt.Text = $"{stats.RamPercent}";
        DiskGaugeTxt.Text = $"{stats.DiskPercent}";
        CpuArc.Data = BuildArcGeometry(stats.CpuPercent, 42, 4);
        RamArc.Data = BuildArcGeometry(stats.RamPercent, 42, 4);
        DiskArc.Data = BuildArcGeometry(stats.DiskPercent, 42, 4);

        var today = now.ToString("yyyy-MM-dd");
        long secToday = _assistant.Data.DailyScreenSeconds.GetValueOrDefault(today);
        var ts = TimeSpan.FromSeconds(secToday);
        DashScreenTime.Text = ts.TotalHours >= 1 ? $"{(int)ts.TotalHours}h {ts.Minutes}m" : $"{ts.Minutes}m {ts.Seconds}s";
        Update7DayBars(ScreenBars, _assistant.Data.DailyScreenSeconds, "#A78BFA");

        long gemTok = _assistant.Data.ProviderTokens.GetValueOrDefault("gemini");
        long claTok = _assistant.Data.ProviderTokens.GetValueOrDefault("claude");
        long oaiTok = _assistant.Data.ProviderTokens.GetValueOrDefault("openai");
        long totTok = _assistant.GetTotalTokens();
        long todayTok = _assistant.Data.DailyTokens.GetValueOrDefault(today);

        GeminiGaugeTxt.Text = FormatTokens(gemTok);
        ClaudeGaugeTxt.Text = FormatTokens(claTok);
        OpenAiGaugeTxt.Text = FormatTokens(oaiTok);
        long denom = Math.Max(1, totTok);
        GeminiArc.Data = BuildArcGeometry(gemTok > 0 ? Math.Max(8, gemTok * 100.0 / denom) : 0, 42, 4);
        ClaudeArc.Data = BuildArcGeometry(claTok > 0 ? Math.Max(8, claTok * 100.0 / denom) : 0, 42, 4);
        OpenAiArc.Data = BuildArcGeometry(oaiTok > 0 ? Math.Max(8, oaiTok * 100.0 / denom) : 0, 42, 4);

        bool hasApi = _assistant.Data.Config.Provider != "local" && !string.IsNullOrWhiteSpace(_assistant.Data.Config.ApiKey);
        if (hasApi)
        {
            string pl = _assistant.Data.Config.Provider switch { "openai" => "OpenAI", "claude" => "Claude", _ => "Gemini" };
            AiStatusTxt.Text = $"● IA: {pl}";
            AiStatusTxt.Foreground = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#34D399"));
            AiStatusPill.BorderBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#4534D399"));
            DashAiSub.Text = $"Total: {FormatTokens(totTok)} · Hoje: {FormatTokens(todayTok)}";
        }
        else
        {
            AiStatusTxt.Text = "IA: Local (Conectar ↗)";
            AiStatusTxt.Foreground = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#FBBF24"));
            AiStatusPill.BorderBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#40FBBF24"));
            DashAiSub.Text = "Clique para conectar API ↗";
        }

        _gitTickCounter++;
        if (_gitTickCounter >= 15) { _gitTickCounter = 0; UpdateGitStats(); }
        DashGitCommits.Text = _gitTotal.ToString();
        DashGitSub.Text = $"{_gitToday} hoje · Abrir GitHub ↗";
        Update7DayBars(GitBars, _gitDayMap, "#4ADE80");

        WellnessStatsTxt.Text = $"Água: {_assistant.Data.WaterToday} copos · Pausas: {_assistant.Data.BreaksToday} hoje";

        if (_timerRemaining > 0)
        {
            ActivityTitle.Text = _timerLabel;
            ActivityTime.Text = TimeSpan.FromSeconds(_timerRemaining).ToString(@"mm\:ss");
            TxtTimerToggle.Text = _timerRunning ? "⏸" : "▶";
            ActivityProgressFill.Width = Math.Max(4, 175 * (_timerTotal > 0 ? (double)_timerRemaining / _timerTotal : 0));
            if (_mode == IslandMode.Compact) SwitchMode(IslandMode.Activity);
        }
        else if (_wellnessActive)
        {
            ActivityProgressFill.Width = Math.Max(4, 175 * (_wellnessSecondsLeft / 20.0));
        }
        else if (_mode == IslandMode.Activity)
        {
            SwitchMode(IslandMode.Compact);
        }
    }

    private void UpdateGitStats()
    {
        string repo = _assistant.Data.Config.RepoPath;
        if (!string.IsNullOrWhiteSpace(_assistant.Data.Config.GitHubUrl)) _gitUrl = _assistant.Data.Config.GitHubUrl;
        if (!Directory.Exists(repo)) return;
        try
        {
            if (int.TryParse(RunGit(repo, "rev-list --count HEAD"), out int t)) _gitTotal = t;
            if (int.TryParse(RunGit(repo, "rev-list --count --since=\"midnight\" HEAD"), out int td)) _gitToday = td;
            var map = new Dictionary<string, long>();
            foreach (var line in RunGit(repo, "log --since=\"7 days ago\" --format=\"%ad\" --date=short").Split('\n', StringSplitOptions.RemoveEmptyEntries))
            {
                string d = line.Trim();
                map[d] = map.GetValueOrDefault(d) + 1;
            }
            _gitDayMap = map;
        }
        catch { }
    }

    private static string RunGit(string repo, string args)
    {
        var psi = new ProcessStartInfo("git", $"-C \"{repo}\" {args}") { RedirectStandardOutput = true, UseShellExecute = false, CreateNoWindow = true };
        using var p = Process.Start(psi);
        return p?.StandardOutput.ReadToEnd().Trim() ?? "";
    }

    private static string FormatTokens(long tokens) => tokens >= 1_000_000 ? $"{tokens / 1_000_000.0:F1}M" : tokens >= 1_000 ? $"{tokens / 1_000.0:F1}K" : tokens.ToString();

    private static void Update7DayBars(StackPanel panel, Dictionary<string, long> map, string hex)
    {
        var vals = new long[7];
        long max = 1;
        for (int i = 0; i < 7; i++)
        {
            vals[i] = map.GetValueOrDefault(DateTime.Now.AddDays(-(6 - i)).ToString("yyyy-MM-dd"));
            if (vals[i] > max) max = vals[i];
        }
        panel.Children.Clear();
        var br = new SolidColorBrush((Color)ColorConverter.ConvertFromString(hex));
        for (int i = 0; i < 7; i++)
        {
            panel.Children.Add(new Border
            {
                Width = 18,
                Height = vals[i] == 0 ? 3 : Math.Max(4, 18.0 * vals[i] / max),
                CornerRadius = new CornerRadius(2.5),
                Background = br,
                Opacity = vals[i] == 0 ? 0.25 : 0.9,
                Margin = new Thickness(2, 0, 2, 0),
                VerticalAlignment = VerticalAlignment.Bottom
            });
        }
    }

    private static Geometry BuildArcGeometry(double percent, double size, double stroke)
    {
        percent = Math.Clamp(percent, 0, 99.9);
        if (percent <= 0.5) return Geometry.Empty;
        double r = (size - stroke) / 2.0, cx = size / 2.0, cy = size / 2.0, ang = (percent / 100.0) * 2.0 * Math.PI;
        var fig = new PathFigure { StartPoint = new Point(cx, cy - r) };
        fig.Segments.Add(new ArcSegment(new Point(cx + r * Math.Sin(ang), cy - r * Math.Cos(ang)), new Size(r, r), 0, percent > 50, SweepDirection.Clockwise, true));
        return new PathGeometry(new[] { fig });
    }

    private void SwitchMode(IslandMode target)
    {
        if (target != IslandMode.Expanded && (_timerRemaining > 0 || _wellnessActive)) target = IslandMode.Activity;
        _mode = target;
        bool isFloat = _assistant.Data.Config.NotchStyle == "floating";

        double w, h, r;
        switch (target)
        {
            case IslandMode.Expanded:
                w = 680;
                h = _tab switch { ExpandedTab.Dashboard => 365, ExpandedTab.PcCheck => 390, ExpandedTab.Music => 295, ExpandedTab.AiHub => 395, ExpandedTab.Notifs => 380, _ => 485 };
                r = 26;
                CompactView.Visibility = Visibility.Collapsed; ActivityView.Visibility = Visibility.Collapsed; ExpandedView.Visibility = Visibility.Visible;
                AuroraGlow.BeginAnimation(OpacityProperty, new DoubleAnimation(1, TimeSpan.FromMilliseconds(300)));
                break;
            case IslandMode.Activity:
                w = 326; h = 44; r = 22;
                ExpandedView.Visibility = Visibility.Collapsed; CompactView.Visibility = Visibility.Collapsed; ActivityView.Visibility = Visibility.Visible;
                AuroraGlow.BeginAnimation(OpacityProperty, new DoubleAnimation(0, TimeSpan.FromMilliseconds(200)));
                break;
            default:
                w = _assistant.Data.Config.NotchWidth; h = _assistant.Data.Config.NotchHeight; r = Math.Round(h / 2.0);
                ExpandedView.Visibility = Visibility.Collapsed; ActivityView.Visibility = Visibility.Collapsed; CompactView.Visibility = Visibility.Visible;
                AuroraGlow.BeginAnimation(OpacityProperty, new DoubleAnimation(0, TimeSpan.FromMilliseconds(200)));
                break;
        }

        IEasingFunction ease = target == IslandMode.Expanded ? new BackEase { EasingMode = EasingMode.EaseOut, Amplitude = 0.2 } : new CubicEase { EasingMode = EasingMode.EaseOut };
        var dur = TimeSpan.FromMilliseconds(target == IslandMode.Expanded ? 340 : 260);
        IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(w, dur) { EasingFunction = ease });
        IslandBorder.BeginAnimation(HeightProperty, new DoubleAnimation(h, dur) { EasingFunction = ease });
        double topR = isFloat ? r : 0;
        IslandBorder.CornerRadius = new CornerRadius(topR, topR, r, r);
    }

    private void SwitchTab(ExpandedTab tab)
    {
        _tab = tab;
        DashboardPanel.Visibility = tab == ExpandedTab.Dashboard ? Visibility.Visible : Visibility.Collapsed;
        NotifsPanel.Visibility = tab == ExpandedTab.Notifs ? Visibility.Visible : Visibility.Collapsed;
        AiHubPanel.Visibility = tab == ExpandedTab.AiHub ? Visibility.Visible : Visibility.Collapsed;
        PcCheckPanel.Visibility = tab == ExpandedTab.PcCheck ? Visibility.Visible : Visibility.Collapsed;
        MusicPanel.Visibility = tab == ExpandedTab.Music ? Visibility.Visible : Visibility.Collapsed;
        ChatPanel.Visibility = tab == ExpandedTab.Chat ? Visibility.Visible : Visibility.Collapsed;
        SettingsPanel.Visibility = tab == ExpandedTab.Settings ? Visibility.Visible : Visibility.Collapsed;

        var act = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#1EFFFFFF"));
        NavDashboardBtn.Background = tab == ExpandedTab.Dashboard ? act : Brushes.Transparent;
        NavNotifsBtn.Background = tab == ExpandedTab.Notifs ? act : Brushes.Transparent;
        NavAiHubBtn.Background = tab == ExpandedTab.AiHub ? act : Brushes.Transparent;
        NavPcCheckBtn.Background = tab == ExpandedTab.PcCheck ? act : Brushes.Transparent;
        NavMusicBtn.Background = tab == ExpandedTab.Music ? act : Brushes.Transparent;
        NavChatBtn.Background = tab == ExpandedTab.Chat ? act : Brushes.Transparent;
        NavSettingsBtn.Background = tab == ExpandedTab.Settings ? act : Brushes.Transparent;

        if (_mode == IslandMode.Expanded) SwitchMode(IslandMode.Expanded);
        if (tab == ExpandedTab.Chat) Dispatcher.BeginInvoke(() => ChatInput.Focus(), DispatcherPriority.Input);
    }

    private void RenderAiHub(string prov)
    {
        _hubProvider = prov;
        HubTabGemini.Background = prov == "gemini" ? Brushes.White : Brushes.Transparent;
        HubTabGemini.Foreground = prov == "gemini" ? Brushes.Black : Brushes.LightGray;
        HubTabClaude.Background = prov == "claude" ? Brushes.White : Brushes.Transparent;
        HubTabClaude.Foreground = prov == "claude" ? Brushes.Black : Brushes.LightGray;
        HubTabOpenAi.Background = prov == "openai" ? Brushes.White : Brushes.Transparent;
        HubTabOpenAi.Foreground = prov == "openai" ? Brushes.Black : Brushes.LightGray;

        var (c1, c2, c3, bd, glow, acc) = prov switch
        {
            "claude" => ("#E61F1C1B", "#E6382218", "#E6592B18", "#58D97757", "#EA580C", "#D97757"),
            "openai" => ("#E6141B19", "#E6122922", "#E60D3D30", "#5034D399", "#10B981", "#10B981"),
            _ => ("#CC1A1E26", "#CC11202B", "#CC0B2E3D", "#38FFFFFF", "#0EA5E9", "#38BDF8")
        };
        var grad = new LinearGradientBrush { StartPoint = new Point(0.5, 0), EndPoint = new Point(0.5, 1) };
        grad.GradientStops.Add(new GradientStop((Color)ColorConverter.ConvertFromString(c1), 0));
        grad.GradientStops.Add(new GradientStop((Color)ColorConverter.ConvertFromString(c2), 0.65));
        grad.GradientStops.Add(new GradientStop((Color)ColorConverter.ConvertFromString(c3), 1));
        AiHubCard.Background = grad;
        AiHubCard.BorderBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString(bd));
        AiHubGlow.Color = (Color)ColorConverter.ConvertFromString(glow);

        AiHubRows.Children.Clear();
        long tok = _assistant.Data.ProviderTokens.GetValueOrDefault(prov);
        var (icon, title, mod, url) = prov switch
        {
            "claude" => ("✳", "Claude Sonnet 4", "claude-sonnet-4-20250514", "https://console.anthropic.com/settings/keys"),
            "openai" => ("◎", "GPT-4o Mini", "gpt-4o-mini", "https://platform.openai.com/api-keys"),
            _ => ("✦", "Gemini 3.8 Flash", "gemini-3.8-flash", "https://aistudio.google.com/apikey")
        };

        void AddRow(string ic, string t, string s, string bdg, Action onClick)
        {
            var card = new Border { CornerRadius = new CornerRadius(12), Padding = new Thickness(10, 8, 10, 8), Margin = new Thickness(0, 3, 0, 5), Background = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#08FFFFFF")), BorderBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#14FFFFFF")), BorderThickness = new Thickness(1), Cursor = Cursors.Hand };
            card.MouseEnter += (_, _) => card.Background = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#22FFFFFF"));
            card.MouseLeave += (_, _) => card.Background = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#08FFFFFF"));
            card.MouseLeftButtonUp += (_, _) => onClick();
            var dp = new DockPanel();
            var ib = new Border { Width = 34, Height = 34, CornerRadius = new CornerRadius(10), Background = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#18FFFFFF")), Margin = new Thickness(0, 0, 10, 0), Child = new TextBlock { Text = ic, Foreground = new SolidColorBrush((Color)ColorConverter.ConvertFromString(acc)), FontSize = 15, HorizontalAlignment = HorizontalAlignment.Center, VerticalAlignment = VerticalAlignment.Center } };
            var bg = new Border { CornerRadius = new CornerRadius(7), Padding = new Thickness(8, 3, 8, 3), Background = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#18FFFFFF")), VerticalAlignment = VerticalAlignment.Center, Child = new TextBlock { Text = bdg, Foreground = Brushes.LightGray, FontSize = 10 } };
            DockPanel.SetDock(bg, Dock.Right);
            var sp = new StackPanel { VerticalAlignment = VerticalAlignment.Center };
            sp.Children.Add(new TextBlock { Text = t, Foreground = Brushes.White, FontSize = 12.5, FontWeight = FontWeights.SemiBold });
            sp.Children.Add(new TextBlock { Text = s, Foreground = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#A1A1AA")), FontSize = 10.5 });
            dp.Children.Add(ib); dp.Children.Add(bg); dp.Children.Add(sp);
            card.Child = dp;
            AiHubRows.Children.Add(card);
        }

        AddRow(icon, title, $"{FormatTokens(tok)} tokens usados", "Configurar", () => { CfgModel.Text = mod; SwitchTab(ExpandedTab.Settings); });
        AddRow("💬", $"Conversar via {prov.ToUpperInvariant()}", "Abrir chat do Sauron", "Chat ↗", () => SwitchTab(ExpandedTab.Chat));
        AddRow("🔑", "Console da API", "Gerenciar chaves e créditos", "Web ↗", () => { try { Process.Start(new ProcessStartInfo(url) { UseShellExecute = true }); } catch { } });
    }

    private void RunPcCheckup()
    {
        PcCheckList.Children.Clear();
        var s = _monitor.GetStats();
        bool net = false;
        long ms = 0;
        try { using var p = new Ping(); var rep = p.Send("8.8.8.8", 1000); if (rep.Status == IPStatus.Success) { net = true; ms = rep.RoundtripTime; } } catch { }
        var checks = new[]
        {
            ("Processador", $"CPU em {s.CpuPercent}%", true),
            ("Memória RAM", $"{s.RamUsedGb} / {s.RamTotalGb} GB ({s.RamPercent}%)", s.RamPercent < 92),
            ("Tela", $"{(int)SystemParameters.PrimaryScreenWidth}×{(int)SystemParameters.PrimaryScreenHeight} px", true),
            ("Armazenamento", $"Disco C: {100 - s.DiskPercent}% livre", s.DiskPercent < 92),
            ("Internet", net ? $"Online · {ms} ms" : "Offline", net),
            ("Motor de IA", $"{_assistant.Data.Config.Provider.ToUpperInvariant()} ({_assistant.Data.Config.Model})", true)
        };
        int ok = 0;
        foreach (var (n, d, isOk) in checks)
        {
            if (isOk) ok++;
            var dp = new DockPanel { Margin = new Thickness(0, 2, 0, 6) };
            var b = new TextBlock { Text = isOk ? "OK" : "ALERTA", Foreground = new SolidColorBrush((Color)ColorConverter.ConvertFromString(isOk ? "#4ADE80" : "#FBBF24")), FontSize = 10, FontWeight = FontWeights.Bold, VerticalAlignment = VerticalAlignment.Center };
            DockPanel.SetDock(b, Dock.Right);
            var sp = new StackPanel();
            sp.Children.Add(new TextBlock { Text = $"☑ {n}", Foreground = Brushes.White, FontSize = 11.5, FontWeight = FontWeights.SemiBold });
            sp.Children.Add(new TextBlock { Text = d, Foreground = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#A1A1AA")), FontSize = 10 });
            dp.Children.Add(b); dp.Children.Add(sp);
            PcCheckList.Children.Add(dp);
        }
        PcCheckCountTxt.Text = $"{ok} / {checks.Length}";
        PcCheckSummaryTxt.Text = $"CONCLUÍDO · {ok} OK · {checks.Length - ok} ALERTAS";
    }

    private void InitScreenshotWatcher()
    {
        foreach (var dir in new[] { Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyPictures), "Screenshots"), Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyPictures), "Capturas de tela") })
            if (Directory.Exists(dir)) foreach (var f in Directory.GetFiles(dir)) _seenScreenshots.Add(f);
    }

    private void PollScreenshots()
    {
        foreach (var dir in new[] { Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyPictures), "Screenshots"), Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyPictures), "Capturas de tela") })
        {
            if (!Directory.Exists(dir)) continue;
            foreach (var f in Directory.GetFiles(dir))
            {
                if (_seenScreenshots.Add(f))
                {
                    _notifItems.Insert(0, ("📸 Captura de Tela", Path.GetFileName(f), "Clique para abrir", DateTime.Now.ToString("HH:mm"), f));
                    _unreadNotifs++;
                    NavNotifsTxt.Text = $"Avisos ({_unreadNotifs})";
                    RenderNotifsFeed();
                }
            }
        }
    }

    private void RenderNotifsFeed()
    {
        NotifsListPanel.Children.Clear();
        if (_notifItems.Count == 0) { NotifsListPanel.Children.Add(NotifsEmptyTxt); return; }
        foreach (var it in _notifItems)
        {
            var card = new Border { CornerRadius = new CornerRadius(12), Padding = new Thickness(12, 9, 12, 9), Margin = new Thickness(0, 0, 0, 6), Background = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#10FFFFFF")), Cursor = string.IsNullOrEmpty(it.FilePath) ? Cursors.Arrow : Cursors.Hand };
            if (!string.IsNullOrEmpty(it.FilePath)) card.MouseLeftButtonUp += (_, _) => { try { Process.Start(new ProcessStartInfo(it.FilePath) { UseShellExecute = true }); } catch { } };
            var sp = new StackPanel();
            sp.Children.Add(new TextBlock { Text = $"{it.App} · {it.Time}", Foreground = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#4ADE80")), FontSize = 10.5, FontWeight = FontWeights.Bold });
            sp.Children.Add(new TextBlock { Text = it.Title, Foreground = Brushes.White, FontSize = 12.5, FontWeight = FontWeights.SemiBold });
            card.Child = sp;
            NotifsListPanel.Children.Add(card);
        }
    }

    private TextBlock AddMessage(string role, string text)
    {
        bool isUser = role == "user";
        var bubble = new Border { MaxWidth = 420, HorizontalAlignment = isUser ? HorizontalAlignment.Right : HorizontalAlignment.Left, Margin = new Thickness(0, 0, 0, 8), Padding = new Thickness(12, 8, 12, 8), CornerRadius = isUser ? new CornerRadius(16, 16, 4, 16) : new CornerRadius(16, 16, 16, 4), Background = isUser ? new LinearGradientBrush((Color)ColorConverter.ConvertFromString("#7C3AED"), (Color)ColorConverter.ConvertFromString("#4F46E5"), 45) : new SolidColorBrush((Color)ColorConverter.ConvertFromString("#12FFFFFF")) };
        var tb = new TextBlock { Text = text, Foreground = Brushes.White, FontSize = 13, TextWrapping = TextWrapping.Wrap, LineHeight = 19 };
        bubble.Child = tb;
        ChatMessages.Children.Add(bubble);
        ChatScroll.ScrollToEnd();
        return tb;
    }

    private async Task SendMessageAsync(string text)
    {
        var clean = text.Trim();
        if (string.IsNullOrEmpty(clean) || _isSending) return;
        _isSending = true;
        AddMessage("user", clean);
        ChatInput.Text = "";
        var replyTb = AddMessage("assistant", "Pensando...");
        try
        {
            var resp = await _assistant.AskAsync(clean);
            replyTb.Text = resp.Reply;
            ChatScroll.ScrollToEnd();
            if (resp.StartTimerSeconds.HasValue) { _timerTotal = resp.StartTimerSeconds.Value; _timerRemaining = _timerTotal; _timerLabel = resp.TimerLabel ?? "Timer"; _timerRunning = true; }
            else if (resp.StopTimer) { _timerRunning = false; _timerRemaining = 0; _timerTotal = 0; }
            UpdateLiveStatus();
        }
        catch (Exception ex) { replyTb.Text = $"Erro: {ex.Message}"; }
        finally { _isSending = false; }
    }

    private void UpdateSettingsVisibility()
    {
        if (CfgProvider.SelectedItem is not ComboBoxItem item) return;
        string prov = item.Tag?.ToString() ?? "local";
        ApiKeyGroup.Visibility = prov == "local" ? Visibility.Collapsed : Visibility.Visible;
        BaseUrlGroup.Visibility = prov == "openai" ? Visibility.Visible : Visibility.Collapsed;
    }

    private void SaveSettingsFromPanel()
    {
        string prov = (CfgProvider.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "local";
        string theme = (CfgTheme.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "default";
        string vprof = (CfgVoiceProfile.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "vision";
        _assistant.Data.Config.AssistantName = string.IsNullOrWhiteSpace(CfgName.Text) ? "Sauron" : CfgName.Text.Trim();
        _assistant.Data.Config.Theme = theme;
        _assistant.Data.Config.VoiceProfile = vprof;
        _assistant.Data.Config.WellnessEnabled = CfgWellness.IsChecked == true;
        _assistant.Data.Config.Provider = prov;
        _assistant.Data.Config.ApiKey = CfgApiKey.Password.Trim();
        _assistant.Data.Config.Model = CfgModel.Text.Trim();
        _assistant.Data.Config.OpenAiBaseUrl = string.IsNullOrWhiteSpace(CfgBaseUrl.Text) ? "https://api.openai.com/v1" : CfgBaseUrl.Text.Trim();
        _assistant.SaveData();
        ApplyTheme(theme);
        SwitchTab(ExpandedTab.Chat);
        AddMessage("assistant", $"Configurações salvas! Motor: {prov.ToUpperInvariant()} · Tema: {theme}.");
    }

    private async Task TestApiAsync()
    {
        string prov = (CfgProvider.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "local";
        string key = CfgApiKey.Password.Trim();
        if (prov == "local") { ApiTestResult.Text = "Modo Local ativo."; return; }
        if (string.IsNullOrWhiteSpace(key)) { ApiTestResult.Text = "❌ Cole sua API Key."; return; }
        ApiTestResult.Text = "Testando...";
        try
        {
            using var client = new HttpClient { Timeout = TimeSpan.FromSeconds(15) };
            if (prov == "gemini")
            {
                string m = string.IsNullOrWhiteSpace(CfgModel.Text) ? "gemini-3.8-flash" : CfgModel.Text.Trim();
                var r = await client.PostAsync($"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent?key={key}", new StringContent("{\"contents\":[{\"role\":\"user\",\"parts\":[{\"text\":\"OK\"}]}]}", Encoding.UTF8, "application/json"));
                ApiTestResult.Text = r.IsSuccessStatusCode ? $"✅ Gemini conectada ({m})!" : $"❌ HTTP {(int)r.StatusCode}";
            }
            else if (prov == "claude")
            {
                string m = string.IsNullOrWhiteSpace(CfgModel.Text) ? "claude-sonnet-4-20250514" : CfgModel.Text.Trim();
                using var req = new HttpRequestMessage(HttpMethod.Post, "https://api.anthropic.com/v1/messages");
                req.Headers.Add("x-api-key", key); req.Headers.Add("anthropic-version", "2023-06-01");
                req.Content = new StringContent(JsonSerializer.Serialize(new { model = m, max_tokens = 8, messages = new[] { new { role = "user", content = "OK" } } }), Encoding.UTF8, "application/json");
                var r = await client.SendAsync(req);
                ApiTestResult.Text = r.IsSuccessStatusCode ? $"✅ Claude conectada ({m})!" : $"❌ HTTP {(int)r.StatusCode}";
            }
        }
        catch (Exception ex) { ApiTestResult.Text = $"❌ {ex.Message}"; }
    }

    private void OpenControlPanel()
    {
        string path = Path.Combine(AppContext.BaseDirectory, "ControlPanel.xaml");
        if (!File.Exists(path)) return;
        using var xr = XmlReader.Create(path);
        var cpWin = (Window)XamlReader.Load(xr);
        cpWin.Owner = this;

        T? El<T>(string n) where T : class => cpWin.FindName(n) as T;
        var navs = new Dictionary<string, Button?> { ["General"] = El<Button>("CpNavGeneral"), ["Appearance"] = El<Button>("CpNavAppearance"), ["Wellness"] = El<Button>("CpNavWellness"), ["Widgets"] = El<Button>("CpNavWidgets"), ["Accounts"] = El<Button>("CpNavAccounts"), ["System"] = El<Button>("CpNavSystem") };
        var pages = new Dictionary<string, UIElement?> { ["General"] = El<UIElement>("CpPageGeneral"), ["Appearance"] = El<UIElement>("CpPageAppearance"), ["Wellness"] = El<UIElement>("CpPageWellness"), ["Widgets"] = El<UIElement>("CpPageWidgets"), ["Accounts"] = El<UIElement>("CpPageAccounts"), ["System"] = El<UIElement>("CpPageSystem") };
        var blue = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#007AFF"));
        foreach (var k in navs.Keys)
        {
            string keyCopy = k;
            if (navs[k] != null) navs[k]!.Click += (_, _) =>
            {
                foreach (var p in pages.Keys)
                {
                    if (pages[p] != null) pages[p]!.Visibility = p == keyCopy ? Visibility.Visible : Visibility.Collapsed;
                    if (navs[p] != null) navs[p]!.Background = p == keyCopy ? blue : Brushes.Transparent;
                }
            };
        }

        var wSlider = El<Slider>("CpWidthSlider");
        var hSlider = El<Slider>("CpHeightSlider");
        var wVal = El<TextBlock>("CpWidthVal");
        var hVal = El<TextBlock>("CpHeightVal");
        if (wSlider != null) { wSlider.Value = _assistant.Data.Config.NotchWidth; wSlider.ValueChanged += (_, _) => { _assistant.Data.Config.NotchWidth = (int)wSlider.Value; if (wVal != null) wVal.Text = $"{(int)wSlider.Value} px"; if (_mode == IslandMode.Compact) SwitchMode(IslandMode.Compact); }; }
        if (hSlider != null) { hSlider.Value = _assistant.Data.Config.NotchHeight; hSlider.ValueChanged += (_, _) => { _assistant.Data.Config.NotchHeight = (int)hSlider.Value; if (hVal != null) hVal.Text = $"{(int)hSlider.Value} px"; if (_mode == IslandMode.Compact) SwitchMode(IslandMode.Compact); }; }

        var btnSave = El<Button>("CpBtnSaveAll");
        if (btnSave != null) btnSave.Click += (_, _) => { _assistant.SaveData(); ApplyNotchStyle(); ApplyWidgetsVisibility(); ApplyGlobalHotkey(); cpWin.Close(); };
        cpWin.ShowDialog();
    }

    private void Window_PreviewKeyDown(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Escape && _mode == IslandMode.Expanded) { SwitchMode(IslandMode.Compact); e.Handled = true; }
    }

    private void IslandBorder_DragEnter(object sender, DragEventArgs e)
    {
        if (e.Data.GetDataPresent(DataFormats.FileDrop) || e.Data.GetDataPresent(DataFormats.UnicodeText))
        {
            e.Effects = DragDropEffects.Copy;
            DropOverlay.Visibility = Visibility.Visible;
        }
        e.Handled = true;
    }

    private void IslandBorder_Drop(object sender, DragEventArgs e)
    {
        DropOverlay.Visibility = Visibility.Collapsed;
        if (e.Data.GetDataPresent(DataFormats.FileDrop) && e.Data.GetData(DataFormats.FileDrop) is string[] files)
        {
            foreach (var f in files) if (!_shelfPaths.Contains(f)) _shelfPaths.Add(f);
            RebuildShelfUi(); SwitchTab(ExpandedTab.Chat); SwitchMode(IslandMode.Expanded);
        }
        else if (e.Data.GetDataPresent(DataFormats.UnicodeText) && e.Data.GetData(DataFormats.UnicodeText) is string txt)
        {
            SwitchTab(ExpandedTab.Chat); SwitchMode(IslandMode.Expanded); ChatInput.Text = txt.Trim();
        }
        e.Handled = true;
    }

    private void RebuildShelfUi()
    {
        ShelfItems.Children.Clear();
        ShelfBar.Visibility = _shelfPaths.Count > 0 ? Visibility.Visible : Visibility.Collapsed;
        foreach (var path in _shelfPaths.ToList())
        {
            var pill = new Border { Background = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#1CFFFFFF")), CornerRadius = new CornerRadius(10), Padding = new Thickness(8, 4, 8, 4), Margin = new Thickness(0, 0, 6, 0), Cursor = Cursors.Hand };
            pill.Child = new TextBlock { Text = Path.GetFileName(path), Foreground = Brushes.White, FontSize = 11.5 };
            pill.MouseLeftButtonUp += (_, _) => { try { Process.Start(new ProcessStartInfo(path) { UseShellExecute = true }); } catch { } };
            ShelfItems.Children.Add(pill);
        }
    }
}

public sealed class CornerRadiusAnimation : AnimationTimeline
{
    public CornerRadius? From { get; set; }
    public CornerRadius? To { get; set; }
    public IEasingFunction? EasingFunction { get; set; }
    public CornerRadiusAnimation() { }
    public CornerRadiusAnimation(CornerRadius toValue, Duration duration) { To = toValue; Duration = duration; }
    public override Type TargetPropertyType => typeof(CornerRadius);
    protected override Freezable CreateInstanceCore() => new CornerRadiusAnimation();
    public override object GetCurrentValue(object defaultOriginValue, object defaultDestinationValue, AnimationClock clock)
    {
        var f = From ?? (CornerRadius)defaultOriginValue;
        var t = To ?? (CornerRadius)defaultDestinationValue;
        double p = clock.CurrentProgress ?? 0.0;
        if (EasingFunction != null) p = EasingFunction.Ease(p);
        return new CornerRadius(f.TopLeft + (t.TopLeft - f.TopLeft) * p, f.TopRight + (t.TopRight - f.TopRight) * p, f.BottomRight + (t.BottomRight - f.BottomRight) * p, f.BottomLeft + (t.BottomLeft - f.BottomLeft) * p);
    }
}
