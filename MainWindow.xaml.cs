using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Shapes;
using System.Windows.Threading;
using IlhaDinamica.Services;
using Path = System.IO.Path;

namespace IlhaDinamica;

public partial class MainWindow : Window
{
    private enum IslandMode { Compact, Activity, Expanded }
    private enum ExpandedTab { Dashboard, Chat, Settings }

    private readonly SystemMonitor _monitor = new();
    private readonly AssistantService _assistant;
    private readonly DispatcherTimer _tickTimer = new() { Interval = TimeSpan.FromSeconds(1) };

    private IslandMode _mode = IslandMode.Compact;
    private ExpandedTab _tab = ExpandedTab.Dashboard;
    private int _timerTotal;
    private int _timerRemaining;
    private bool _timerRunning;
    private string _timerLabel = "Timer";
    private bool _isSending;
    private readonly List<string> _shelfPaths = new();
    private int _saveTickCounter;

    public MainWindow()
    {
        InitializeComponent();
        _assistant = new AssistantService(_monitor);
    }

    private void Window_Loaded(object sender, RoutedEventArgs e)
    {
        Left = (SystemParameters.PrimaryScreenWidth - Width) / 2.0;
        Top = 0;

        StartOrbRotation(CompactOrbSpin, 4.5);
        StartOrbRotation(ActivityOrbSpin, 2.5);
        StartOrbRotation(HeaderOrbSpin, 4.5);

        ApplyConfigToUi();
        AddMessage("assistant", $"Olá! Eu sou {_assistant.Data.Config.AssistantName}. Use o Dashboard para acompanhar seu PC e consumo de IA, ou converse comigo aqui.");

        _tickTimer.Tick += TickTimer_Tick;
        _tickTimer.Start();
        UpdateLiveStatus();
    }

    private static void StartOrbRotation(RotateTransform target, double seconds)
    {
        var anim = new DoubleAnimation(0, 360, TimeSpan.FromSeconds(seconds))
        {
            RepeatBehavior = RepeatBehavior.Forever
        };
        target.BeginAnimation(RotateTransform.AngleProperty, anim);
    }

    private void ApplyConfigToUi()
    {
        var cfg = _assistant.Data.Config;
        CfgName.Text = cfg.AssistantName;
        CfgApiKey.Password = cfg.ApiKey;
        CfgModel.Text = cfg.Model;
        CfgBaseUrl.Text = cfg.OpenAiBaseUrl;

        foreach (ComboBoxItem item in CfgTheme.Items)
        {
            if (item.Tag?.ToString() == cfg.Theme)
            {
                CfgTheme.SelectedItem = item;
                break;
            }
        }

        foreach (ComboBoxItem item in CfgProvider.Items)
        {
            if (item.Tag?.ToString() == cfg.Provider)
            {
                CfgProvider.SelectedItem = item;
                break;
            }
        }
        ApplyTheme(cfg.Theme);
        UpdateSettingsVisibility();
    }

