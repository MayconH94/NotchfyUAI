using System.Diagnostics;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Threading;
using IlhaDinamica.Services;

namespace IlhaDinamica;

public partial class MainWindow : Window
{
    private enum IslandMode { Compact, Activity, Expanded }

    private readonly SystemMonitor _monitor = new();
    private readonly AssistantService _assistant;
    private readonly DispatcherTimer _tickTimer = new() { Interval = TimeSpan.FromSeconds(1) };

    private IslandMode _mode = IslandMode.Compact;
    private int _timerTotal;
    private int _timerRemaining;
    private bool _timerRunning;
    private string _timerLabel = "Timer";
    private bool _isSending;
    private readonly List<string> _shelfPaths = new();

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
        AddMessage("assistant", $"Olá! Sou a {_assistant.Data.Config.AssistantName}. Rodando nativamente em .NET 8 WPF — sem travamentos e com transparência real.");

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
        CompactLabel.Text = cfg.AssistantName;
        AssistantTitle.Text = cfg.AssistantName;
        CfgName.Text = cfg.AssistantName;
        CfgApiKey.Password = cfg.ApiKey;
        CfgModel.Text = cfg.Model;
        CfgBaseUrl.Text = cfg.OpenAiBaseUrl;

        foreach (ComboBoxItem item in CfgProvider.Items)
        {
            if (item.Tag?.ToString() == cfg.Provider)
            {
                CfgProvider.SelectedItem = item;
                break;
            }
        }
        UpdateSettingsVisibility();
    }

    private void TickTimer_Tick(object? sender, EventArgs e)
    {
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
        CompactClock.Text = DateTime.Now.ToString("HH:mm");
        var stats = _monitor.GetStats();
        SysBadge.Text = $"CPU {stats.CpuPercent}% · RAM {stats.RamPercent}%";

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

    private void SwitchMode(IslandMode target)
    {
        if (target != IslandMode.Expanded && _timerRemaining > 0)
            target = IslandMode.Activity;

        _mode = target;

        double targetW, targetH, targetRadius;
        switch (target)
        {
            case IslandMode.Expanded:
                targetW = 436;
                targetH = 510;
                targetRadius = 26;
                CompactView.Visibility = Visibility.Collapsed;
                ActivityView.Visibility = Visibility.Collapsed;
                ExpandedView.Visibility = Visibility.Visible;
                AuroraGlow.BeginAnimation(OpacityProperty, new DoubleAnimation(1, TimeSpan.FromMilliseconds(300)));
                Dispatcher.BeginInvoke(() => ChatInput.Focus(), DispatcherPriority.Input);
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
            ? new BackEase { EasingMode = EasingMode.EaseOut, Amplitude = 0.25 }
            : new CubicEase { EasingMode = EasingMode.EaseOut };

        var dur = TimeSpan.FromMilliseconds(target == IslandMode.Expanded ? 360 : 280);

        IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(targetW, dur) { EasingFunction = ease });
        IslandBorder.BeginAnimation(HeightProperty, new DoubleAnimation(targetH, dur) { EasingFunction = ease });

        var cornerAnim = new CornerRadiusAnimation(new CornerRadius(0, 0, targetRadius, targetRadius), dur) { EasingFunction = ease };
        IslandBorder.BeginAnimation(Border.CornerRadiusProperty, cornerAnim);
    }

    private void IslandBorder_MouseEnter(object sender, MouseEventArgs e)
    {
        if (_mode == IslandMode.Compact)
        {
            var ease = new BackEase { EasingMode = EasingMode.EaseOut, Amplitude = 0.3 };
            IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(222, TimeSpan.FromMilliseconds(220)) { EasingFunction = ease });
            IslandBorder.BorderBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#708B5CF6"));
        }
    }

    private void IslandBorder_MouseLeave(object sender, MouseEventArgs e)
    {
        if (_mode == IslandMode.Compact)
        {
            var ease = new CubicEase { EasingMode = EasingMode.EaseOut };
            IslandBorder.BeginAnimation(WidthProperty, new DoubleAnimation(206, TimeSpan.FromMilliseconds(220)) { EasingFunction = ease });
            IslandBorder.BorderBrush = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#22FFFFFF"));
        }
    }

    private void CompactView_Click(object sender, MouseButtonEventArgs e) => SwitchMode(IslandMode.Expanded);
    private void BtnCollapse_Click(object sender, RoutedEventArgs e) => SwitchMode(IslandMode.Compact);
    private void BtnClose_Click(object sender, RoutedEventArgs e) => Close();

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

    private TextBlock AddMessage(string role, string text)
    {
        bool isUser = role == "user";
        var bubble = new Border
        {
            MaxWidth = 345,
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

    private void BtnSettings_Click(object sender, RoutedEventArgs e)
    {
        bool showSettings = SettingsPanel.Visibility != Visibility.Visible;
        ChatPanel.Visibility = showSettings ? Visibility.Collapsed : Visibility.Visible;
        SettingsPanel.Visibility = showSettings ? Visibility.Visible : Visibility.Collapsed;
    }

    private void BtnCancelSettings_Click(object sender, RoutedEventArgs e)
    {
        SettingsPanel.Visibility = Visibility.Collapsed;
        ChatPanel.Visibility = Visibility.Visible;
    }

    private void CfgProvider_SelectionChanged(object sender, SelectionChangedEventArgs e) => UpdateSettingsVisibility();

    private void UpdateSettingsVisibility()
    {
        if (CfgProvider.SelectedItem is not ComboBoxItem item) return;
        string prov = item.Tag?.ToString() ?? "local";
        ApiKeyGroup.Visibility = prov == "local" ? Visibility.Collapsed : Visibility.Visible;
        BaseUrlGroup.Visibility = prov == "openai" ? Visibility.Visible : Visibility.Collapsed;

        if (prov == "gemini" && string.IsNullOrWhiteSpace(CfgModel.Text))
            CfgModel.Text = "gemini-2.5-flash";
        else if (prov == "openai" && (string.IsNullOrWhiteSpace(CfgModel.Text) || CfgModel.Text.StartsWith("gemini")))
            CfgModel.Text = "gpt-4o-mini";
    }

    private void BtnSaveSettings_Click(object sender, RoutedEventArgs e)
    {
        string prov = (CfgProvider.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "local";
        _assistant.Data.Config.AssistantName = string.IsNullOrWhiteSpace(CfgName.Text) ? "Aura" : CfgName.Text.Trim();
        _assistant.Data.Config.Provider = prov;
        _assistant.Data.Config.ApiKey = CfgApiKey.Password.Trim();
        _assistant.Data.Config.Model = CfgModel.Text.Trim();
        _assistant.Data.Config.OpenAiBaseUrl = string.IsNullOrWhiteSpace(CfgBaseUrl.Text) ? "https://api.openai.com/v1" : CfgBaseUrl.Text.Trim();
        _assistant.SaveData();

        CompactLabel.Text = _assistant.Data.Config.AssistantName;
        AssistantTitle.Text = _assistant.Data.Config.AssistantName;
        SettingsPanel.Visibility = Visibility.Collapsed;
        ChatPanel.Visibility = Visibility.Visible;
        AddMessage("assistant", $"Configurações salvas! Motor ativo: {prov.ToUpperInvariant()}.");
    }

    private void BtnClearChat_Click(object sender, RoutedEventArgs e)
    {
        _assistant.ClearHistory();
        ChatMessages.Children.Clear();
        AddMessage("assistant", "Histórico limpo. Como posso ajudar?");
        SettingsPanel.Visibility = Visibility.Collapsed;
        ChatPanel.Visibility = Visibility.Visible;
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
            SwitchMode(IslandMode.Expanded);
            if (added > 0)
                AddMessage("assistant", $"📎 {added} {(added == 1 ? "item fixado" : "itens fixados")} na bandeja. Clique para abrir ou arraste para fora quando precisar.");
        }
        else if (e.Data.GetDataPresent(DataFormats.UnicodeText) && e.Data.GetData(DataFormats.UnicodeText) is string droppedText && !string.IsNullOrWhiteSpace(droppedText))
        {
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

            // Allow dragging the file back out of the notch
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