    private void ApplyTheme(string theme)
    {
        string bgHex, borderHex, aurora1, aurora2, orb1, orb2, orb3;
        string name = _assistant.Data.Config.AssistantName;

        switch (theme)
        {
            case "christmas":
                bgHex = "#F5081A12";
                borderHex = "#55FBBF24";
                aurora1 = "#45DC2626";
                aurora2 = "#2216A34A";
                orb1 = "#EF4444";
                orb2 = "#FBBF24";
                orb3 = "#22C55E";
                CompactLabel.Text = $"{name} 🎄";
                AssistantTitle.Text = $"{name} 🎄";
                break;

            case "cyber":
                bgHex = "#F5060B18";
                borderHex = "#5022D3EE";
                aurora1 = "#4022D3EE";
                aurora2 = "#2010B981";
                orb1 = "#22D3EE";
                orb2 = "#3B82F6";
                orb3 = "#10B981";
                CompactLabel.Text = name;
                AssistantTitle.Text = name;
                break;

            default:
                bgHex = "#F509090C";
                borderHex = "#22FFFFFF";
                aurora1 = "#388B5CF6";
                aurora2 = "#1838BDF8";
                orb1 = "#38BDF8";
                orb2 = "#8B5CF6";
                orb3 = "#EC4899";
                CompactLabel.Text = name;
                AssistantTitle.Text = name;
                break;
        }

        var bgBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString(bgHex));
        IslandBorder.Background = bgBrush;
        LeftNotchEar.Fill = bgBrush;
        RightNotchEar.Fill = bgBrush;
        IslandBorder.BorderBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString(borderHex));

        var aurora = new RadialGradientBrush
        {
            Center = new Point(0.5, 0),
            GradientOrigin = new Point(0.5, 0),
            RadiusX = 0.7,
            RadiusY = 1
        };
        aurora.GradientStops.Add(new GradientStop((Color)ColorConverter.ConvertFromString(aurora1), 0));
        aurora.GradientStops.Add(new GradientStop((Color)ColorConverter.ConvertFromString(aurora2), 0.5));
        aurora.GradientStops.Add(new GradientStop(Colors.Transparent, 1));
        AuroraGlow.Background = aurora;

        UpdateOrbBrush(CompactOrbBrush, orb1, orb2, orb3);
        UpdateOrbBrush(ActivityOrbBrush, orb1, orb2, orb3);
        UpdateOrbBrush(HeaderOrbBrush, orb1, orb2, orb3);
    }

    private static void UpdateOrbBrush(LinearGradientBrush brush, string c1, string c2, string c3)
    {
        if (brush.GradientStops.Count >= 3)
        {
            brush.GradientStops[0].Color = (Color)ColorConverter.ConvertFromString(c1);
            brush.GradientStops[1].Color = (Color)ColorConverter.ConvertFromString(c2);
            brush.GradientStops[2].Color = (Color)ColorConverter.ConvertFromString(c3);
        }
    }

    private void TickTimer_Tick(object? sender, EventArgs e)
    {
        _assistant.AddScreenSecond();
        _saveTickCounter++;
        if (_saveTickCounter >= 30)
        {
            _saveTickCounter = 0;
            _assistant.SaveData();
        }

        if (_timerRunning && _timerRemaining > 0)
        {
            _timerRemaining--;
            if (_timerRemaining == 0)
            {
                _timerRunning = false;
                AddMessage("assistant", $"⏰ {_timerLabel} finalizado!");
                if (_mode == IslandMode.Activity)
                    SwitchMode(IslandMode.Compact);
            }
        }
        UpdateLiveStatus();
    }

    private void UpdateLiveStatus()
    {
        var now = DateTime.Now;
        CompactClock.Text = now.ToString("HH:mm");
        var stats = _monitor.GetStats();
        SysBadge.Text = $"CPU {stats.CpuPercent}% · RAM {stats.RamPercent}%";

        // Update Dashboard Bento Cards
        DashClock.Text = now.ToString("HH:mm");
        DashDate.Text = now.ToString("dddd · dd MMM yyyy", new CultureInfo("pt-BR"));

        var todayKey = now.ToString("yyyy-MM-dd");
        long secToday = _assistant.Data.DailyScreenSeconds.GetValueOrDefault(todayKey);
        var ts = TimeSpan.FromSeconds(secToday);
        DashScreenTime.Text = ts.TotalHours >= 1 ? $"{(int)ts.TotalHours}h {ts.Minutes}m" : $"{ts.Minutes}m {ts.Seconds}s";

        // Gauges
        CpuGaugeTxt.Text = $"{(int)Math.Round(stats.CpuPercent)}";
        RamGaugeTxt.Text = $"{stats.RamPercent}";
        DiskGaugeTxt.Text = $"{stats.DiskPercent}";
        CpuArc.Data = BuildArcGeometry(stats.CpuPercent, 42, 4);
        RamArc.Data = BuildArcGeometry(stats.RamPercent, 42, 4);
        DiskArc.Data = BuildArcGeometry(stats.DiskPercent, 42, 4);

        // Battery
        if (stats.BatteryPercent.HasValue)
        {
            DashBatteryPct.Text = $"{stats.BatteryPercent}%";
            DashBatterySub.Text = stats.Charging ? "carregando" : "na bateria";
            DashBatteryBar.Width = Math.Max(6, 175 * (stats.BatteryPercent.Value / 100.0));
        }
        else
        {
            DashBatteryPct.Text = "AC";
            DashBatterySub.Text = "Desktop AC";
            DashBatteryBar.Width = 175;
        }

        // AI Usage
        long totalTokens = _assistant.GetTotalTokens();
        DashAiTokens.Text = FormatTokens(totalTokens);
        var tools = _assistant.DetectInstalledAiTools();
        DashAiHeader.Text = tools.Count > 0 ? $"<> {string.Join(" · ", tools.Take(2)).ToUpperInvariant()}" : "<> IA TOKENS";
        DashAiSub.Text = $"{_assistant.GetStreakDays()} day streak · {FormatTokens(_assistant.Data.DailyTokens.GetValueOrDefault(todayKey))} hoje";

        Update7DayBars(ScreenBars, _assistant.Data.DailyScreenSeconds, "#A78BFA");
        Update7DayBars(AiBars, _assistant.Data.DailyTokens, "#FB923C");

        // Activity Timer
        if (_timerRemaining > 0)
        {
            ActivityTitle.Text = _timerLabel;
            ActivityTime.Text = TimeSpan.FromSeconds(_timerRemaining).ToString(@"mm\:ss");
            TxtTimerToggle.Text = _timerRunning ? "⏸" : "▶";
            double ratio = _timerTotal > 0 ? (double)_timerRemaining / _timerTotal : 0;
            ActivityProgressFill.Width = Math.Max(4, 175 * ratio);

            if (_mode == IslandMode.Compact)
                SwitchMode(IslandMode.Activity);
        }
        else if (_mode == IslandMode.Activity)
        {
            SwitchMode(IslandMode.Compact);
        }
    }

    private static string FormatTokens(long tokens)
    {
        if (tokens >= 1_000_000) return $"{tokens / 1_000_000.0:F1}M";
        if (tokens >= 1_000) return $"{tokens / 1_000.0:F1}K";
        return tokens.ToString();
    }

    private static void Update7DayBars(StackPanel panel, Dictionary<string, long> map, string hexColor)
    {
        var values = new long[7];
        long max = 1;
        for (int i = 0; i < 7; i++)
        {
            var key = DateTime.Now.AddDays(-(6 - i)).ToString("yyyy-MM-dd");
            values[i] = map.GetValueOrDefault(key);
            if (values[i] > max) max = values[i];
        }

        panel.Children.Clear();
        var brush = new SolidColorBrush((Color)ColorConverter.ConvertFromString(hexColor));
        for (int i = 0; i < 7; i++)
        {
            double h = values[i] == 0 ? 3 : Math.Max(4, 18.0 * values[i] / max);
            panel.Children.Add(new Border
            {
                Width = 18,
                Height = h,
                CornerRadius = new CornerRadius(2.5),
                Background = brush,
                Opacity = values[i] == 0 ? 0.25 : 0.9,
                Margin = new Thickness(2, 0, 2, 0),
                VerticalAlignment = VerticalAlignment.Bottom
            });
        }
    }

    private static Geometry BuildArcGeometry(double percent, double size, double stroke)
    {
        percent = Math.Clamp(percent, 0, 99.9);
        if (percent <= 0.5) return Geometry.Empty;

        double r = (size - stroke) / 2.0;
        double cx = size / 2.0;
        double cy = size / 2.0;
        double angle = (percent / 100.0) * 2.0 * Math.PI;

        double startX = cx;
        double startY = cy - r;
        double endX = cx + r * Math.Sin(angle);
        double endY = cy - r * Math.Cos(angle);

        bool largeArc = percent > 50.0;
        var fig = new PathFigure { StartPoint = new Point(startX, startY) };
        fig.Segments.Add(new ArcSegment(new Point(endX, endY), new Size(r, r), 0, largeArc, SweepDirection.Clockwise, true));
        return new PathGeometry(new[] { fig });
    }

    private void SwitchMode(IslandMode target)
    {
        if (target != IslandMode.Expanded && _timerRemaining > 0)
            target = IslandMode.Activity;

        _mode = target;

        double targetW, targetH, targetRadius;
        switch (target)
        {
            case IslandMode.Expanded:
                targetW = _tab == ExpandedTab.Dashboard ? 670 : 500;
                targetH = _tab == ExpandedTab.Dashboard ? 340 : 470;
                targetRadius = 26;
                CompactView.Visibility = Visibility.Collapsed;
                ActivityView.Visibility = Visibility.Collapsed;
                ExpandedView.Visibility = Visibility.Visible;
                AuroraGlow.BeginAnimation(OpacityProperty, new DoubleAnimation(1, TimeSpan.FromMilliseconds(300)));
                break;

            case IslandMode.Activity:
                targetW = 326;
                targetH = 44;
                targetRadius = 22;
                ExpandedView.Visibility = Visibility.Collapsed;
                CompactView.Visibility = Visibility.Collapsed;
                ActivityView.Visibility = Visibility.Visible;
                AuroraGlow.BeginAnimation(OpacityProperty, new DoubleAnimation(0, TimeSpan.FromMilliseconds(200)));
                break;

            default:
                targetW = 206;
                targetH = 34;
                targetRadius = 18;
                ExpandedView.Visibility = Visibility.Collapsed;
                ActivityView.Visibility = Visibility.Collapsed;
                CompactView.Visibility = Visibility.Visible;
                AuroraGlow.BeginAnimation(OpacityProperty, new DoubleAnimation(0, TimeSpan.FromMilliseconds(200)));
                break;
        }

        IEasingFunction ease = target == IslandMode.Expanded
            ? new BackEase { EasingMode = EasingMode.EaseOut, Amplitude = 0.2 }
            : new CubicEase { EasingMode = EasingMode.EaseOut };

        var dur = TimeSpan.FromMilliseconds(target == IslandMode.Expanded ? 340 : 260);

        IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(targetW, dur) { EasingFunction = ease });
        IslandBorder.BeginAnimation(HeightProperty, new DoubleAnimation(targetH, dur) { EasingFunction = ease });
        IslandBorder.BeginAnimation(Border.CornerRadiusProperty, new CornerRadiusAnimation(new CornerRadius(0, 0, targetRadius, targetRadius), dur) { EasingFunction = ease });
    }

    private void SwitchTab(ExpandedTab tab)
    {
        _tab = tab;
        DashboardPanel.Visibility = tab == ExpandedTab.Dashboard ? Visibility.Visible : Visibility.Collapsed;
        ChatPanel.Visibility = tab == ExpandedTab.Chat ? Visibility.Visible : Visibility.Collapsed;
        SettingsPanel.Visibility = tab == ExpandedTab.Settings ? Visibility.Visible : Visibility.Collapsed;

        NavDashboardBtn.Background = tab == ExpandedTab.Dashboard ? new SolidColorBrush((Color)ColorConverter.ConvertFromString("#1EFFFFFF")) : Brushes.Transparent;
        NavChatBtn.Background = tab == ExpandedTab.Chat ? new SolidColorBrush((Color)ColorConverter.ConvertFromString("#1EFFFFFF")) : Brushes.Transparent;
        NavSettingsBtn.Background = tab == ExpandedTab.Settings ? new SolidColorBrush((Color)ColorConverter.ConvertFromString("#1EFFFFFF")) : Brushes.Transparent;

        if (_mode == IslandMode.Expanded)
            SwitchMode(IslandMode.Expanded);

        if (tab == ExpandedTab.Chat)
            Dispatcher.BeginInvoke(() => ChatInput.Focus(), DispatcherPriority.Input);
    }

    private void NavDashboard_Click(object sender, RoutedEventArgs e) => SwitchTab(ExpandedTab.Dashboard);
    private void NavChat_Click(object sender, RoutedEventArgs e) => SwitchTab(ExpandedTab.Chat);
    private void NavSettings_Click(object sender, RoutedEventArgs e) => SwitchTab(ExpandedTab.Settings);
    private void AiCard_Click(object sender, MouseButtonEventArgs e) => SwitchTab(ExpandedTab.Chat);

    private void IslandBorder_MouseEnter(object sender, MouseEventArgs e)
    {
        if (_mode == IslandMode.Compact)
        {
            var ease = new BackEase { EasingMode = EasingMode.EaseOut, Amplitude = 0.3 };
            IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(222, TimeSpan.FromMilliseconds(220)) { EasingFunction = ease });
        }
    }

    private void IslandBorder_MouseLeave(object sender, MouseEventArgs e)
    {
        if (_mode == IslandMode.Compact)
        {
            var ease = new CubicEase { EasingMode = EasingMode.EaseOut };
            IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(206, TimeSpan.FromMilliseconds(220)) { EasingFunction = ease });
        }
    }

    private void CompactView_Click(object sender, MouseButtonEventArgs e) => SwitchMode(IslandMode.Expanded);
    private void BtnCollapse_Click(object sender, RoutedEventArgs e) => SwitchMode(IslandMode.Compact);
    private void BtnClose_Click(object sender, RoutedEventArgs e)
    {
        _assistant.SaveData();
        Close();
    }

    private void BtnTimerToggle_Click(object sender, RoutedEventArgs e)
    {
        if (_timerRemaining > 0)
        {
            _timerRunning = !_timerRunning;
            UpdateLiveStatus();
        }
    }

    private void BtnTimerStop_Click(object sender, RoutedEventArgs e)
    {
        _timerRunning = false;
        _timerRemaining = 0;
        _timerTotal = 0;
        UpdateLiveStatus();
    }

    // Quick Launch Actions
    private async void QuickClean_Click(object sender, RoutedEventArgs e)
    {
        SwitchTab(ExpandedTab.Chat);
        await SendMessageAsync("limpar pc");
    }

    private async void QuickPomodoro_Click(object sender, RoutedEventArgs e)
    {
        SwitchTab(ExpandedTab.Chat);
        await SendMessageAsync("pomodoro");
    }

    private void QuickCalc_Click(object sender, RoutedEventArgs e)
    {
        try { Process.Start(new ProcessStartInfo("calc.exe") { UseShellExecute = true }); } catch { }
    }

    private void QuickExplorer_Click(object sender, RoutedEventArgs e)
    {
        try { Process.Start(new ProcessStartInfo("explorer.exe") { UseShellExecute = true }); } catch { }
    }

    private TextBlock AddMessage(string role, string text)
    {
        bool isUser = role == "user";
        var bubble = new Border
        {
            MaxWidth = 390,
            HorizontalAlignment = isUser ? HorizontalAlignment.Right : HorizontalAlignment.Left,
            Margin = new Thickness(0, 0, 0, 8),
            Padding = new Thickness(12, 8, 12, 8),
            CornerRadius = isUser ? new CornerRadius(16, 16, 4, 16) : new CornerRadius(16, 16, 16, 4),
            BorderThickness = isUser ? new Thickness(0) : new Thickness(1),
            BorderBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#16FFFFFF"))
        };

        if (isUser)
        {
            bubble.Background = new LinearGradientBrush(
                (Color)ColorConverter.ConvertFromString("#7C3AED"),
                (Color)ColorConverter.ConvertFromString("#4F46E5"),
                45);
        }
        else
        {
            bubble.Background = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#12FFFFFF"));
        }

        var tb = new TextBlock
        {
            Text = text,
            Foreground = new SolidColorBrush(isUser ? Colors.White : (Color)ColorConverter.ConvertFromString("#E4E4E7")),
            FontSize = 13,
            TextWrapping = TextWrapping.Wrap,
            LineHeight = 19
        };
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
            UpdateLiveStatus();

            if (resp.StartTimerSeconds.HasValue)
            {
                _timerTotal = resp.StartTimerSeconds.Value;
                _timerRemaining = _timerTotal;
                _timerLabel = resp.TimerLabel ?? "Timer";
                _timerRunning = true;
                UpdateLiveStatus();
            }
            else if (resp.StopTimer)
            {
                _timerRunning = false;
                _timerRemaining = 0;
                _timerTotal = 0;
                UpdateLiveStatus();
            }
        }
        catch (Exception ex)
        {
            replyTb.Text = $"Erro: {ex.Message}";
        }
        finally
        {
            _isSending = false;
        }
    }

    private async void BtnSend_Click(object sender, RoutedEventArgs e) => await SendMessageAsync(ChatInput.Text);

    private async void ChatInput_KeyDown(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Enter)
        {
            e.Handled = true;
            await SendMessageAsync(ChatInput.Text);
        }
    }

    private void ChatInput_TextChanged(object sender, TextChangedEventArgs e)
    {
        InputPlaceholder.Visibility = string.IsNullOrEmpty(ChatInput.Text) ? Visibility.Visible : Visibility.Collapsed;
    }

    private async void QuickChip_Click(object sender, RoutedEventArgs e)
    {
        if (sender is Button btn && btn.Tag is string cmd)
            await SendMessageAsync(cmd);
    }

    private void BtnCancelSettings_Click(object sender, RoutedEventArgs e) => SwitchTab(ExpandedTab.Dashboard);

    private void CfgTheme_SelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        if (CfgTheme.SelectedItem is ComboBoxItem item && item.Tag is string theme)
            ApplyTheme(theme);
    }

    private void CfgProvider_SelectionChanged(object sender, SelectionChangedEventArgs e) => UpdateSettingsVisibility();

    private void UpdateSettingsVisibility()
    {
        if (CfgProvider.SelectedItem is not ComboBoxItem item) return;
        string prov = item.Tag?.ToString() ?? "local";
        ApiKeyGroup.Visibility = prov == "local" ? Visibility.Collapsed : Visibility.Visible;
        BaseUrlGroup.Visibility = prov == "openai" ? Visibility.Visible : Visibility.Collapsed;

        if (prov == "gemini" && string.IsNullOrWhiteSpace(CfgModel.Text))
            CfgModel.Text = "gemini-3.8-flash";
        else if (prov == "openai" && (string.IsNullOrWhiteSpace(CfgModel.Text) || CfgModel.Text.StartsWith("gemini")))
            CfgModel.Text = "gpt-4o-mini";
    }

    private void BtnSaveSettings_Click(object sender, RoutedEventArgs e)
    {
        string prov = (CfgProvider.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "local";
        string theme = (CfgTheme.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "default";
        _assistant.Data.Config.AssistantName = string.IsNullOrWhiteSpace(CfgName.Text) ? "Sauron" : CfgName.Text.Trim();
        _assistant.Data.Config.Theme = theme;
        _assistant.Data.Config.Provider = prov;
        _assistant.Data.Config.ApiKey = CfgApiKey.Password.Trim();
        _assistant.Data.Config.Model = CfgModel.Text.Trim();
        _assistant.Data.Config.OpenAiBaseUrl = string.IsNullOrWhiteSpace(CfgBaseUrl.Text) ? "https://api.openai.com/v1" : CfgBaseUrl.Text.Trim();
        _assistant.SaveData();

        ApplyTheme(theme);
        SwitchTab(ExpandedTab.Chat);
        AddMessage("assistant", $"Configurações salvas! Motor: {prov.ToUpperInvariant()} · Tema: {theme}.");
    }

    private void BtnClearChat_Click(object sender, RoutedEventArgs e)
    {
        _assistant.ClearHistory();
        ChatMessages.Children.Clear();
        AddMessage("assistant", "Histórico limpo. Como posso ajudar?");
        SwitchTab(ExpandedTab.Chat);
    }

    private void Window_PreviewKeyDown(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Escape && _mode == IslandMode.Expanded)
        {
            SwitchMode(IslandMode.Compact);
            e.Handled = true;
        }
    }

    // --- Drag & Drop (Notchfy Shelf) ---

    private void IslandBorder_DragEnter(object sender, DragEventArgs e)
    {
        if (e.Data.GetDataPresent(DataFormats.FileDrop) || e.Data.GetDataPresent(DataFormats.UnicodeText))
        {
            e.Effects = DragDropEffects.Copy;
            DropOverlay.Visibility = Visibility.Visible;
            if (_mode == IslandMode.Compact)
            {
                var ease = new BackEase { EasingMode = EasingMode.EaseOut, Amplitude = 0.25 };
                IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(256, TimeSpan.FromMilliseconds(200)) { EasingFunction = ease });
                IslandBorder.BeginAnimation(HeightProperty, new DoubleAnimation(74, TimeSpan.FromMilliseconds(200)) { EasingFunction = ease });
            }
        }
        else
        {
            e.Effects = DragDropEffects.None;
        }
        e.Handled = true;
    }

    private void IslandBorder_DragOver(object sender, DragEventArgs e)
    {
        e.Effects = (e.Data.GetDataPresent(DataFormats.FileDrop) || e.Data.GetDataPresent(DataFormats.UnicodeText))
            ? DragDropEffects.Copy
            : DragDropEffects.None;
        e.Handled = true;
    }

    private void IslandBorder_DragLeave(object sender, DragEventArgs e)
    {
        DropOverlay.Visibility = Visibility.Collapsed;
        if (_mode == IslandMode.Compact)
        {
            var ease = new CubicEase { EasingMode = EasingMode.EaseOut };
            IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(206, TimeSpan.FromMilliseconds(200)) { EasingFunction = ease });
            IslandBorder.BeginAnimation(HeightProperty, new DoubleAnimation(34, TimeSpan.FromMilliseconds(200)) { EasingFunction = ease });
        }
    }

    private void IslandBorder_Drop(object sender, DragEventArgs e)
    {
        DropOverlay.Visibility = Visibility.Collapsed;

        if (e.Data.GetDataPresent(DataFormats.FileDrop) && e.Data.GetData(DataFormats.FileDrop) is string[] files && files.Length > 0)
        {
            int added = 0;
            foreach (var path in files)
            {
                if (!_shelfPaths.Contains(path, StringComparer.OrdinalIgnoreCase))
                {
                    _shelfPaths.Add(path);
                    added++;
                }
            }
            RebuildShelfUi();
            SwitchTab(ExpandedTab.Chat);
            SwitchMode(IslandMode.Expanded);
            if (added > 0)
                AddMessage("assistant", $"📎 {added} {(added == 1 ? "item fixado" : "itens fixados")} na bandeja. Clique para abrir ou arraste para fora.");
        }
        else if (e.Data.GetDataPresent(DataFormats.UnicodeText) && e.Data.GetData(DataFormats.UnicodeText) is string droppedText && !string.IsNullOrWhiteSpace(droppedText))
        {
            SwitchTab(ExpandedTab.Chat);
            SwitchMode(IslandMode.Expanded);
            ChatInput.Text = droppedText.Trim();
            ChatInput.CaretIndex = ChatInput.Text.Length;
        }
        e.Handled = true;
    }

    private void RebuildShelfUi()
    {
        ShelfItems.Children.Clear();
        ShelfBar.Visibility = _shelfPaths.Count > 0 ? Visibility.Visible : Visibility.Collapsed;

        foreach (var path in _shelfPaths.ToList())
        {
            var name = Path.GetFileName(path);
            if (string.IsNullOrEmpty(name)) name = path;

            var pill = new Border
            {
                Background = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#1CFFFFFF")),
                BorderBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#2AFFFFFF")),
                BorderThickness = new Thickness(1),
                CornerRadius = new CornerRadius(10),
                Padding = new Thickness(8, 4, 6, 4),
                Margin = new Thickness(0, 0, 6, 0),
                Cursor = Cursors.Hand,
                ToolTip = path
            };

            var row = new StackPanel { Orientation = Orientation.Horizontal };
            var label = new TextBlock
            {
                Text = (Directory.Exists(path) ? "📁 " : "📄 ") + (name.Length > 18 ? name[..16] + "…" : name),
                Foreground = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#E4E4E7")),
                FontSize = 11.5,
                VerticalAlignment = VerticalAlignment.Center
            };
            label.MouseLeftButtonUp += (_, _) =>
            {
                try { Process.Start(new ProcessStartInfo(path) { UseShellExecute = true }); } catch { }
            };

            pill.MouseMove += (_, ev) =>
            {
                if (ev.LeftButton == MouseButtonState.Pressed)
                {
                    var data = new DataObject(DataFormats.FileDrop, new[] { path });
                    DragDrop.DoDragDrop(pill, data, DragDropEffects.Copy);
                }
            };

            var removeBtn = new Button
            {
                Content = "×",
                Background = Brushes.Transparent,
                Foreground = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#A1A1AA")),
                BorderThickness = new Thickness(0),
                FontSize = 13,
                Margin = new Thickness(6, -1, 0, 0),
                Padding = new Thickness(2, 0, 2, 0),
                Cursor = Cursors.Hand
            };
            removeBtn.Click += (_, _) =>
            {
                _shelfPaths.Remove(path);
                RebuildShelfUi();
            };

            row.Children.Add(label);
            row.Children.Add(removeBtn);
            pill.Child = row;
            ShelfItems.Children.Add(pill);
        }
    }

    private void BtnClearShelf_Click(object sender, RoutedEventArgs e)
    {
        _shelfPaths.Clear();
        RebuildShelfUi();
    }
}

public sealed class CornerRadiusAnimation : AnimationTimeline
{
    public CornerRadius? From { get; set; }
    public CornerRadius? To { get; set; }
    public IEasingFunction? EasingFunction { get; set; }

    public CornerRadiusAnimation() { }

    public CornerRadiusAnimation(CornerRadius toValue, Duration duration)
    {
        To = toValue;
        Duration = duration;
    }

    public override Type TargetPropertyType => typeof(CornerRadius);

    protected override Freezable CreateInstanceCore() => new CornerRadiusAnimation();

    public override object GetCurrentValue(object defaultOriginValue, object defaultDestinationValue, AnimationClock animationClock)
    {
        var fromVal = From ?? (CornerRadius)defaultOriginValue;
        var toVal = To ?? (CornerRadius)defaultDestinationValue;
        double progress = animationClock.CurrentProgress ?? 0.0;
        if (EasingFunction != null)
            progress = EasingFunction.Ease(progress);

        return new CornerRadius(
            fromVal.TopLeft + (toVal.TopLeft - fromVal.TopLeft) * progress,
            fromVal.TopRight + (toVal.TopRight - fromVal.TopRight) * progress,
            fromVal.BottomRight + (toVal.BottomRight - fromVal.BottomRight) * progress,
            fromVal.BottomLeft + (toVal.BottomLeft - fromVal.BottomLeft) * progress);
    }
}
