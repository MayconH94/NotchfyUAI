Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName Microsoft.VisualBasic
Add-Type -AssemblyName System.Runtime.WindowsRuntime
Add-Type -AssemblyName System.Speech
Add-Type -AssemblyName UIAutomationClient
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12

$AppDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$XamlPath = Join-Path $AppDir "MainWindow.xaml"
$DataPath = Join-Path $AppDir "data.json"

# --- Load XAML ---
[xml]$xaml = Get-Content -Path $XamlPath -Raw -Encoding UTF8
$reader = New-Object System.Xml.XmlNodeReader $xaml
$Window = [System.Windows.Markup.XamlReader]::Load($reader)

function Get-El([string]$name) { return $Window.FindName($name) }

$LeftNotchEar     = Get-El "LeftNotchEar"
$RightNotchEar    = Get-El "RightNotchEar"
$IslandBorder     = Get-El "IslandBorder"
$AuroraGlow       = Get-El "AuroraGlow"
$DropOverlay      = Get-El "DropOverlay"

$CompactView      = Get-El "CompactView"
$CompactBotVisor  = Get-El "CompactBotVisor"
$CompactEyeL      = Get-El "CompactEyeL"
$CompactEyeR      = Get-El "CompactEyeR"
$CompactLabel     = Get-El "CompactLabel"
$CompactClock     = Get-El "CompactClock"
$MiniBar1 = Get-El "MiniBar1"; $MiniBar2 = Get-El "MiniBar2"; $MiniBar3 = Get-El "MiniBar3"; $MiniBar4 = Get-El "MiniBar4"

$ActivityView     = Get-El "ActivityView"
$ActivityOrbBtn   = Get-El "ActivityOrbBtn"
$ActivityEyeL     = Get-El "ActivityEyeL"
$ActivityEyeR     = Get-El "ActivityEyeR"
$ActivityInfoBtn  = Get-El "ActivityInfoBtn"
$ActivityTitle    = Get-El "ActivityTitle"
$ActivityTime     = Get-El "ActivityTime"
$ActivityProgress = Get-El "ActivityProgressFill"
$BtnTimerToggle   = Get-El "BtnTimerToggle"
$TxtTimerToggle   = Get-El "TxtTimerToggle"
$BtnTimerStop     = Get-El "BtnTimerStop"

$ExpandedView     = Get-El "ExpandedView"
$HeaderBotVisor   = Get-El "HeaderBotVisor"
$HeaderEyeL       = Get-El "HeaderEyeL"
$HeaderEyeR       = Get-El "HeaderEyeR"
$AssistantTitle   = Get-El "AssistantTitle"
$SysBadge         = Get-El "SysBadge"
$AiStatusPill     = Get-El "AiStatusPill"
$AiStatusTxt      = Get-El "AiStatusTxt"
$BtnTtsToggle     = Get-El "BtnTtsToggle"
$BtnHeaderMic     = Get-El "BtnHeaderMic"
$TxtTtsIcon       = Get-El "TxtTtsIcon"
$BtnCollapse      = Get-El "BtnCollapse"
$BtnClose         = Get-El "BtnClose"

$DashboardPanel   = Get-El "DashboardPanel"
$CardScreenTime   = Get-El "CardScreenTime"
$CardSystem       = Get-El "CardSystem"
$CardClock        = Get-El "CardClock"
$CardLaunch       = Get-El "CardLaunch"
$LblCardScreenTime = Get-El "LblCardScreenTime"
$LblCardSystem    = Get-El "LblCardSystem"
$LblCardGitHub    = Get-El "LblCardGitHub"
$LblCardClock     = Get-El "LblCardClock"
$LblCardLaunch    = Get-El "LblCardLaunch"
$DashScreenTime   = Get-El "DashScreenTime"
$ScreenBars       = Get-El "ScreenBars"
$CpuArc           = Get-El "CpuArc"
$RamArc           = Get-El "RamArc"
$DiskArc          = Get-El "DiskArc"
$CpuGaugeTxt      = Get-El "CpuGaugeTxt"
$RamGaugeTxt      = Get-El "RamGaugeTxt"
$DiskGaugeTxt     = Get-El "DiskGaugeTxt"
$SysSparkline     = Get-El "SysSparkline"
$DashAiCard       = Get-El "DashAiCard"
$DashAiHeader     = Get-El "DashAiHeader"
$GeminiArc        = Get-El "GeminiArc"
$ClaudeArc        = Get-El "ClaudeArc"
$OpenAiArc        = Get-El "OpenAiArc"
$GeminiGaugeTxt   = Get-El "GeminiGaugeTxt"
$ClaudeGaugeTxt   = Get-El "ClaudeGaugeTxt"
$OpenAiGaugeTxt   = Get-El "OpenAiGaugeTxt"
$DashAiSub        = Get-El "DashAiSub"
$DashGitCard      = Get-El "DashGitCard"
$DashGitCommits   = Get-El "DashGitCommits"
$DashGitSub       = Get-El "DashGitSub"
$GitHeatmapGrid   = Get-El "GitHeatmapGrid"
$DashClock        = Get-El "DashClock"
$DashDate         = Get-El "DashDate"

$TileCleanBtn     = Get-El "TileCleanBtn"
$TilePomoBtn      = Get-El "TilePomoBtn"
$TileCalcBtn      = Get-El "TileCalcBtn"
$TileFilesBtn     = Get-El "TileFilesBtn"
$TileChatBtn      = Get-El "TileChatBtn"

$ChatPanel        = Get-El "ChatPanel"
$ShelfBar         = Get-El "ShelfBar"
$ShelfItems       = Get-El "ShelfItems"
$BtnClearShelf    = Get-El "BtnClearShelf"
$ChatScroll       = Get-El "ChatScroll"
$ChatMessages     = Get-El "ChatMessages"
$InputPlaceholder = Get-El "InputPlaceholder"
$ChatInput        = Get-El "ChatInput"
$BtnMic           = Get-El "BtnMic"
$BtnSend          = Get-El "BtnSend"
$ChipClean        = Get-El "ChipClean"
$ChipPomo         = Get-El "ChipPomo"
$ChipStatus       = Get-El "ChipStatus"
$ChipNotes        = Get-El "ChipNotes"
$ChipHelp         = Get-El "ChipHelp"

$SettingsPanel    = Get-El "SettingsPanel"
$CfgName          = Get-El "CfgName"
$CfgTheme         = Get-El "CfgTheme"
$CfgVoiceProfile  = Get-El "CfgVoiceProfile"
$CfgProvider      = Get-El "CfgProvider"
$ApiKeyGroup      = Get-El "ApiKeyGroup"
$CfgApiKey        = Get-El "CfgApiKey"
$CfgModel         = Get-El "CfgModel"
$BaseUrlGroup     = Get-El "BaseUrlGroup"
$CfgBaseUrl       = Get-El "CfgBaseUrl"
$CfgWellness      = Get-El "CfgWellness"
$BtnTestWellness  = Get-El "BtnTestWellness"
$WellnessStatsTxt = Get-El "WellnessStatsTxt"
$BtnOpenAiStudio  = Get-El "BtnOpenAiStudio"
$BtnTestApi       = Get-El "BtnTestApi"
$ApiTestResult    = Get-El "ApiTestResult"
$BtnOpenControlPanel = Get-El "BtnOpenControlPanel"
$BtnClearChat     = Get-El "BtnClearChat"
$BtnCancelSettings = Get-El "BtnCancelSettings"
$BtnSaveSettings  = Get-El "BtnSaveSettings"

$NavDashboardBtn  = Get-El "NavDashboardBtn"
$NavNotifsBtn     = Get-El "NavNotifsBtn"
$NavNotifsTxt     = Get-El "NavNotifsTxt"
$NavAiHubBtn      = Get-El "NavAiHubBtn"

$NotifsPanel      = Get-El "NotifsPanel"
$NotifsListPanel  = Get-El "NotifsListPanel"
$NotifsEmptyTxt   = Get-El "NotifsEmptyTxt"
$BtnClearNotifs   = Get-El "BtnClearNotifs"
$NavPcCheckBtn    = Get-El "NavPcCheckBtn"

$AiHubPanel       = Get-El "AiHubPanel"
$AiHubCard        = Get-El "AiHubCard"
$AiHubGlow        = Get-El "AiHubGlow"
$AiHubRows        = Get-El "AiHubRows"
$HubTabGemini     = Get-El "HubTabGemini"
$HubTabClaude     = Get-El "HubTabClaude"
$HubTabOpenAi     = Get-El "HubTabOpenAi"
$NavMusicBtn      = Get-El "NavMusicBtn"
$NavChatBtn       = Get-El "NavChatBtn"
$NavTasksBtn      = Get-El "NavTasksBtn"
$NavCleanBtn      = Get-El "NavCleanBtn"

$TasksPanel       = Get-El "TasksPanel"
$TaskInputBox     = Get-El "TaskInputBox"
$TaskInputPh      = Get-El "TaskInputPh"
$TaskPriorityCombo = Get-El "TaskPriorityCombo"
$BtnAddTask       = Get-El "BtnAddTask"
$ColTodo = Get-El "ColTodo"; $ColDoing = Get-El "ColDoing"; $ColDone = Get-El "ColDone"
$ListTodo = Get-El "ListTodo"; $ListDoing = Get-El "ListDoing"; $ListDone = Get-El "ListDone"
$CountTodo = Get-El "CountTodo"; $CountDoing = Get-El "CountDoing"; $CountDone = Get-El "CountDone"
$NavSettingsBtn   = Get-El "NavSettingsBtn"

$PcCheckPanel     = Get-El "PcCheckPanel"
$PcCheckCountTxt  = Get-El "PcCheckCountTxt"
$PcCheckList      = Get-El "PcCheckList"
$PcCheckSummaryTxt = Get-El "PcCheckSummaryTxt"
$BtnRunPcCheck    = Get-El "BtnRunPcCheck"
$NeoOrbit1        = Get-El "NeoOrbit1"
$NeoOrbit2        = Get-El "NeoOrbit2"

$MusicPanel       = Get-El "MusicPanel"
$MediaArtImg      = Get-El "MediaArtImg"
$MediaBackdropImg = Get-El "MediaBackdropImg"
$MediaAppBadge    = Get-El "MediaAppBadge"
$MediaTitleTxt    = Get-El "MediaTitleTxt"
$MediaArtistTxt   = Get-El "MediaArtistTxt"
$MediaPosTxt      = Get-El "MediaPosTxt"
$MediaDurTxt      = Get-El "MediaDurTxt"
$MediaProgressFill = Get-El "MediaProgressFill"
$EqBar1 = Get-El "EqBar1"; $EqBar2 = Get-El "EqBar2"; $EqBar3 = Get-El "EqBar3"
$EqBar4 = Get-El "EqBar4"; $EqBar5 = Get-El "EqBar5"; $EqBar6 = Get-El "EqBar6"
$BtnMediaPrev     = Get-El "BtnMediaPrev"
$BtnMediaPlayPause = Get-El "BtnMediaPlayPause"
$BtnMediaNext     = Get-El "BtnMediaNext"

# --- State ---
$script:Mode = "Compact"
$script:Tab = "Dashboard"
$script:TimerTotal = 0
$script:TimerRemaining = 0
$script:TimerRunning = $false
$script:TimerLabel = "Timer"
$script:ShelfPaths = New-Object System.Collections.Generic.List[string]
$script:History = New-Object System.Collections.Generic.List[hashtable]
$script:SaveCounter = 0

# --- WinRT Media Control (Spotify / YouTube / Windows) ---
$script:AsTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime] | Out-Null
[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties, Windows.Media.Control, ContentType = WindowsRuntime] | Out-Null
[Windows.Storage.Streams.IRandomAccessStreamWithContentType, Windows.Storage.Streams, ContentType = WindowsRuntime] | Out-Null

$script:LastTrackKey = ""

function Await-WinRT($op, [Type]$resultType) {
    $task = $script:AsTaskGeneric.MakeGenericMethod($resultType).Invoke($null, @($op))
    return $task.GetAwaiter().GetResult()
}

function Get-MediaSession {
    try {
        $mgr = Await-WinRT ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])
        return $mgr.GetCurrentSession()
    } catch { return $null }
}

function Update-MediaStatus {
    $sess = Get-MediaSession
    if (-not $sess) {
        $MediaAppBadge.Text = "♪ Mídia"
        $MediaTitleTxt.Text = "Nenhuma música tocando"
        $MediaArtistTxt.Text = "Abra o Spotify ou YouTube"
        $MediaPosTxt.Text = "0:00"
        $MediaDurTxt.Text = "0:00"
        $MediaProgressFill.Width = 0
        return
    }
    try {
        $appId = ($sess.SourceAppUserModelId).ToLowerInvariant()
        $appLabel = if ($appId -like "*spotify*") { "♪ Spotify" } elseif ($appId -like "*chrome*" -or $appId -like "*edge*" -or $appId -like "*firefox*") { "♪ YouTube / Web" } else { "♪ Mídia" }
        $MediaAppBadge.Text = $appLabel

        $pb = $sess.GetPlaybackInfo()
        $isPlaying = ($pb.PlaybackStatus -eq "Playing")
        if ($isPlaying) {
            $rng = New-Object System.Random
            foreach ($bar in @($EqBar1, $EqBar2, $EqBar3, $EqBar4, $EqBar5, $EqBar6)) {
                $bar.Height = $rng.Next(4, 16)
            }
        } else {
            foreach ($bar in @($EqBar1, $EqBar2, $EqBar3, $EqBar4, $EqBar5, $EqBar6)) { $bar.Height = 4 }
        }

        try {
            $tl = $sess.GetTimelineProperties()
            $pos = $tl.Position
            $end = $tl.EndTime
            if ($end.TotalSeconds -gt 0) {
                $MediaPosTxt.Text = "{0}:{1:D2}" -f [int]$pos.Minutes, $pos.Seconds
                $MediaDurTxt.Text = "{0}:{1:D2}" -f [int]$end.Minutes, $end.Seconds
                $ratio = [Math]::Min(1.0, [Math]::Max(0.0, ($pos.TotalSeconds / $end.TotalSeconds)))
                $MediaProgressFill.Width = [Math]::Round(360 * $ratio)
            }
        } catch {}

        $props = Await-WinRT ($sess.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
        $title = if ([string]::IsNullOrWhiteSpace($props.Title)) { "Sem título" } else { $props.Title }
        $artist = if ([string]::IsNullOrWhiteSpace($props.Artist)) { "Artista desconhecido" } else { $props.Artist }
        $MediaTitleTxt.Text = $title
        $MediaArtistTxt.Text = $artist

        $trackKey = "$title|$artist"
        if ($trackKey -ne $script:LastTrackKey) {
            $script:LastTrackKey = $trackKey
            if ($props.Thumbnail) {
                try {
                    $stream = Await-WinRT ($props.Thumbnail.OpenReadAsync()) ([Windows.Storage.Streams.IRandomAccessStreamWithContentType])
                    $netStream = [System.IO.WindowsRuntimeStreamExtensions]::AsStreamForRead($stream)
                    $ms = New-Object System.IO.MemoryStream
                    $netStream.CopyTo($ms)
                    $ms.Position = 0
                    $bmp = New-Object System.Windows.Media.Imaging.BitmapImage
                    $bmp.BeginInit()
                    $bmp.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
                    $bmp.StreamSource = $ms
                    $bmp.EndInit()
                    $bmp.Freeze()
                    $MediaArtImg.Source = $bmp
                    $MediaBackdropImg.Source = $bmp
                } catch {
                    $MediaArtImg.Source = $null
                    $MediaBackdropImg.Source = $null
                }
            } else {
                $MediaArtImg.Source = $null
                $MediaBackdropImg.Source = $null
            }
        }
    } catch {}
}

function Invoke-MediaAction([string]$action) {
    $sess = Get-MediaSession
    if (-not $sess) { return }
    try {
        switch ($action) {
            "prev" { $null = Await-WinRT ($sess.TrySkipPreviousAsync()) ([bool]) }
            "next" { $null = Await-WinRT ($sess.TrySkipNextAsync()) ([bool]) }
            "toggle" { $null = Await-WinRT ($sess.TryTogglePlayPauseAsync()) ([bool]) }
        }
        Start-Sleep -Milliseconds 120
        Update-MediaStatus
    } catch {}
}

$script:GitCacheTick = 999
$script:GitTotal = "0"
$script:GitSubLabel = "GitHub · Abrir ↗"
$script:GitUrl = "https://github.com/MayconH94/NotchfyUAI"
$script:GitDayMap = @{}

function Update-GitStats {
    if (-not [string]::IsNullOrWhiteSpace($script:AppData.Config.GitHubUrl)) {
        $script:GitUrl = $script:AppData.Config.GitHubUrl
    }

    # Extract GitHub username from GitHubUrl (e.g. https://github.com/MayconH94/NotchfyUAI -> MayconH94)
    $ghUser = "MayconH94"
    if ($script:GitUrl -match 'github\.com/([^/]+)') { $ghUser = $Matches[1] }

    try {
        $html = (Invoke-WebRequest -Uri "https://github.com/users/$ghUser/contributions" -UseBasicParsing -TimeoutSec 8).Content
        if ($html -match '([\d,\.]+)\s+contributions?\s+in the last year') {
            $script:GitTotal = $Matches[1]
        }
        $map = @{}
        $days = [regex]::Matches($html, 'data-date="(\d{4}-\d{2}-\d{2})"[^>]*data-level="(\d+)"')
        foreach ($m in $days) {
            $map[$m.Groups[1].Value] = [long]$m.Groups[2].Value
        }
        $script:GitDayMap = $map
        $todayKey = (Get-Date).ToString("yyyy-MM-dd")
        $lvlToday = if ($map.ContainsKey($todayKey)) { [int]$map[$todayKey] } else { 0 }
        $script:GitSubLabel = if ($lvlToday -gt 0) { "Ativo hoje · Abrir GitHub ↗" } else { "Último ano · Abrir GitHub ↗" }
        return
    } catch {}

    # Offline fallback to local git
    $repo = $script:AppData.Config.RepoPath
    if (-not (Test-Path $repo)) { return }
    try {
        $tot = git -C $repo rev-list --count HEAD 2>$null
        if ($tot -match '^\d+$') { $script:GitTotal = $tot }
        $td = git -C $repo rev-list --count --since="midnight" HEAD 2>$null
        $script:GitSubLabel = "$(if ($td -match '^\d+$') { $td } else { 0 }) hoje · Abrir GitHub ↗"
    } catch {}
}

# --- Accessibility Voice Assistant (WinRT SSML: Vision / Sexta-Feira + STT pt-BR) ---
[Windows.Media.SpeechSynthesis.SpeechSynthesizer, Windows.Media.SpeechSynthesis, ContentType = WindowsRuntime] | Out-Null
[Windows.Media.SpeechSynthesis.SpeechSynthesisStream, Windows.Media.SpeechSynthesis, ContentType = WindowsRuntime] | Out-Null
$script:WinRtSynth = $null
$script:SoundPlayer = New-Object System.Media.SoundPlayer
try {
    $script:WinRtSynth = New-Object Windows.Media.SpeechSynthesis.SpeechSynthesizer
} catch {}

function Speak-Text([string]$text) {
    if (-not $script:AppData.Config.VoiceEnabled -or -not $script:WinRtSynth -or [string]::IsNullOrWhiteSpace($text)) { return }
    try {
        $script:SoundPlayer.Stop()
        $clean = ($text -replace '[•\*`#]', '' -replace '\s+', ' ').Trim()
        $escaped = [System.Security.SecurityElement]::Escape($clean)
        $profile = $script:AppData.Config.VoiceProfile

        $targetGender = if ($profile -eq "friday") { "Female" } else { "Male" }
        $voice = [Windows.Media.SpeechSynthesis.SpeechSynthesizer]::AllVoices | Where-Object { $_.Language -eq "pt-BR" -and $_.Gender.ToString() -eq $targetGender } | Select-Object -First 1
        if (-not $voice) { $voice = [Windows.Media.SpeechSynthesis.SpeechSynthesizer]::AllVoices | Where-Object { $_.Language -eq "pt-BR" } | Select-Object -First 1 }
        if ($voice) { $script:WinRtSynth.Voice = $voice }

        $prosody = if ($profile -eq "friday") { 'rate="+8%" pitch="+2%"' } else { 'rate="+4%" pitch="-4%"' }
        $ssml = "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='pt-BR'><prosody $prosody>$escaped</prosody></speak>"

        $stream = Await-WinRT ($script:WinRtSynth.SynthesizeSsmlToStreamAsync($ssml)) ([Windows.Media.SpeechSynthesis.SpeechSynthesisStream])
        $netStream = [System.IO.WindowsRuntimeStreamExtensions]::AsStreamForRead($stream)
        $ms = New-Object System.IO.MemoryStream
        $netStream.CopyTo($ms)
        $ms.Position = 0
        $script:SoundPlayer.Stream = $ms
        $script:SoundPlayer.Play()
    } catch {}
}

$script:IsListening = $false
[Windows.Media.SpeechRecognition.SpeechRecognizer, Windows.Media.SpeechRecognition, ContentType = WindowsRuntime] | Out-Null
[Windows.Media.SpeechRecognition.SpeechRecognitionResult, Windows.Media.SpeechRecognition, ContentType = WindowsRuntime] | Out-Null
[Windows.Media.SpeechRecognition.SpeechRecognitionCompilationResult, Windows.Media.SpeechRecognition, ContentType = WindowsRuntime] | Out-Null

function Start-VoiceListen {
    if ($script:IsListening) { return }
    $script:IsListening = $true
    $oldPh = $InputPlaceholder.Text
    $InputPlaceholder.Text = "🎤 Ouvindo... pode falar"
    $BtnMic.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#55EF4444"))
    $BtnMic.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#FCA5A5"))
    [System.Windows.Forms.Application]::DoEvents()

    try {
        if ($script:SoundPlayer) { $script:SoundPlayer.Stop() }
        $lang = New-Object Windows.Globalization.Language("pt-BR")
        $sr = New-Object Windows.Media.SpeechRecognition.SpeechRecognizer($lang)
        $null = Await-WinRT ($sr.CompileConstraintsAsync()) ([Windows.Media.SpeechRecognition.SpeechRecognitionCompilationResult])
        $op = $sr.RecognizeAsync()
        while ($op.Status -eq "Started") {
            [System.Windows.Forms.Application]::DoEvents()
            Start-Sleep -Milliseconds 40
        }
        $res = Await-WinRT $op ([Windows.Media.SpeechRecognition.SpeechRecognitionResult])
        $sr.Dispose()

        $InputPlaceholder.Text = $oldPh
        $BtnMic.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#16FFFFFF"))
        $BtnMic.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#E4E4E7"))
        $script:IsListening = $false

        if ($res -and -not [string]::IsNullOrWhiteSpace($res.Text)) {
            Send-UserMessage $res.Text
        } else {
            $null = Add-ChatMessage "assistant" "Não consegui ouvir claramente. Tente novamente clicando no microfone."
            Speak-Text "Não consegui ouvir claramente. Tente novamente."
        }
    } catch {
        $InputPlaceholder.Text = $oldPh
        $BtnMic.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#16FFFFFF"))
        $BtnMic.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#E4E4E7"))
        $script:IsListening = $false
        $msg = $_.Exception.Message
        if ($msg -match "privacy|0x80045509|speech") {
            $null = Add-ChatMessage "assistant" "Ative o reconhecimento de fala online nas Configurações de Privacidade do Windows (Privacidade > Fala) para usar o microfone."
            try { Start-Process "ms-settings:privacy-speech" } catch {}
        } else {
            $null = Add-ChatMessage "assistant" "Erro no microfone: $msg"
        }
    }
}

# --- Windows Notification Listener (WhatsApp / Apps) & Screenshot Watcher ---
[Windows.UI.Notifications.Management.UserNotificationListener, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.UI.Notifications.Management.UserNotificationListenerAccessStatus, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.UI.Notifications.NotificationKinds, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.UI.Notifications.KnownNotificationBindings, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null

$script:NotifListener = $null
$script:SeenNotifIds = New-Object System.Collections.Generic.HashSet[uint32]
$script:NotifItems = New-Object System.Collections.Generic.List[hashtable]
$script:UnreadNotifs = 0
$script:StartTime = Get-Date
$script:SeenScreenshots = New-Object System.Collections.Generic.HashSet[string]

function Init-NotificationWatcher {
    try {
        $l = [Windows.UI.Notifications.Management.UserNotificationListener]::Current
        $st = Await-WinRT ($l.RequestAccessAsync()) ([Windows.UI.Notifications.Management.UserNotificationListenerAccessStatus])
        if ($st -eq "Allowed") {
            $script:NotifListener = $l
            # Pre-mark existing notifications as seen so we only pop up NEW ones
            $existing = $l.GetNotificationsAsync([Windows.UI.Notifications.NotificationKinds]::Toast).GetAwaiter().GetResult()
            foreach ($n in $existing) { $null = $script:SeenNotifIds.Add($n.Id) }
        }
    } catch {}

    foreach ($dir in @(
        (Join-Path ([Environment]::GetFolderPath("MyPictures")) "Screenshots"),
        (Join-Path ([Environment]::GetFolderPath("MyPictures")) "Capturas de tela"),
        (Join-Path $env:USERPROFILE "OneDrive\Pictures\Screenshots"),
        (Join-Path $env:USERPROFILE "OneDrive\Imagens\Capturas de tela")
    )) {
        if (Test-Path $dir) {
            Get-ChildItem -Path $dir -File -ErrorAction SilentlyContinue | ForEach-Object {
                $null = $script:SeenScreenshots.Add($_.FullName)
            }
        }
    }
}

function Add-NotifFeedItem([string]$app, [string]$title, [string]$body, [string]$filePath = "") {
    $script:NotifItems.Insert(0, @{
        App = $app
        Title = $title
        Body = $body
        Time = (Get-Date).ToString("HH:mm")
        FilePath = $filePath
    })
    if ($script:NotifItems.Count -gt 30) { $script:NotifItems.RemoveAt($script:NotifItems.Count - 1) }
    $script:UnreadNotifs++
    $NavNotifsTxt.Text = "$($script:UnreadNotifs)"

    # Pop notch activity banner
    if ($script:TimerRemaining -le 0) {
        $script:WellnessActive = $true
        $script:WellnessType = "notif"
        $script:WellnessSecondsLeft = 10
        $ActivityTitle.Text = "$app · $title"
        $ActivityTime.Text = $(if ([string]::IsNullOrWhiteSpace($body)) { "Agora" } elseif ($body.Length -gt 22) { $body.Substring(0, 20) + "…" } else { $body })
        $TxtTimerToggle.Text = "👁"
        $ActivityProgress.Width = 175
        if ($script:Mode -eq "Compact") { Switch-Mode "Activity" }
    }
    Render-NotifsFeed
}

function Render-NotifsFeed {
    $NotifsListPanel.Children.Clear()
    if ($script:NotifItems.Count -eq 0) {
        $null = $NotifsListPanel.Children.Add($NotifsEmptyTxt)
        return
    }
    foreach ($it in $script:NotifItems) {
        $card = New-Object System.Windows.Controls.Border
        $card.CornerRadius = New-Object System.Windows.CornerRadius(12)
        $card.Padding = New-Object System.Windows.Thickness(12, 9, 12, 9)
        $card.Margin = New-Object System.Windows.Thickness(0, 0, 0, 6)
        $card.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#10FFFFFF"))
        $card.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#1FFFFFFF"))
        $card.BorderThickness = New-Object System.Windows.Thickness(1)
        if (-not [string]::IsNullOrWhiteSpace($it.FilePath)) {
            $card.Cursor = [System.Windows.Input.Cursors]::Hand
            $fp = $it.FilePath
            $card.Add_MouseLeftButtonUp({ try { Start-Process $fp } catch {} }.GetNewClosure())
        }

        $sp = New-Object System.Windows.Controls.StackPanel
        $top = New-Object System.Windows.Controls.DockPanel
        $appLbl = New-Object System.Windows.Controls.TextBlock
        $appLbl.Text = $it.App; $appLbl.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#4ADE80"))
        $appLbl.FontSize = 10.5; $appLbl.FontWeight = "Bold"
        $timeLbl = New-Object System.Windows.Controls.TextBlock
        $timeLbl.Text = $it.Time; $timeLbl.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#8E8E93"))
        $timeLbl.FontSize = 10; $timeLbl.HorizontalAlignment = "Right"
        $null = $top.Children.Add($appLbl); $null = $top.Children.Add($timeLbl)

        $t1 = New-Object System.Windows.Controls.TextBlock
        $t1.Text = $it.Title; $t1.Foreground = [System.Windows.Media.Brushes]::White; $t1.FontSize = 12.5; $t1.FontWeight = "SemiBold"; $t1.TextWrapping = "Wrap"
        $t2 = New-Object System.Windows.Controls.TextBlock
        $t2.Text = $it.Body; $t2.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#D4D4D8")); $t2.FontSize = 11.5; $t2.TextWrapping = "Wrap"

        $null = $sp.Children.Add($top); $null = $sp.Children.Add($t1)
        if (-not [string]::IsNullOrWhiteSpace($it.Body)) { $null = $sp.Children.Add($t2) }
        $card.Child = $sp
        $null = $NotifsListPanel.Children.Add($card)
    }
}

function Poll-NotificationsAndScreenshots {
    if ($script:NotifListener) {
        try {
            $notifs = $script:NotifListener.GetNotificationsAsync([Windows.UI.Notifications.NotificationKinds]::Toast).GetAwaiter().GetResult()
            foreach ($n in $notifs) {
                if (-not $script:SeenNotifIds.Contains($n.Id)) {
                    $null = $script:SeenNotifIds.Add($n.Id)
                    $app = try { $n.AppInfo.DisplayInfo.DisplayName } catch { "Windows" }
                    $binding = $n.Notification.Visual.GetBinding([Windows.UI.Notifications.KnownNotificationBindings]::ToastGeneric)
                    $texts = if ($binding) { @($binding.GetTextElements() | ForEach-Object { $_.Text }) } else { @() }
                    $title = if ($texts.Count -ge 1) { $texts[0] } else { "Nova notificação" }
                    $body  = if ($texts.Count -ge 2) { ($texts[1..($texts.Count - 1)] -join " — ") } else { "" }
                    Add-NotifFeedItem "🔔 $app" $title $body
                }
            }
        } catch {}
    }

    foreach ($dir in @(
        (Join-Path ([Environment]::GetFolderPath("MyPictures")) "Screenshots"),
        (Join-Path ([Environment]::GetFolderPath("MyPictures")) "Capturas de tela"),
        (Join-Path $env:USERPROFILE "OneDrive\Pictures\Screenshots"),
        (Join-Path $env:USERPROFILE "OneDrive\Imagens\Capturas de tela")
    )) {
        if (Test-Path $dir) {
            Get-ChildItem -Path $dir -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -match '\.(png|jpg|jpeg)$' } | ForEach-Object {
                if (-not $script:SeenScreenshots.Contains($_.FullName)) {
                    $null = $script:SeenScreenshots.Add($_.FullName)
                    Add-NotifFeedItem "📸 Captura de Tela" $_.Name "Clique para abrir a imagem salva" $_.FullName
                }
            }
        }
    }
}

$script:IsHiddenFullscreen = $false

function Test-IsFullscreenApp {
    try {
        $el = [System.Windows.Automation.AutomationElement]::FocusedElement
        if (-not $el) { return $false }
        $procId = $el.Current.ProcessId
        if ($procId -eq $PID -or $procId -eq 0) { return $false }

        $cls = $el.Current.ClassName
        if ($cls -in @("#32769", "Progman", "WorkerW", "Shell_TrayWnd", "Shell_SecondaryTrayWnd")) { return $false }

        $rect = $el.Current.BoundingRectangle
        if ($rect.IsEmpty) { return $false }

        $scr = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
        $coversW = ($rect.Width -ge ($scr.Width - 2)) -and ($rect.Left -le 2)
        $coversH = ($rect.Height -ge ($scr.Height - 2)) -and ($rect.Top -le 2)
        return ($coversW -and $coversH)
    } catch {
        return $false
    }
}

function Update-FullscreenAutoHide {
    if (-not $script:AppData.Config.HideInFullscreen) {
        if ($script:IsHiddenFullscreen) {
            $script:IsHiddenFullscreen = $false
            $Window.Visibility = "Visible"
            $Window.BeginAnimation([System.Windows.UIElement]::OpacityProperty, (New-Object System.Windows.Media.Animation.DoubleAnimation(1, [TimeSpan]::FromMilliseconds(180))))
        }
        return
    }

    $isFull = Test-IsFullscreenApp
    if ($isFull -and -not $script:IsHiddenFullscreen) {
        $script:IsHiddenFullscreen = $true
        $Window.BeginAnimation([System.Windows.UIElement]::OpacityProperty, (New-Object System.Windows.Media.Animation.DoubleAnimation(0, [TimeSpan]::FromMilliseconds(180))))
        $Window.IsHitTestVisible = $false
    } elseif (-not $isFull -and $script:IsHiddenFullscreen) {
        $script:IsHiddenFullscreen = $false
        $Window.IsHitTestVisible = $true
        $Window.BeginAnimation([System.Windows.UIElement]::OpacityProperty, (New-Object System.Windows.Media.Animation.DoubleAnimation(1, [TimeSpan]::FromMilliseconds(220))))
    }
}

# --- Global Hotkey (Win32 RegisterHotKey via HwndSource) ---
try {
    Add-Type -MemberDefinition '
        [DllImport("user32.dll")] public static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);
        [DllImport("user32.dll")] public static extern bool UnregisterHotKey(IntPtr hWnd, int id);
    ' -Name HotkeyApi -Namespace Win32 -ErrorAction SilentlyContinue
} catch {}

$script:WindowHwnd = [IntPtr]::Zero
$script:HotkeyId = 9001

function Apply-GlobalHotkey {
    if ($script:WindowHwnd -eq [IntPtr]::Zero) { return }
    try { $null = [Win32.HotkeyApi]::UnregisterHotKey($script:WindowHwnd, $script:HotkeyId) } catch {}
    $hk = $script:AppData.Config.GlobalHotkey
    if ($hk -eq "None" -or [string]::IsNullOrWhiteSpace($hk)) { return }
    # Modifiers: ALT=0x0001, CTRL=0x0002, SHIFT=0x0004, NOREPEAT=0x4000
    $mods = [uint32]0x4000
    $vk = [uint32]0x20 # VK_SPACE
    switch ($hk) {
        "Alt+Space"        { $mods = $mods -bor 0x0001; $vk = 0x20 }
        "Ctrl+Shift+Space" { $mods = $mods -bor 0x0002 -bor 0x0004; $vk = 0x20 }
        "Alt+S"            { $mods = $mods -bor 0x0001; $vk = 0x53 }
        default            { $mods = $mods -bor 0x0001; $vk = 0x20 }
    }
    try {
        $ok = [Win32.HotkeyApi]::RegisterHotKey($script:WindowHwnd, $script:HotkeyId, $mods, $vk)
        if (-not $ok -and $hk -eq "Alt+Space") {
            # Fallback to Alt+S if Alt+Space is reserved by Windows
            $null = [Win32.HotkeyApi]::RegisterHotKey($script:WindowHwnd, $script:HotkeyId, ([uint32]0x4001), ([uint32]0x53))
        }
    } catch {}
}

# --- Performance Counters ---
$script:CpuCounter = $null
try {
    $script:CpuCounter = New-Object System.Diagnostics.PerformanceCounter("Processor", "% Processor Time", "_Total")
    $null = $script:CpuCounter.NextValue()
} catch {}
$script:CompInfo = New-Object Microsoft.VisualBasic.Devices.ComputerInfo

# --- Data Persistence ---
function Load-AppData {
    $def = @{
        Config = @{
            Provider = "local"
            ApiKey = ""
            Model = "gemini-3.8-flash"
            OpenAiBaseUrl = "https://api.openai.com/v1"
            AssistantName = "Sauron"
            Theme = "default"
            Language = "pt-BR"
            VoiceEnabled = $true
            VoiceProfile = "vision"
            HideInFullscreen = $true
            GlobalHotkey = "Alt+S"
            WellnessEnabled = $true
            NotchStyle = "classic"
            NotchWidth = 206
            NotchHeight = 34
            RepoPath = "C:\Users\mayco\projetos\ilha-dinamica-wpf"
            GitHubUrl = "https://github.com/MayconH94/NotchfyUAI"
        }
        Notes = @()
        Tasks = @()
        DailyTokens = @{}
        ProviderTokens = @{}
        DailyScreenSeconds = @{}
        Widgets = @{
            ScreenTime = $true; System = $true; AiTokens = $true
            GitHub = $true; Clock = $true; Launch = $true
        }
        WaterToday = 0
        BreaksToday = 0
        WellnessDate = ""
        FirstRunDone = $false
    }
    if (Test-Path $DataPath) {
        try {
            $raw = Get-Content -Path $DataPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($raw.Config) {
                foreach ($p in $raw.Config.PSObject.Properties) {
                    $def.Config[$p.Name] = $p.Value
                }
                if ($def.Config.Model -eq "gemini-2.5-flash") { $def.Config.Model = "gemini-3.8-flash" }
                if ($def.Config.GlobalHotkey -eq "Alt+Space") { $def.Config.GlobalHotkey = "Alt+S" }
            }
            if ($raw.Notes) { $def.Notes = @($raw.Notes) }
            if ($raw.Tasks) {
                $def.Tasks = @($raw.Tasks | ForEach-Object {
                    @{ Id = $_.Id; Title = $_.Title; Priority = $_.Priority; Status = $_.Status }
                })
            }
            if ($raw.DailyTokens) {
                foreach ($p in $raw.DailyTokens.PSObject.Properties) { $def.DailyTokens[$p.Name] = [long]$p.Value }
            }
            if ($raw.ProviderTokens) {
                foreach ($p in $raw.ProviderTokens.PSObject.Properties) { $def.ProviderTokens[$p.Name] = [long]$p.Value }
            }
            if ($raw.DailyScreenSeconds) {
                foreach ($p in $raw.DailyScreenSeconds.PSObject.Properties) { $def.DailyScreenSeconds[$p.Name] = [long]$p.Value }
            }
            if ($raw.Widgets) {
                foreach ($p in $raw.Widgets.PSObject.Properties) { $def.Widgets[$p.Name] = [bool]$p.Value }
            }
            $todayStr = (Get-Date).ToString("yyyy-MM-dd")
            if ($raw.WellnessDate -eq $todayStr) {
                if ($raw.WaterToday) { $def.WaterToday = [int]$raw.WaterToday }
                if ($raw.BreaksToday) { $def.BreaksToday = [int]$raw.BreaksToday }
            }
            $def.WellnessDate = $todayStr
            if ($null -ne $raw.FirstRunDone) { $def.FirstRunDone = [bool]$raw.FirstRunDone }
        } catch {}
    }
    return $def
}

$script:AppData = Load-AppData

function Save-AppData {
    try {
        $script:AppData | ConvertTo-Json -Depth 6 | Set-Content -Path $DataPath -Encoding UTF8
    } catch {}
}

function ConvertFrom-HexColor([string]$hex) {
    return [System.Windows.Media.ColorConverter]::ConvertFromString($hex)
}

function Format-Bytes([long]$bytes) {
    if ($bytes -lt 1024) { return "$bytes B" }
    $kb = $bytes / 1024.0
    if ($kb -lt 1024) { return "{0:F1} KB" -f $kb }
    $mb = $kb / 1024.0
    if ($mb -lt 1024) { return "{0:F1} MB" -f $mb }
    $gb = $mb / 1024.0
    return "{0:F2} GB" -f $gb
}

function Format-Tokens([long]$tokens) {
    if ($tokens -ge 1000000) { return "{0:F1}M" -f ($tokens / 1000000.0) }
    if ($tokens -ge 1000) { return "{0:F1}K" -f ($tokens / 1000.0) }
    return "$tokens"
}

function Record-Tokens([string]$provider, [long]$tokens) {
    if ($tokens -le 0) { return }
    $today = (Get-Date).ToString("yyyy-MM-dd")
    $curDay = if ($script:AppData.DailyTokens.ContainsKey($today)) { [long]$script:AppData.DailyTokens[$today] } else { 0 }
    $script:AppData.DailyTokens[$today] = $curDay + $tokens
    $curProv = if ($script:AppData.ProviderTokens.ContainsKey($provider)) { [long]$script:AppData.ProviderTokens[$provider] } else { 0 }
    $script:AppData.ProviderTokens[$provider] = $curProv + $tokens
    Save-AppData
}

function Get-TotalTokens {
    $sum = [long]0
    foreach ($v in $script:AppData.ProviderTokens.Values) { $sum += [long]$v }
    return $sum
}

function Get-StreakDays {
    $streak = 0
    for ($i = 0; $i -lt 30; $i++) {
        $d = (Get-Date).AddDays(-$i).ToString("yyyy-MM-dd")
        $hasTok = $script:AppData.DailyTokens.ContainsKey($d) -and ([long]$script:AppData.DailyTokens[$d] -gt 0)
        $hasScr = $script:AppData.DailyScreenSeconds.ContainsKey($d) -and ([long]$script:AppData.DailyScreenSeconds[$d] -gt 0)
        if ($hasTok -or $hasScr) { $streak++ }
        elseif ($i -gt 0) { break }
    }
    return [Math]::Max(1, $streak)
}

$script:LocalAiScanTick = 999
$script:LocalGemTokens = [long]0
$script:LocalClaTokens = [long]0
$script:LocalOaiTokens = [long]0

function Update-LocalAiUsage {
    try {
        $cla = [long]0
        $cDir = Join-Path $env:USERPROFILE ".claude\projects"
        if (Test-Path $cDir) {
            Get-ChildItem -Path $cDir -Filter "*.jsonl" -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
                try {
                    $raw = [System.IO.File]::ReadAllText($_.FullName)
                    foreach ($m in [regex]::Matches($raw, '"(?:input_tokens|output_tokens|cache_read_input_tokens|cache_creation_input_tokens)":\s*(\d+)')) {
                        $cla += [long]$m.Groups[1].Value
                    }
                } catch {}
            }
        }
        $script:LocalClaTokens = $cla

        $gemBytes = [long]0
        $gDir = Join-Path $env:USERPROFILE ".gemini\antigravity\brain"
        if (Test-Path $gDir) {
            Get-ChildItem -Path $gDir -Filter "transcript*.jsonl" -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
                $gemBytes += $_.Length
            }
        }
        $script:LocalGemTokens = [long]($gemBytes / 4)

        $copBytes = [long]0
        $copDir = Join-Path $env:USERPROFILE ".copilot"
        if (Test-Path $copDir) {
            Get-ChildItem -Path $copDir -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object {
                $copBytes += $_.Length
            }
        }
        $script:LocalOaiTokens = [long]($copBytes / 4)
    } catch {}
}

function Detect-AiTools {
    $found = New-Object System.Collections.Generic.List[string]
    $homeDir = $env:USERPROFILE
    if (Test-Path (Join-Path $homeDir ".gemini")) { $found.Add("Gemini") }
    if (Test-Path (Join-Path $homeDir ".claude")) { $found.Add("Claude") }
    if (Test-Path (Join-Path $homeDir ".copilot")) { $found.Add("Copilot") }
    if (-not [string]::IsNullOrWhiteSpace($script:AppData.Config.ApiKey)) {
        $p = if ($script:AppData.Config.Provider -eq "openai") { "OpenAI" } else { "Gemini API" }
        if (-not $found.Contains($p)) { $found.Add($p) }
    }
    return $found
}

# --- Storage Cleaner ---
function Get-RecycleBinStats {
    try {
        $shell = New-Object -ComObject Shell.Application
        $rb = $shell.NameSpace(10)
        $items = $rb.Items()
        $size = [long]0
        foreach ($it in $items) {
            try { $size += [long]$it.Size } catch {}
        }
        return @{ Bytes = $size; Count = $items.Count }
    } catch {
        return @{ Bytes = 0; Count = 0 }
    }
}

function Invoke-StorageAnalyze {
    $targets = @($env:TEMP, "C:\Windows\Temp", (Join-Path $env:LOCALAPPDATA "CrashDumps")) | Where-Object { Test-Path $_ } | Select-Object -Unique
    $tempBytes = [long]0
    $tempFiles = 0
    foreach ($dir in $targets) {
        try {
            Get-ChildItem -Path $dir -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
                $tempBytes += $_.Length
                $tempFiles++
            }
        } catch {}
    }
    $rb = Get-RecycleBinStats
    $drive = [System.IO.DriveInfo]::new("C:\")
    return @{
        TempBytes = $tempBytes
        TempFiles = $tempFiles
        RbBytes = $rb.Bytes
        RbItems = $rb.Count
        Total = ($tempBytes + $rb.Bytes)
        Free = $drive.AvailableFreeSpace
        DiskTotal = $drive.TotalSize
    }
}

function Invoke-StorageClean {
    $targets = @($env:TEMP, "C:\Windows\Temp", (Join-Path $env:LOCALAPPDATA "CrashDumps")) | Where-Object { Test-Path $_ } | Select-Object -Unique
    $freed = [long]0
    $deleted = 0
    foreach ($dir in $targets) {
        try {
            Get-ChildItem -Path $dir -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
                try {
                    $len = $_.Length
                    $_.IsReadOnly = $false
                    $_.Delete()
                    $freed += $len
                    $deleted++
                } catch {}
            }
            Get-ChildItem -Path $dir -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
                try { Remove-Item -Path $_.FullName -Recurse -Force -ErrorAction SilentlyContinue } catch {}
            }
        } catch {}
    }
    $rb = Get-RecycleBinStats
    $rbFreed = [long]0
    if ($rb.Bytes -gt 0 -or $rb.Count -gt 0) {
        try {
            $oldProg = $ProgressPreference
            $ProgressPreference = 'SilentlyContinue'
            Clear-RecycleBin -Force -ErrorAction SilentlyContinue
            $ProgressPreference = $oldProg
            $rbFreed = $rb.Bytes
            $freed += $rb.Bytes
        } catch {}
    }
    $drive = [System.IO.DriveInfo]::new("C:\")
    return @{
        Freed = $freed
        Deleted = $deleted
        RbFreed = $rbFreed
        Free = $drive.AvailableFreeSpace
    }
}

# --- UI Helpers ---
function Build-ArcGeometry([double]$percent, [double]$size, [double]$stroke) {
    $percent = [Math]::Max(0, [Math]::Min(99.9, $percent))
    if ($percent -le 0.5) { return [System.Windows.Media.Geometry]::Empty }
    $r = ($size - $stroke) / 2.0
    $cx = $size / 2.0
    $cy = $size / 2.0
    $angle = ($percent / 100.0) * 2.0 * [Math]::PI
    $endX = $cx + $r * [Math]::Sin($angle)
    $endY = $cy - $r * [Math]::Cos($angle)
    $large = $percent -gt 50.0
    $fig = New-Object System.Windows.Media.PathFigure
    $fig.StartPoint = New-Object System.Windows.Point($cx, ($cy - $r))
    $arc = New-Object System.Windows.Media.ArcSegment((New-Object System.Windows.Point($endX, $endY)), (New-Object System.Windows.Size($r, $r)), 0, $large, [System.Windows.Media.SweepDirection]::Clockwise, $true)
    $fig.Segments.Add($arc)
    $geo = New-Object System.Windows.Media.PathGeometry
    $geo.Figures.Add($fig)
    return $geo
}

function Render-GitHeatmap {
    $GitHeatmapGrid.Children.Clear()
    $colors = @(
        (New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#16FFFFFF"))),
        (New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#0E4429"))),
        (New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#006D32"))),
        (New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#26A641"))),
        (New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#39D353")))
    )
    # 7 rows (Sun..Sat) x 16 cols (last 16 weeks)
    $today = Get-Date
    $totalCells = 16 * 7
    $startDate = $today.AddDays(-($totalCells - 1))
    # UniformGrid fills row-by-row; map (row, col) -> date = startDate + col*7 + row
    for ($row = 0; $row -lt 7; $row++) {
        for ($col = 0; $col -lt 16; $col++) {
            $d = $startDate.AddDays(($col * 7) + $row).ToString("yyyy-MM-dd")
            $lvl = if ($script:GitDayMap.ContainsKey($d)) { [Math]::Min(4, [Math]::Max(0, [int]$script:GitDayMap[$d])) } else { 0 }
            $cell = New-Object System.Windows.Controls.Border
            $cell.Width = 7.5
            $cell.Height = 7.5
            $cell.CornerRadius = New-Object System.Windows.CornerRadius(1.5)
            $cell.Margin = New-Object System.Windows.Thickness(1.2)
            $cell.Background = $colors[$lvl]
            $cell.ToolTip = "$d (nível $lvl)"
            $null = $GitHeatmapGrid.Children.Add($cell)
        }
    }
}

function Update-7DayBars($panel, $map, [string]$hexColor) {
    $values = New-Object long[] 7
    $max = [long]1
    for ($i = 0; $i -lt 7; $i++) {
        $k = (Get-Date).AddDays(-(6 - $i)).ToString("yyyy-MM-dd")
        $v = if ($map.ContainsKey($k)) { [long]$map[$k] } else { [long]0 }
        $values[$i] = $v
        if ($v -gt $max) { $max = $v }
    }
    $panel.Children.Clear()
    $brush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor $hexColor))
    for ($i = 0; $i -lt 7; $i++) {
        $h = if ($values[$i] -eq 0) { 3 } else { [Math]::Max(4, 18.0 * $values[$i] / $max) }
        $b = New-Object System.Windows.Controls.Border
        $b.Width = 18
        $b.Height = $h
        $b.CornerRadius = New-Object System.Windows.CornerRadius(2.5)
        $b.Background = $brush
        $b.Opacity = if ($values[$i] -eq 0) { 0.25 } else { 0.9 }
        $b.Margin = New-Object System.Windows.Thickness(2, 0, 2, 0)
        $b.VerticalAlignment = [System.Windows.VerticalAlignment]::Bottom
        $null = $panel.Children.Add($b)
    }
}

function Apply-WidgetsVisibility {
    $wdg = $script:AppData.Widgets
    $CardScreenTime.Visibility = if ($wdg.ScreenTime) { "Visible" } else { "Collapsed" }
    $CardSystem.Visibility     = if ($wdg.System)     { "Visible" } else { "Collapsed" }
    $DashAiCard.Visibility     = if ($wdg.AiTokens)   { "Visible" } else { "Collapsed" }
    $DashGitCard.Visibility    = if ($wdg.GitHub)     { "Visible" } else { "Collapsed" }
    $CardClock.Visibility      = if ($wdg.Clock)      { "Visible" } else { "Collapsed" }
    $CardLaunch.Visibility     = if ($wdg.Launch)     { "Visible" } else { "Collapsed" }
}

function Apply-CardLanguage {
    $isPt = ($script:AppData.Config.Language -ne "en")
    if ($isPt) {
        $LblCardScreenTime.Text = "Σ TEMPO DE TELA"
        $LblCardSystem.Text     = "❖ SISTEMA"
        $LblCardGitHub.Text     = "⌥ COMMITS GITHUB"
        $LblCardClock.Text      = "🕒 RELÓGIO"
        $LblCardLaunch.Text     = "⊞ ATALHOS"
    } else {
        $LblCardScreenTime.Text = "Σ SCREEN TIME"
        $LblCardSystem.Text     = "❖ SYSTEM"
        $LblCardGitHub.Text     = "⌥ GITHUB COMMITS"
        $LblCardClock.Text      = "🕒 CLOCK"
        $LblCardLaunch.Text     = "⊞ LAUNCH"
    }
}

function Apply-Theme([string]$theme) {
    $name = $script:AppData.Config.AssistantName
    switch ($theme) {
        "gold" {
            $bg = "#F8050506"; $bd = "#65FACC15"; $a1 = "#45EAB308"; $a2 = "#20CA8A04"
            $o1 = "#FACC15"; $o2 = "#EAB308"; $o3 = "#F59E0B"
            $CompactLabel.Text = $name
            $AssistantTitle.Text = $name
        }
        "sauron" {
            $bg = "#F8050507"; $bd = "#60DC2626"; $a1 = "#50DC2626"; $a2 = "#25991B1B"
            $o1 = "#EF4444"; $o2 = "#F97316"; $o3 = "#F59E0B"
            $CompactLabel.Text = $name
            $AssistantTitle.Text = $name
        }
        "neo" {
            $bg = "#F8050A07"; $bd = "#6022C55E"; $a1 = "#4522C55E"; $a2 = "#2016A34A"
            $o1 = "#4ADE80"; $o2 = "#22C55E"; $o3 = "#10B981"
            $CompactLabel.Text = $name
            $AssistantTitle.Text = $name
        }
        "christmas" {
            $bg = "#F5081A12"; $bd = "#55FBBF24"; $a1 = "#45DC2626"; $a2 = "#2216A34A"
            $o1 = "#EF4444"; $o2 = "#FBBF24"; $o3 = "#22C55E"
            $CompactLabel.Text = "$name 🎄"
            $AssistantTitle.Text = "$name 🎄"
        }
        "cyber" {
            $bg = "#F5060B18"; $bd = "#5022D3EE"; $a1 = "#4022D3EE"; $a2 = "#2010B981"
            $o1 = "#22D3EE"; $o2 = "#3B82F6"; $o3 = "#10B981"
            $CompactLabel.Text = $name
            $AssistantTitle.Text = $name
        }
        default {
            $bg = "#F509090C"; $bd = "#22FFFFFF"; $a1 = "#388B5CF6"; $a2 = "#1838BDF8"
            $o1 = "#38BDF8"; $o2 = "#8B5CF6"; $o3 = "#EC4899"
            $CompactLabel.Text = $name
            $AssistantTitle.Text = $name
        }
    }
    $bgBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor $bg))
    $IslandBorder.Background = $bgBrush
    $LeftNotchEar.Fill = $bgBrush
    $RightNotchEar.Fill = $bgBrush
    $IslandBorder.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor $bd))

    $aurora = New-Object System.Windows.Media.RadialGradientBrush
    $aurora.Center = New-Object System.Windows.Point(0.5, 0)
    $aurora.GradientOrigin = New-Object System.Windows.Point(0.5, 0)
    $aurora.RadiusX = 0.7; $aurora.RadiusY = 1
    $aurora.GradientStops.Add((New-Object System.Windows.Media.GradientStop((ConvertFrom-HexColor $a1), 0)))
    $aurora.GradientStops.Add((New-Object System.Windows.Media.GradientStop((ConvertFrom-HexColor $a2), 0.5)))
    $aurora.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.Colors]::Transparent, 1)))
    $AuroraGlow.Background = $aurora

    $eyeBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor $o1))
    $visorBorder = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor $bd))
    foreach ($eye in @($CompactEyeL, $CompactEyeR, $ActivityEyeL, $ActivityEyeR, $HeaderEyeL, $HeaderEyeR)) {
        $eye.Fill = $eyeBrush
    }
    foreach ($visor in @($CompactBotVisor, $ActivityOrbBtn, $HeaderBotVisor)) {
        $visor.BorderBrush = $visorBorder
    }
}

$script:WellnessActive = $false
$script:WellnessType = ""
$script:WellnessSecondsLeft = 0
$script:WellnessCycleIdx = 0

function Trigger-WellnessNotification([string]$forcedType = "") {
    if ($script:TimerRemaining -gt 0) { return }
    $types = @(
        @{ Type = "water"; Title = "💧 Beba água!"; Sub = "Hidrate-se"; Speak = "Ei amigo, hora de beber um copo de água!" },
        @{ Type = "stretch"; Title = "🧘 Alongamento!"; Sub = "1 min de pausa"; Speak = "Hora de levantar e alongar os braços e o pescoço!" },
        @{ Type = "break"; Title = "☕ Pausa estratégica"; Sub = "Descanse os olhos"; Speak = "Que tal uma pausa rápida para descansar os olhos?" }
    )
    $pick = if ($forcedType -eq "water") { $types[0] } elseif ($forcedType -eq "stretch") { $types[1] } elseif ($forcedType -eq "break") { $types[2] } else { $types[$script:WellnessCycleIdx % $types.Count] }
    $script:WellnessCycleIdx++
    $script:WellnessActive = $true
    $script:WellnessType = $pick.Type
    $script:WellnessSecondsLeft = 20

    $ActivityTitle.Text = $pick.Title
    $ActivityTime.Text = $pick.Sub
    $TxtTimerToggle.Text = "✓"
    $ActivityProgress.Width = 175
    if ($script:Mode -eq "Compact") { Switch-Mode "Activity" }
    $null = Add-ChatMessage "assistant" "$($pick.Title) — $($pick.Speak)"
    Speak-Text $pick.Speak
}

function Apply-NotchStyle {
    $style = $script:AppData.Config.NotchStyle
    $isFloat = ($style -eq "floating")
    $Window.Top = if ($isFloat) { 10 } else { 0 }
    $LeftNotchEar.Visibility  = if ($isFloat) { "Collapsed" } else { "Visible" }
    $RightNotchEar.Visibility = if ($isFloat) { "Collapsed" } else { "Visible" }
    $IslandBorder.BorderThickness = if ($isFloat) { New-Object System.Windows.Thickness(1) } else { New-Object System.Windows.Thickness(1, 0, 1, 1) }
    Switch-Mode $script:Mode
}

function Switch-Mode([string]$target) {
    if ($target -ne "Expanded" -and ($script:TimerRemaining -gt 0 -or $script:WellnessActive)) { $target = "Activity" }
    $script:Mode = $target
    $isFloat = ($script:AppData.Config.NotchStyle -eq "floating")

    switch ($target) {
        "Expanded" {
            $w = 680
            $h = switch ($script:Tab) {
                "Dashboard" { 335 }
                "PcCheck"   { 355 }
                "Music"     { 265 }
                "AiHub"     { 365 }
                "Notifs"    { 350 }
                "Tasks"     { 385 }
                default     { 455 }
            }
            $r = 26
            $CompactView.Visibility = "Collapsed"
            $ActivityView.Visibility = "Collapsed"
            $ExpandedView.Visibility = "Visible"
            $AuroraGlow.BeginAnimation([System.Windows.UIElement]::OpacityProperty, (New-Object System.Windows.Media.Animation.DoubleAnimation(1, [TimeSpan]::FromMilliseconds(300))))
        }
        "Activity" {
            $w = 326; $h = 44; $r = 22
            $ExpandedView.Visibility = "Collapsed"
            $CompactView.Visibility = "Collapsed"
            $ActivityView.Visibility = "Visible"
            $AuroraGlow.BeginAnimation([System.Windows.UIElement]::OpacityProperty, (New-Object System.Windows.Media.Animation.DoubleAnimation(0, [TimeSpan]::FromMilliseconds(200))))
        }
        default {
            $w = [double]$script:AppData.Config.NotchWidth
            $h = [double]$script:AppData.Config.NotchHeight
            $r = [Math]::Round($h / 2.0)
            $ExpandedView.Visibility = "Collapsed"
            $ActivityView.Visibility = "Collapsed"
            $CompactView.Visibility = "Visible"
            $AuroraGlow.BeginAnimation([System.Windows.UIElement]::OpacityProperty, (New-Object System.Windows.Media.Animation.DoubleAnimation(0, [TimeSpan]::FromMilliseconds(200))))
        }
    }

    $ease = if ($target -eq "Expanded") {
        $e = New-Object System.Windows.Media.Animation.BackEase
        $e.EasingMode = "EaseOut"; $e.Amplitude = 0.2; $e
    } else {
        $e = New-Object System.Windows.Media.Animation.CubicEase
        $e.EasingMode = "EaseOut"; $e
    }
    $dur = [TimeSpan]::FromMilliseconds($(if ($target -eq "Expanded") { 340 } else { 260 }))
    $wAnim = New-Object System.Windows.Media.Animation.DoubleAnimation($w, $dur)
    $wAnim.EasingFunction = $ease
    $hAnim = New-Object System.Windows.Media.Animation.DoubleAnimation($h, $dur)
    $hAnim.EasingFunction = $ease
    $IslandBorder.BeginAnimation([System.Windows.FrameworkElement]::WidthProperty, $wAnim)
    $IslandBorder.BeginAnimation([System.Windows.FrameworkElement]::HeightProperty, $hAnim)
    $topR = if ($isFloat) { $r } else { 0 }
    $IslandBorder.CornerRadius = New-Object System.Windows.CornerRadius($topR, $topR, $r, $r)
}

function Switch-Tab([string]$tab) {
    $script:Tab = $tab
    $DashboardPanel.Visibility = if ($tab -eq "Dashboard") { "Visible" } else { "Collapsed" }
    $NotifsPanel.Visibility    = if ($tab -eq "Notifs")    { "Visible" } else { "Collapsed" }
    $AiHubPanel.Visibility     = if ($tab -eq "AiHub")     { "Visible" } else { "Collapsed" }
    $PcCheckPanel.Visibility   = if ($tab -eq "PcCheck")   { "Visible" } else { "Collapsed" }
    $MusicPanel.Visibility     = if ($tab -eq "Music")     { "Visible" } else { "Collapsed" }
    $ChatPanel.Visibility      = if ($tab -eq "Chat")      { "Visible" } else { "Collapsed" }
    $TasksPanel.Visibility     = if ($tab -eq "Tasks")     { "Visible" } else { "Collapsed" }
    $SettingsPanel.Visibility  = if ($tab -eq "Settings")  { "Visible" } else { "Collapsed" }

    $activeBg = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#2EFFFFFF"))
    $transBg  = [System.Windows.Media.Brushes]::Transparent
    $NavDashboardBtn.Background = if ($tab -eq "Dashboard") { $activeBg } else { $transBg }
    $NavNotifsBtn.Background    = if ($tab -eq "Notifs")    { $activeBg } else { $transBg }
    $NavAiHubBtn.Background     = if ($tab -eq "AiHub")     { $activeBg } else { $transBg }
    $NavPcCheckBtn.Background   = if ($tab -eq "PcCheck")   { $activeBg } else { $transBg }
    $NavMusicBtn.Background     = if ($tab -eq "Music")     { $activeBg } else { $transBg }
    $NavChatBtn.Background      = if ($tab -eq "Chat")      { $activeBg } else { $transBg }
    $NavTasksBtn.Background     = if ($tab -eq "Tasks")     { $activeBg } else { $transBg }
    $NavSettingsBtn.Background  = if ($tab -eq "Settings")  { $activeBg } else { $transBg }

    if ($script:Mode -eq "Expanded") { Switch-Mode "Expanded" }
    if ($tab -eq "Chat") { $null = $ChatInput.Focus() }
}

$script:HubProvider = "gemini"

function Render-AiHub([string]$prov) {
    $script:HubProvider = $prov
    $whiteBg = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Colors]::White)
    $darkFg  = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#09090C"))
    $muteFg  = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#D4D4D8"))
    $trans   = [System.Windows.Media.Brushes]::Transparent

    $HubTabGemini.Background = if ($prov -eq "gemini") { $whiteBg } else { $trans }
    $HubTabGemini.Foreground = if ($prov -eq "gemini") { $darkFg } else { $muteFg }
    $HubTabClaude.Background = if ($prov -eq "claude") { $whiteBg } else { $trans }
    $HubTabClaude.Foreground = if ($prov -eq "claude") { $darkFg } else { $muteFg }
    $HubTabOpenAi.Background = if ($prov -eq "openai") { $whiteBg } else { $trans }
    $HubTabOpenAi.Foreground = if ($prov -eq "openai") { $darkFg } else { $muteFg }

    # Dynamic card theme per AI provider
    $pal = switch ($prov) {
        "claude" { @{ C1 = "#E61F1C1B"; C2 = "#E6382218"; C3 = "#E6592B18"; Bd = "#58D97757"; Glow = "#EA580C"; Accent = "#D97757" } }
        "openai" { @{ C1 = "#E6141B19"; C2 = "#E6122922"; C3 = "#E60D3D30"; Bd = "#5034D399"; Glow = "#10B981"; Accent = "#10B981" } }
        default  { @{ C1 = "#CC1A1E26"; C2 = "#CC11202B"; C3 = "#CC0B2E3D"; Bd = "#38FFFFFF"; Glow = "#0EA5E9"; Accent = "#38BDF8" } }
    }
    $grad = New-Object System.Windows.Media.LinearGradientBrush
    $grad.StartPoint = New-Object System.Windows.Point(0.5, 0)
    $grad.EndPoint   = New-Object System.Windows.Point(0.5, 1)
    $grad.GradientStops.Add((New-Object System.Windows.Media.GradientStop((ConvertFrom-HexColor $pal.C1), 0)))
    $grad.GradientStops.Add((New-Object System.Windows.Media.GradientStop((ConvertFrom-HexColor $pal.C2), 0.65)))
    $grad.GradientStops.Add((New-Object System.Windows.Media.GradientStop((ConvertFrom-HexColor $pal.C3), 1)))
    $AiHubCard.Background  = $grad
    $AiHubCard.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor $pal.Bd))
    $AiHubGlow.Color       = ConvertFrom-HexColor $pal.Glow
    $accentBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor $pal.Accent))

    $AiHubRows.Children.Clear()
    $tok = if ($script:AppData.ProviderTokens.ContainsKey($prov)) { [long]$script:AppData.ProviderTokens[$prov] } else { [long]0 }
    $isCurrent = ($script:AppData.Config.Provider -eq $prov)
    $hasKey = -not [string]::IsNullOrWhiteSpace($script:AppData.Config.ApiKey)

    $rows = switch ($prov) {
        "claude" {
            @(
                @{ Icon = "✳"; Title = "Claude Sonnet 4"; Sub = "Raciocínio e código · $(Format-Tokens $tok) tokens"; Badge = $(if ($isCurrent -and $hasKey) { "Ativo" } else { "Configurar" }); Action = "config"; Model = "claude-sonnet-4-20250514" },
                @{ Icon = "💬"; Title = "Conversar via Claude"; Sub = "Abrir chat do Sauron"; Badge = "Chat ↗"; Action = "chat"; Model = "" },
                @{ Icon = "🔑"; Title = "Anthropic Console"; Sub = "Gerenciar chaves e créditos"; Badge = "Web ↗"; Action = "url"; Url = "https://console.anthropic.com/settings/keys" }
            )
        }
        "openai" {
            @(
                @{ Icon = "◎"; Title = "GPT-4o Mini"; Sub = "Rápido e econômico · $(Format-Tokens $tok) tokens"; Badge = $(if ($isCurrent -and $hasKey) { "Ativo" } else { "Configurar" }); Action = "config"; Model = "gpt-4o-mini" },
                @{ Icon = "💬"; Title = "Conversar via ChatGPT"; Sub = "Abrir chat do Sauron"; Badge = "Chat ↗"; Action = "chat"; Model = "" },
                @{ Icon = "🔑"; Title = "OpenAI Platform"; Sub = "Gerenciar chaves e uso"; Badge = "Web ↗"; Action = "url"; Url = "https://platform.openai.com/api-keys" }
            )
        }
        default {
            @(
                @{ Icon = "✦"; Title = "Gemini 3.8 Flash"; Sub = "Rápido e multimodal · $(Format-Tokens $tok) tokens"; Badge = $(if ($isCurrent -and $hasKey) { "Ativo" } else { "Configurar" }); Action = "config"; Model = "gemini-3.8-flash" },
                @{ Icon = "💬"; Title = "Conversar via Gemini"; Sub = "Abrir chat do Sauron"; Badge = "Chat ↗"; Action = "chat"; Model = "" },
                @{ Icon = "🔑"; Title = "Google AI Studio"; Sub = "Obter chave gratuita"; Badge = "Web ↗"; Action = "url"; Url = "https://aistudio.google.com/apikey" }
            )
        }
    }

    foreach ($r in $rows) {
        $card = New-Object System.Windows.Controls.Border
        $card.CornerRadius = New-Object System.Windows.CornerRadius(12)
        $card.Padding = New-Object System.Windows.Thickness(10, 8, 10, 8)
        $card.Margin = New-Object System.Windows.Thickness(0, 3, 0, 5)
        $card.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#08FFFFFF"))
        $card.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#14FFFFFF"))
        $card.BorderThickness = New-Object System.Windows.Thickness(1)
        $card.Cursor = [System.Windows.Input.Cursors]::Hand

        $cRef = $card
        $cRef.Add_MouseEnter({
            $cRef.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#22FFFFFF"))
            $cRef.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#45FFFFFF"))
        }.GetNewClosure())
        $cRef.Add_MouseLeave({
            $cRef.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#08FFFFFF"))
            $cRef.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#14FFFFFF"))
        }.GetNewClosure())

        $rowCopy = $r
        $provCopy = $prov
        $cRef.Add_MouseLeftButtonUp({
            switch ($rowCopy.Action) {
                "config" {
                    foreach ($it in $CfgProvider.Items) { if ($it.Tag -eq $provCopy) { $CfgProvider.SelectedItem = $it; break } }
                    if ($rowCopy.Model) { $CfgModel.Text = $rowCopy.Model }
                    Switch-Tab "Settings"
                }
                "chat" { Switch-Tab "Chat" }
                "url"  { try { Start-Process $rowCopy.Url } catch {} }
            }
        }.GetNewClosure())

        $dp = New-Object System.Windows.Controls.DockPanel

        $iconBox = New-Object System.Windows.Controls.Border
        $iconBox.Width = 34; $iconBox.Height = 34
        $iconBox.CornerRadius = New-Object System.Windows.CornerRadius(10)
        $iconBox.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#18FFFFFF"))
        $iconBox.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#24FFFFFF"))
        $iconBox.BorderThickness = New-Object System.Windows.Thickness(1)
        $iconBox.Margin = New-Object System.Windows.Thickness(0, 0, 10, 0)
        $iconTxt = New-Object System.Windows.Controls.TextBlock
        $iconTxt.Text = $r.Icon; $iconTxt.Foreground = $accentBrush; $iconTxt.FontSize = 15
        $iconTxt.HorizontalAlignment = "Center"; $iconTxt.VerticalAlignment = "Center"
        $iconBox.Child = $iconTxt

        $badge = New-Object System.Windows.Controls.Border
        $badge.CornerRadius = New-Object System.Windows.CornerRadius(7)
        $badge.Padding = New-Object System.Windows.Thickness(8, 3, 8, 3)
        $badge.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#18FFFFFF"))
        $badge.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#28FFFFFF"))
        $badge.BorderThickness = New-Object System.Windows.Thickness(1)
        $badge.VerticalAlignment = "Center"
        $bTxt = New-Object System.Windows.Controls.TextBlock
        $bTxt.Text = $r.Badge; $bTxt.Foreground = $muteFg; $bTxt.FontSize = 10; $bTxt.FontWeight = "SemiBold"
        $badge.Child = $bTxt
        [System.Windows.Controls.DockPanel]::SetDock($badge, "Right")

        $info = New-Object System.Windows.Controls.StackPanel
        $info.VerticalAlignment = "Center"
        $t1 = New-Object System.Windows.Controls.TextBlock
        $t1.Text = $r.Title; $t1.Foreground = $whiteBg; $t1.FontSize = 12.5; $t1.FontWeight = "SemiBold"
        $t2 = New-Object System.Windows.Controls.TextBlock
        $t2.Text = $r.Sub; $t2.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#A1A1AA")); $t2.FontSize = 10.5
        $null = $info.Children.Add($t1)
        $null = $info.Children.Add($t2)

        $null = $dp.Children.Add($iconBox)
        $null = $dp.Children.Add($badge)
        $null = $dp.Children.Add($info)
        $card.Child = $dp
        $null = $AiHubRows.Children.Add($card)
    }
}

function Run-PcCheckup {
    $PcCheckList.Children.Clear()
    $PcCheckSummaryTxt.Text = "ANALISANDO..."
    [System.Windows.Forms.Application]::DoEvents()

    $items = New-Object System.Collections.Generic.List[hashtable]

    try {
        $cpuInfo = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
        $items.Add(@{ Name = "Processador"; Detail = "$($cpuInfo.Name.Trim()) ($($cpuInfo.NumberOfCores)c/$($cpuInfo.NumberOfLogicalProcessors)t)"; Ok = $true })
    } catch { $items.Add(@{ Name = "Processador"; Detail = "Detectado"; Ok = $true }) }

    $totGb = [Math]::Round($script:CompInfo.TotalPhysicalMemory / 1GB, 1)
    $usedGb = [Math]::Round(($script:CompInfo.TotalPhysicalMemory - $script:CompInfo.AvailablePhysicalMemory) / 1GB, 1)
    $ramPct = [int][Math]::Round(($usedGb / $totGb) * 100)
    $items.Add(@{ Name = "Memória RAM"; Detail = "$usedGb de $totGb GB em uso ($ramPct%)"; Ok = ($ramPct -lt 92) })

    try {
        $gpu = (Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Select-Object -First 1).Name
        $items.Add(@{ Name = "Placa de vídeo"; Detail = $(if ($gpu) { $gpu } else { "Integrada" }); Ok = $true })
    } catch { $items.Add(@{ Name = "Placa de vídeo"; Detail = "Ativa"; Ok = $true }) }

    $sw = [int][System.Windows.SystemParameters]::PrimaryScreenWidth
    $sh = [int][System.Windows.SystemParameters]::PrimaryScreenHeight
    $items.Add(@{ Name = "Tela"; Detail = "${sw}×${sh} px"; Ok = $true })

    try {
        $d = [System.IO.DriveInfo]::new("C:\")
        $freeGb = [Math]::Round($d.AvailableFreeSpace / 1GB, 0)
        $totDiskGb = [Math]::Round($d.TotalSize / 1GB, 0)
        $items.Add(@{ Name = "Armazenamento"; Detail = "C: $freeGb GB livres de $totDiskGb GB"; Ok = ($freeGb -gt 10) })
    } catch {}

    $netOk = $false; $netDetail = "Offline"
    try {
        $ping = New-Object System.Net.NetworkInformation.Ping
        $rep = $ping.Send("8.8.8.8", 1200)
        if ($rep.Status -eq "Success") { $netOk = $true; $netDetail = "Online · $($rep.RoundtripTime) ms" }
    } catch {}
    $items.Add(@{ Name = "Internet"; Detail = $netDetail; Ok = $netOk })

    try {
        $snd = (Get-CimInstance Win32_SoundDevice -ErrorAction SilentlyContinue | Select-Object -First 1).Name
        $items.Add(@{ Name = "Áudio"; Detail = $(if ($snd) { $snd } else { "Dispositivo padrão" }); Ok = $true })
    } catch { $items.Add(@{ Name = "Áudio"; Detail = "Ativo"; Ok = $true }) }

    $hasApi = ($script:AppData.Config.Provider -ne "local") -and (-not [string]::IsNullOrWhiteSpace($script:AppData.Config.ApiKey))
    $aiTxt = if ($hasApi) { "$($script:AppData.Config.Provider.ToUpperInvariant()) configurada ($($script:AppData.Config.Model))" } else { "Modo Local (sem API externa)" }
    $items.Add(@{ Name = "Assistente IA"; Detail = $aiTxt; Ok = $true })

    $okCount = 0
    foreach ($it in $items) {
        if ($it.Ok) { $okCount++ }
        $row = New-Object System.Windows.Controls.DockPanel
        $row.Margin = New-Object System.Windows.Thickness(0, 2, 0, 5)

        $badge = New-Object System.Windows.Controls.TextBlock
        $badge.Text = if ($it.Ok) { "OK" } else { "ALERTA" }
        $badge.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor $(if ($it.Ok) { "#4ADE80" } else { "#FBBF24" })))
        $badge.FontSize = 10
        $badge.FontWeight = "Bold"
        $badge.VerticalAlignment = "Center"
        [System.Windows.Controls.DockPanel]::SetDock($badge, "Right")

        $info = New-Object System.Windows.Controls.StackPanel
        $t1 = New-Object System.Windows.Controls.TextBlock
        $t1.Text = "☑ $($it.Name)"
        $t1.Foreground = [System.Windows.Media.Brushes]::White
        $t1.FontSize = 11.5
        $t1.FontWeight = "SemiBold"

        $t2 = New-Object System.Windows.Controls.TextBlock
        $t2.Text = $it.Detail
        $t2.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#A1A1AA"))
        $t2.FontSize = 10
        $t2.TextTrimming = "CharacterEllipsis"
        $t2.MaxWidth = 250

        $null = $info.Children.Add($t1)
        $null = $info.Children.Add($t2)
        $null = $row.Children.Add($badge)
        $null = $row.Children.Add($info)
        $null = $PcCheckList.Children.Add($row)
    }

    $PcCheckCountTxt.Text = "$okCount / $($items.Count)"
    $alerts = $items.Count - $okCount
    $PcCheckSummaryTxt.Text = "CONCLUÍDO · $okCount OK · $alerts ALERTAS"
}

function Add-ChatMessage([string]$role, [string]$text) {
    $isUser = ($role -eq "user")
    $bubble = New-Object System.Windows.Controls.Border
    $bubble.MaxWidth = 390
    $bubble.HorizontalAlignment = if ($isUser) { "Right" } else { "Left" }
    $bubble.Margin = New-Object System.Windows.Thickness(0, 0, 0, 8)
    $bubble.Padding = New-Object System.Windows.Thickness(12, 8, 12, 8)
    $bubble.CornerRadius = if ($isUser) { New-Object System.Windows.CornerRadius(16, 16, 4, 16) } else { New-Object System.Windows.CornerRadius(16, 16, 16, 4) }
    if ($isUser) {
        $lg = New-Object System.Windows.Media.LinearGradientBrush((ConvertFrom-HexColor "#7C3AED"), (ConvertFrom-HexColor "#4F46E5"), 45)
        $bubble.Background = $lg
    } else {
        $bubble.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#12FFFFFF"))
        $bubble.BorderThickness = New-Object System.Windows.Thickness(1)
        $bubble.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#16FFFFFF"))
    }
    $tb = New-Object System.Windows.Controls.TextBlock
    $tb.Text = $text
    $tb.Foreground = if ($isUser) { [System.Windows.Media.Brushes]::White } else { New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#E4E4E7")) }
    $tb.FontSize = 13
    $tb.TextWrapping = "Wrap"
    $tb.LineHeight = 19
    $bubble.Child = $tb
    $null = $ChatMessages.Children.Add($bubble)
    $ChatScroll.ScrollToEnd()
    return $tb
}

# --- Assistant Logic ---
function Invoke-Assistant([string]$text) {
    $low = $text.ToLowerInvariant().Trim()

    if ($low -match "analisar espa[çc]o|ver lixo|armazenamento") {
        $r = Invoke-StorageAnalyze
        return @{ Reply = "Análise de Armazenamento:`n• Temporários: $(Format-Bytes $r.TempBytes) ($($r.TempFiles) arquivos)`n• Lixeira: $(Format-Bytes $r.RbBytes) ($($r.RbItems) itens)`n• Total liberável: $(Format-Bytes $r.Total)`n• Livre no disco: $(Format-Bytes $r.Free) de $(Format-Bytes $r.DiskTotal)`n`nDigite `"limpar pc`" para liberar esse espaço!" }
    }
    if ($low -match "limpar pc|limpar armazenamento|liberar espa[çc]o|limpar temp") {
        $r = Invoke-StorageClean
        return @{ Reply = "Limpeza concluída!`n• Espaço liberado: $(Format-Bytes $r.Freed)`n• Arquivos removidos: $($r.Deleted) (+ Lixeira: $(Format-Bytes $r.RbFreed))`n• Livre agora no disco: $(Format-Bytes $r.Free)" }
    }
    if ($low -match "pomodoro") {
        return @{ Reply = "Pomodoro de 25 minutos iniciado!"; TimerSec = (25 * 60); TimerLabel = "Pomodoro" }
    }
    if ($low -match "(?:timer|alarme|cron[oô]metro|lembrete)\s+(?:de\s+)?(\d+)\s*(s|seg|segundos?|m|min|minutos?|h|horas?)") {
        $val = [int]$Matches[1]
        $u = $Matches[2]
        $secs = if ($u.StartsWith("h")) { $val * 3600 } elseif ($u.StartsWith("m")) { $val * 60 } else { $val }
        $desc = if ($u.StartsWith("h")) { "${val}h" } elseif ($u.StartsWith("m")) { "${val} min" } else { "${val}s" }
        return @{ Reply = "Timer de $desc iniciado!"; TimerSec = [Math]::Max(1, $secs); TimerLabel = "Timer $desc" }
    }
    if ($low -in @("parar timer", "cancelar timer", "stop timer")) {
        return @{ Reply = "Timer cancelado."; StopTimer = $true }
    }
    if ($text -match "^(?:anotar|nota|lembrar(?:\s+de)?)\s+(.+)$") {
        $note = $Matches[1].Trim()
        $script:AppData.Notes += @{ Text = $note; Created = (Get-Date).ToString("dd/MM HH:mm") }
        Save-AppData
        return @{ Reply = "Anotado: `"$note`"" }
    }
    if ($low -in @("notas", "ver notas", "minhas notas", "listar notas")) {
        if ($script:AppData.Notes.Count -eq 0) { return @{ Reply = "Você ainda não tem notas salvas. Digite `"anotar ...`" para criar uma." } }
        $lines = $script:AppData.Notes | Select-Object -Last 8 | ForEach-Object { "• $($_.Text) ($($_.Created))" }
        return @{ Reply = "Suas notas:`n" + ($lines -join "`n") }
    }
    if ($low -in @("limpar notas", "apagar notas")) {
        $script:AppData.Notes = @()
        Save-AppData
        return @{ Reply = "Todas as notas foram apagadas." }
    }
    if ($low.StartsWith("abrir ")) {
        $t = $low.Substring(6).Trim()
        $map = @{
            "calculadora" = "calc.exe"; "bloco de notas" = "notepad.exe"; "notepad" = "notepad.exe"
            "explorer" = "explorer.exe"; "arquivos" = "explorer.exe"; "terminal" = "wt.exe"
            "youtube" = "https://www.youtube.com"; "github" = "https://github.com"
            "google" = "https://www.google.com"; "spotify" = "https://open.spotify.com"
        }
        foreach ($k in $map.Keys) {
            if ($t.Contains($k)) {
                Start-Process $map[$k]
                return @{ Reply = "Abrindo $k." }
            }
        }
    }
    if ($text -match "^(?:pesquisar|buscar|google)\s+(.+)$") {
        $q = [System.Uri]::EscapeDataString($Matches[1].Trim())
        Start-Process "https://www.google.com/search?q=$q"
        return @{ Reply = "Pesquisando por `"$($Matches[1].Trim())`" no Google." }
    }

    # Gemini / OpenAI API
    $cfg = $script:AppData.Config
    if ($cfg.Provider -eq "gemini" -and -not [string]::IsNullOrWhiteSpace($cfg.ApiKey)) {
        $model = if ([string]::IsNullOrWhiteSpace($cfg.Model)) { "gemini-3.8-flash" } else { $cfg.Model.Trim() }
        $url = "https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=$($cfg.ApiKey.Trim())"
        $recent = @($script:History | Where-Object { $_.parts } | Select-Object -Last 8)
        $contentsList = New-Object System.Collections.Generic.List[object]
        foreach ($h in $recent) { $contentsList.Add($h) }
        $contentsList.Add(@{ role = "user"; parts = @(@{ text = $text }) })

        $bodyObj = @{
            system_instruction = @{ parts = @(@{ text = "Você é $($cfg.AssistantName), uma assistente virtual concisa e útil em uma Ilha Dinâmica no Windows. Responda em português." }) }
            contents = $contentsList.ToArray()
        }
        $json = $bodyObj | ConvertTo-Json -Depth 10
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)

        for ($attempt = 1; $attempt -le 3; $attempt++) {
            try {
                $resp = Invoke-RestMethod -Uri $url -Method Post -ContentType "application/json; charset=utf-8" -Body $bytes -TimeoutSec 25
                $reply = $resp.candidates[0].content.parts[0].text
                if ($resp.usageMetadata -and $resp.usageMetadata.totalTokenCount) {
                    Record-Tokens "gemini" ([long]$resp.usageMetadata.totalTokenCount)
                }
                $script:History.Add(@{ role = "user"; parts = @(@{ text = $text }) })
                $script:History.Add(@{ role = "model"; parts = @(@{ text = $reply }) })
                return @{ Reply = $reply }
            } catch {
                $status = $null
                try { $status = [int]$_.Exception.Response.StatusCode } catch {}
                if (($status -eq 503 -or $status -eq 429) -and $attempt -lt 3) {
                    Start-Sleep -Milliseconds 900
                    continue
                }
                $detail = $_.Exception.Message
                try {
                    $sr = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
                    $rawErr = $sr.ReadToEnd() | ConvertFrom-Json
                    if ($rawErr.error.message) { $detail = $rawErr.error.message }
                } catch {}
                return @{ Reply = "Erro na API Gemini ($status): $detail" }
            }
        }
    }

    if ($cfg.Provider -eq "claude" -and -not [string]::IsNullOrWhiteSpace($cfg.ApiKey)) {
        try {
            $model = if ([string]::IsNullOrWhiteSpace($cfg.Model)) { "claude-sonnet-4-20250514" } else { $cfg.Model.Trim() }
            $url = "https://api.anthropic.com/v1/messages"
            $script:History.Add(@{ role = "user"; content = $text })
            $msgs = @($script:History | Select-Object -Last 10 | ForEach-Object {
                @{ role = $(if ($_.role -eq "model") { "assistant" } else { $_.role }); content = $(if ($_.content) { $_.content } else { $_.parts[0].text }) }
            })
            $bodyObj = @{
                model = $model
                max_tokens = 1024
                system = "Você é $($cfg.AssistantName), uma assistente virtual concisa e útil em uma Ilha Dinâmica no Windows. Responda em português."
                messages = $msgs
            }
            $json = $bodyObj | ConvertTo-Json -Depth 10
            $headers = @{
                "x-api-key" = $cfg.ApiKey.Trim()
                "anthropic-version" = "2023-06-01"
            }
            $resp = Invoke-RestMethod -Uri $url -Method Post -Headers $headers -ContentType "application/json; charset=utf-8" -Body ([System.Text.Encoding]::UTF8.GetBytes($json)) -TimeoutSec 25
            $reply = $resp.content[0].text
            if ($resp.usage) {
                $tok = [long]$resp.usage.input_tokens + [long]$resp.usage.output_tokens
                Record-Tokens "claude" $tok
            }
            $script:History.Add(@{ role = "assistant"; content = $reply })
            return @{ Reply = $reply }
        } catch {
            return @{ Reply = "Erro na API Claude: $($_.Exception.Message)" }
        }
    }

    if ($cfg.Provider -eq "openai" -and -not [string]::IsNullOrWhiteSpace($cfg.ApiKey)) {
        try {
            $model = if ([string]::IsNullOrWhiteSpace($cfg.Model)) { "gpt-4o-mini" } else { $cfg.Model.Trim() }
            $base = if ([string]::IsNullOrWhiteSpace($cfg.OpenAiBaseUrl)) { "https://api.openai.com/v1" } else { $cfg.OpenAiBaseUrl.TrimEnd('/') }
            $url = "$base/chat/completions"
            $script:History.Add(@{ role = "user"; content = $text })
            $msgs = @(@{ role = "system"; content = "Você é $($cfg.AssistantName), uma assistente virtual concisa e útil em uma Ilha Dinâmica no Windows. Responda em português." })
            $msgs += @($script:History | Select-Object -Last 10 | ForEach-Object { @{ role = $_.role; content = $(if ($_.content) { $_.content } else { $_.parts[0].text }) } })
            $json = @{ model = $model; messages = $msgs } | ConvertTo-Json -Depth 10
            $headers = @{ Authorization = "Bearer $($cfg.ApiKey.Trim())" }
            $resp = Invoke-RestMethod -Uri $url -Method Post -Headers $headers -ContentType "application/json; charset=utf-8" -Body ([System.Text.Encoding]::UTF8.GetBytes($json)) -TimeoutSec 25
            $reply = $resp.choices[0].message.content
            if ($resp.usage -and $resp.usage.total_tokens) {
                Record-Tokens "openai" ([long]$resp.usage.total_tokens)
            }
            $script:History.Add(@{ role = "assistant"; content = $reply })
            return @{ Reply = $reply }
        } catch {
            return @{ Reply = "Erro na API OpenAI: $($_.Exception.Message)" }
        }
    }

    # Local fallback
    if ($low -match "hora|hor[áa]rio") { return @{ Reply = "Agora são $((Get-Date).ToString('HH:mm'))." } }
    if ($low -match "status|cpu|ram|mem[óo]ria|pc") {
        $cpu = if ($script:CpuCounter) { [Math]::Round($script:CpuCounter.NextValue(), 1) } else { 0 }
        $totRam = [Math]::Round($script:CompInfo.TotalPhysicalMemory / 1GB, 1)
        $availRam = [Math]::Round($script:CompInfo.AvailablePhysicalMemory / 1GB, 1)
        $usedRam = [Math]::Round($totRam - $availRam, 1)
        $ramPct = [int][Math]::Round(($usedRam / $totRam) * 100)
        return @{ Reply = "Status do Sistema:`n• CPU: $cpu%`n• RAM: $usedRam / $totRam GB ($ramPct%)" }
    }
    if ($low -match "ajuda|comandos") {
        return @{ Reply = "Comandos locais:`n• limpar pc / analisar espaço`n• timer 5 min / pomodoro`n• status pc`n• anotar <texto> / ver notas`n• abrir youtube / abrir calculadora / pesquisar <algo>`n`nConfigure Gemini ou OpenAI nas Configurações para chat livre!" }
    }
    return @{ Reply = "Estou no modo local. Tente `"limpar pc`", `"status pc`", `"pomodoro`", `"anotar ...`", ou configure sua chave Gemini/OpenAI nas Configurações!" }
}

function Send-UserMessage([string]$msg) {
    $clean = $msg.Trim()
    if ([string]::IsNullOrEmpty($clean)) { return }
    $null = Add-ChatMessage "user" $clean
    $ChatInput.Text = ""
    $replyTb = Add-ChatMessage "assistant" "Pensando..."
    [System.Windows.Forms.Application]::DoEvents()

    $res = Invoke-Assistant $clean
    $replyTb.Text = $res.Reply
    $ChatScroll.ScrollToEnd()
    Speak-Text $res.Reply

    if ($res.TimerSec) {
        $script:TimerTotal = [int]$res.TimerSec
        $script:TimerRemaining = $script:TimerTotal
        $script:TimerLabel = $res.TimerLabel
        $script:TimerRunning = $true
    } elseif ($res.StopTimer) {
        $script:TimerRunning = $false
        $script:TimerRemaining = 0
        $script:TimerTotal = 0
    }
    Update-LiveStatus
}

function Update-LiveStatus {
    $now = Get-Date
    $CompactClock.Text = $now.ToString("HH:mm")
    $DashClock.Text = $now.ToString("HH:mm")
    $DashDate.Text = $now.ToString("dddd · dd MMM yyyy", [System.Globalization.CultureInfo]::GetCultureInfo("pt-BR"))

    $cpu = if ($script:CpuCounter) { [Math]::Round($script:CpuCounter.NextValue(), 1) } else { 0 }
    $totRam = $script:CompInfo.TotalPhysicalMemory
    $availRam = $script:CompInfo.AvailablePhysicalMemory
    $ramPct = if ($totRam -gt 0) { [int][Math]::Round((($totRam - $availRam) / $totRam) * 100) } else { 0 }
    $diskPct = 0
    try {
        $d = [System.IO.DriveInfo]::new("C:\")
        if ($d.TotalSize -gt 0) { $diskPct = [int][Math]::Round((($d.TotalSize - $d.AvailableFreeSpace) / $d.TotalSize) * 100) }
    } catch {}

    $SysBadge.Text = "CPU $cpu% · RAM $ramPct%"
    $CpuGaugeTxt.Text = "$([int][Math]::Round($cpu))"
    $RamGaugeTxt.Text = "$ramPct"
    $DiskGaugeTxt.Text = "$diskPct"
    $CpuArc.Data = Build-ArcGeometry $cpu 40 4
    $RamArc.Data = Build-ArcGeometry $ramPct 40 4
    $DiskArc.Data = Build-ArcGeometry $diskPct 40 4

    # Live System Sparkline + Compact Mini Bars
    if (-not $script:CpuSpark) { $script:CpuSpark = New-Object System.Collections.Generic.List[double] }
    $script:CpuSpark.Add([Math]::Max(5, [Math]::Min(100, $cpu)))
    if ($script:CpuSpark.Count -gt 20) { $script:CpuSpark.RemoveAt(0) }
    $pts = New-Object System.Windows.Media.PointCollection
    for ($i = 0; $i -lt $script:CpuSpark.Count; $i++) {
        $pts.Add((New-Object System.Windows.Point(($i * 9), (20 - ($script:CpuSpark[$i] * 0.18)))))
    }
    $SysSparkline.Points = $pts

    $today = $now.ToString("yyyy-MM-dd")
    $secToday = if ($script:AppData.DailyScreenSeconds.ContainsKey($today)) { [long]$script:AppData.DailyScreenSeconds[$today] } else { 0 }
    $ts = [TimeSpan]::FromSeconds($secToday)
    $DashScreenTime.Text = if ($ts.TotalHours -ge 1) { "$([int]$ts.TotalHours)h $($ts.Minutes)m" } else { "$($ts.Minutes)m $($ts.Seconds)s" }

    $ps = [System.Windows.Forms.SystemInformation]::PowerStatus
    if (-not ($ps.BatteryChargeStatus -band [System.Windows.Forms.BatteryChargeStatus]::NoSystemBattery)) {
        $bp = [int][Math]::Round($ps.BatteryLifePercent * 100)
        $SysBadge.Text = "CPU $cpu% · RAM $ramPct% · 🔋 $bp%"
    }

    $script:GitCacheTick++
    if ($script:GitCacheTick -ge 300) {
        $script:GitCacheTick = 0
        Update-GitStats
        Render-GitHeatmap
    }
    $DashGitCommits.Text = "$($script:GitTotal)"
    $DashGitSub.Text = $script:GitSubLabel

    $script:LocalAiScanTick++
    if ($script:LocalAiScanTick -ge 60) {
        $script:LocalAiScanTick = 0
        Update-LocalAiUsage
    }

    $gemApi = if ($script:AppData.ProviderTokens.ContainsKey("gemini")) { [long]$script:AppData.ProviderTokens["gemini"] } else { [long]0 }
    $claApi = if ($script:AppData.ProviderTokens.ContainsKey("claude")) { [long]$script:AppData.ProviderTokens["claude"] } else { [long]0 }
    $oaiApi = if ($script:AppData.ProviderTokens.ContainsKey("openai")) { [long]$script:AppData.ProviderTokens["openai"] } else { [long]0 }

    $gemTok = $gemApi + $script:LocalGemTokens
    $claTok = $claApi + $script:LocalClaTokens
    $oaiTok = $oaiApi + $script:LocalOaiTokens
    $totTok = $gemTok + $claTok + $oaiTok
    $todayTok = if ($script:AppData.DailyTokens.ContainsKey($today)) { [long]$script:AppData.DailyTokens[$today] } else { [long]0 }

    $GeminiGaugeTxt.Text = Format-Tokens $gemTok
    $ClaudeGaugeTxt.Text = Format-Tokens $claTok
    $OpenAiGaugeTxt.Text = Format-Tokens $oaiTok

    $denom = [Math]::Max(1, $totTok)
    $gemPct = if ($gemTok -gt 0) { [Math]::Max(12, ($gemTok * 100.0 / $denom)) } else { 0 }
    $claPct = if ($claTok -gt 0) { [Math]::Max(12, ($claTok * 100.0 / $denom)) } else { 0 }
    $oaiPct = if ($oaiTok -gt 0) { [Math]::Max(12, ($oaiTok * 100.0 / $denom)) } else { 0 }

    $GeminiArc.Data = Build-ArcGeometry $gemPct 42 4
    $ClaudeArc.Data = Build-ArcGeometry $claPct 42 4
    $OpenAiArc.Data = Build-ArcGeometry $oaiPct 42 4

    $tools = Detect-AiTools
    $DashAiHeader.Text = if ($tools.Count -gt 0) { "<> $(($tools | Select-Object -First 2) -join ' · ')".ToUpperInvariant() } else { "<> IA TOKENS" }

    $hasApi = ($script:AppData.Config.Provider -ne "local") -and (-not [string]::IsNullOrWhiteSpace($script:AppData.Config.ApiKey))
    if ($hasApi) {
        $provLabel = switch ($script:AppData.Config.Provider) { "openai" { "OpenAI" } "claude" { "Claude" } default { "Gemini" } }
        $AiStatusTxt.Text = "● IA: $provLabel"
        $AiStatusTxt.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#34D399"))
        $AiStatusPill.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#4534D399"))
        $DashAiSub.Text = "Total: $(Format-Tokens $totTok) · Hoje: $(Format-Tokens $todayTok) · $(Get-StreakDays)d"
    } else {
        $AiStatusTxt.Text = "IA: Local (Conectar ↗)"
        $AiStatusTxt.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#FBBF24"))
        $AiStatusPill.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#40FBBF24"))
        $DashAiSub.Text = "Clique para conectar API ↗"
    }

    Update-7DayBars $ScreenBars $script:AppData.DailyScreenSeconds "#A78BFA"
    Update-MediaStatus

    if ($script:TimerRemaining -gt 0) {
        $ActivityTitle.Text = $script:TimerLabel
        $ActivityTime.Text = [TimeSpan]::FromSeconds($script:TimerRemaining).ToString("mm\:ss")
        $TxtTimerToggle.Text = if ($script:TimerRunning) { "⏸" } else { "▶" }
        $ratio = if ($script:TimerTotal -gt 0) { $script:TimerRemaining / $script:TimerTotal } else { 0 }
        $ActivityProgress.Width = [Math]::Max(4, 175 * $ratio)
        if ($script:Mode -eq "Compact") { Switch-Mode "Activity" }
    } elseif ($script:WellnessActive) {
        $ActivityProgress.Width = [Math]::Max(4, 175 * ($script:WellnessSecondsLeft / 20.0))
    } elseif ($script:Mode -eq "Activity") {
        Switch-Mode "Compact"
    }
    $WellnessStatsTxt.Text = "Água: $($script:AppData.WaterToday) copos · Pausas: $($script:AppData.BreaksToday) hoje"
}

function Rebuild-Shelf {
    $ShelfItems.Children.Clear()
    $ShelfBar.Visibility = if ($script:ShelfPaths.Count -gt 0) { "Visible" } else { "Collapsed" }
    foreach ($p in @($script:ShelfPaths)) {
        $name = [System.IO.Path]::GetFileName($p)
        if ([string]::IsNullOrEmpty($name)) { $name = $p }
        $pill = New-Object System.Windows.Controls.Border
        $pill.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#1CFFFFFF"))
        $pill.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#2AFFFFFF"))
        $pill.BorderThickness = New-Object System.Windows.Thickness(1)
        $pill.CornerRadius = New-Object System.Windows.CornerRadius(10)
        $pill.Padding = New-Object System.Windows.Thickness(8, 4, 6, 4)
        $pill.Margin = New-Object System.Windows.Thickness(0, 0, 6, 0)
        $pill.Cursor = [System.Windows.Input.Cursors]::Hand
        $pill.ToolTip = $p

        $row = New-Object System.Windows.Controls.StackPanel
        $row.Orientation = "Horizontal"
        $lbl = New-Object System.Windows.Controls.TextBlock
        $icon = if (Test-Path $p -PathType Container) { "📁 " } else { "📄 " }
        $lbl.Text = $icon + $(if ($name.Length -gt 18) { $name.Substring(0, 16) + "…" } else { $name })
        $lbl.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#E4E4E7"))
        $lbl.FontSize = 11.5
        $lbl.VerticalAlignment = "Center"
        $pathCopy = $p
        $lbl.Add_MouseLeftButtonUp({ try { Start-Process $pathCopy } catch {} }.GetNewClosure())

        $rem = New-Object System.Windows.Controls.Button
        $rem.Content = "×"
        $rem.Background = [System.Windows.Media.Brushes]::Transparent
        $rem.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#A1A1AA"))
        $rem.BorderThickness = New-Object System.Windows.Thickness(0)
        $rem.FontSize = 13
        $rem.Margin = New-Object System.Windows.Thickness(6, -1, 0, 0)
        $rem.Cursor = [System.Windows.Input.Cursors]::Hand
        $rem.Add_Click({
            $null = $script:ShelfPaths.Remove($pathCopy)
            Rebuild-Shelf
        }.GetNewClosure())

        $null = $row.Children.Add($lbl)
        $null = $row.Children.Add($rem)
        $pill.Child = $row
        $null = $ShelfItems.Children.Add($pill)
    }
}

# --- Wire Events ---
$Window.Add_Loaded({
    $Window.Left = ([System.Windows.SystemParameters]::PrimaryScreenWidth - $Window.Width) / 2.0
    $Window.Top = 0

    foreach ($orb in @(
        @{ Spin = $NeoOrbit1; Sec = 8.0 },
        @{ Spin = $NeoOrbit2; Sec = 12.0 }
    )) {
        $anim = New-Object System.Windows.Media.Animation.DoubleAnimation(0, 360, [TimeSpan]::FromSeconds($orb.Sec))
        $anim.RepeatBehavior = [System.Windows.Media.Animation.RepeatBehavior]::Forever
        $orb.Spin.BeginAnimation([System.Windows.Media.RotateTransform]::AngleProperty, $anim)
    }

    # Smooth 60fps Hertz Wave Animation (GPU DoubleAnimation, 0% PS CPU)
    $sine = New-Object System.Windows.Media.Animation.SineEase
    $sine.EasingMode = "EaseInOut"
    foreach ($wb in @(
        @{ Bar = $MiniBar1; From = 3.0; To = 11.0; Ms = 420 },
        @{ Bar = $MiniBar2; From = 10.0; To = 4.0; Ms = 530 },
        @{ Bar = $MiniBar3; From = 4.0; To = 12.0; Ms = 370 },
        @{ Bar = $MiniBar4; From = 9.0; To = 3.5; Ms = 480 }
    )) {
        $wa = New-Object System.Windows.Media.Animation.DoubleAnimation($wb.From, $wb.To, [TimeSpan]::FromMilliseconds($wb.Ms))
        $wa.AutoReverse = $true
        $wa.RepeatBehavior = [System.Windows.Media.Animation.RepeatBehavior]::Forever
        $wa.EasingFunction = $sine
        $wb.Bar.BeginAnimation([System.Windows.FrameworkElement]::HeightProperty, $wa)
    }

    # Natural Bot Eye Blink
    $blinkTimer = New-Object System.Windows.Threading.DispatcherTimer
    $blinkTimer.Interval = [TimeSpan]::FromSeconds(4.2)
    $blinkTimer.Add_Tick({
        $blink = New-Object System.Windows.Media.Animation.DoubleAnimation(5.5, 1.2, [TimeSpan]::FromMilliseconds(110))
        $blink.AutoReverse = $true
        foreach ($eye in @($CompactEyeL, $CompactEyeR, $ActivityEyeL, $ActivityEyeR, $HeaderEyeL, $HeaderEyeR)) {
            $eye.BeginAnimation([System.Windows.FrameworkElement]::HeightProperty, $blink)
        }
    })
    $blinkTimer.Start()

    $CfgName.Text = $script:AppData.Config.AssistantName
    $CfgWellness.IsChecked = [bool]$script:AppData.Config.WellnessEnabled
    $CfgApiKey.Password = $script:AppData.Config.ApiKey
    $CfgModel.Text = $script:AppData.Config.Model
    $CfgBaseUrl.Text = $script:AppData.Config.OpenAiBaseUrl

    foreach ($it in $CfgTheme.Items) { if ($it.Tag -eq $script:AppData.Config.Theme) { $CfgTheme.SelectedItem = $it; break } }
    foreach ($it in $CfgVoiceProfile.Items) { if ($it.Tag -eq $script:AppData.Config.VoiceProfile) { $CfgVoiceProfile.SelectedItem = $it; break } }
    foreach ($it in $CfgProvider.Items) { if ($it.Tag -eq $script:AppData.Config.Provider) { $CfgProvider.SelectedItem = $it; break } }

    Apply-Theme $script:AppData.Config.Theme
    Apply-NotchStyle
    Apply-WidgetsVisibility
    Apply-CardLanguage
    Init-NotificationWatcher

    $helper = New-Object System.Windows.Interop.WindowInteropHelper($Window)
    $script:WindowHwnd = $helper.Handle
    $src = [System.Windows.Interop.HwndSource]::FromHwnd($script:WindowHwnd)
    $src.AddHook([System.Windows.Interop.HwndSourceHook]{
        param([IntPtr]$hwnd, [int]$msg, [IntPtr]$wParam, [IntPtr]$lParam, [ref]$handled)
        if ($msg -eq 0x0312 -and $wParam.ToInt32() -eq $script:HotkeyId) {
            if ($script:IsHiddenFullscreen) {
                $script:IsHiddenFullscreen = $false
                $Window.IsHitTestVisible = $true
                $Window.BeginAnimation([System.Windows.UIElement]::OpacityProperty, (New-Object System.Windows.Media.Animation.DoubleAnimation(1, [TimeSpan]::FromMilliseconds(180))))
            }
            if ($script:Mode -eq "Expanded") {
                Switch-Mode "Compact"
            } else {
                Switch-Mode "Expanded"
                $null = $Window.Activate()
            }
            $handled.Value = $true
        }
        return [IntPtr]::Zero
    })
    Apply-GlobalHotkey
    $TxtTtsIcon.Text = if ($script:AppData.Config.VoiceEnabled) { "🔊" } else { "🔇" }
    $null = Add-ChatMessage "assistant" "🧀 Bem-vindo ao NotchfyU🧀I! Eu sou $($script:AppData.Config.AssistantName). Aperte Alt + S para abrir ou Ctrl+M para falar por voz!"
    Update-LiveStatus

    if (-not $script:AppData.FirstRunDone) {
        $script:AppData.FirstRunDone = $true
        Save-AppData
        $script:WellnessActive = $true
        $script:WellnessType = "welcome"
        $script:WellnessSecondsLeft = 8
        $ActivityTitle.Text = "Bem-vindo ao NotchfyU🧀I"
        $ActivityTime.Text = "Uai!"
        $TxtTimerToggle.Text = "🧀"
        $ActivityProgress.Width = 175
        Switch-Mode "Activity"
        Speak-Text "Bem-vindo ao Notchfy Uai!"
    }
})

$CompactView.Add_MouseLeftButtonUp({ Switch-Mode "Expanded" })
$ActivityOrbBtn.Add_MouseLeftButtonUp({ Switch-Mode "Expanded" })
$ActivityInfoBtn.Add_MouseLeftButtonUp({ Switch-Mode "Expanded" })
$BtnCollapse.Add_Click({ Switch-Mode "Compact" })
$BtnClose.Add_Click({ Save-AppData; $Window.Close() })

$IslandBorder.Add_MouseEnter({
    if ($script:Mode -eq "Compact") {
        $e = New-Object System.Windows.Media.Animation.BackEase; $e.EasingMode = "EaseOut"; $e.Amplitude = 0.3
        $a = New-Object System.Windows.Media.Animation.DoubleAnimation(222, [TimeSpan]::FromMilliseconds(220)); $a.EasingFunction = $e
        $IslandBorder.BeginAnimation([System.Windows.FrameworkElement]::WidthProperty, $a)
    }
})
$IslandBorder.Add_MouseLeave({
    if ($script:Mode -eq "Compact") {
        $e = New-Object System.Windows.Media.Animation.CubicEase; $e.EasingMode = "EaseOut"
        $a = New-Object System.Windows.Media.Animation.DoubleAnimation(206, [TimeSpan]::FromMilliseconds(220)); $a.EasingFunction = $e
        $IslandBorder.BeginAnimation([System.Windows.FrameworkElement]::WidthProperty, $a)
    }
})

$BtnTimerToggle.Add_Click({
    if ($script:WellnessActive) {
        if ($script:WellnessType -eq "water") { $script:AppData.WaterToday++ } else { $script:AppData.BreaksToday++ }
        $script:WellnessActive = $false
        $script:WellnessSecondsLeft = 0
        Save-AppData
        Switch-Mode "Compact"
        Update-LiveStatus
        return
    }
    if ($script:TimerRemaining -gt 0) { $script:TimerRunning = -not $script:TimerRunning; Update-LiveStatus }
})
$BtnTimerStop.Add_Click({
    if ($script:WellnessActive) {
        $script:WellnessActive = $false
        $script:WellnessSecondsLeft = 0
        Switch-Mode "Compact"
        Update-LiveStatus
        return
    }
    $script:TimerRunning = $false; $script:TimerRemaining = 0; $script:TimerTotal = 0; Update-LiveStatus
})
$BtnTestWellness.Add_Click({ Trigger-WellnessNotification })

$NavDashboardBtn.Add_Click({ Switch-Tab "Dashboard" })
$NavNotifsBtn.Add_Click({
    $script:UnreadNotifs = 0
    $NavNotifsTxt.Text = ""
    Switch-Tab "Notifs"
    Render-NotifsFeed
})
$BtnClearNotifs.Add_Click({
    $script:NotifItems.Clear()
    $script:UnreadNotifs = 0
    $NavNotifsTxt.Text = ""
    Render-NotifsFeed
})
$NavAiHubBtn.Add_Click({ Switch-Tab "AiHub"; Render-AiHub $script:HubProvider })
$HubTabGemini.Add_Click({ Render-AiHub "gemini" })
$HubTabClaude.Add_Click({ Render-AiHub "claude" })
$HubTabOpenAi.Add_Click({ Render-AiHub "openai" })
$NavPcCheckBtn.Add_Click({ Switch-Tab "PcCheck"; Run-PcCheckup })
$BtnRunPcCheck.Add_Click({ Run-PcCheckup })
$NavMusicBtn.Add_Click({ Switch-Tab "Music"; Update-MediaStatus })
function Render-Kanban {
    $cols = @(
        @{ Status = "todo";  List = $ListTodo;  Count = $CountTodo },
        @{ Status = "doing"; List = $ListDoing; Count = $CountDoing },
        @{ Status = "done";  List = $ListDone;  Count = $CountDone }
    )
    foreach ($col in $cols) {
        $col.List.Children.Clear()
        $items = @($script:AppData.Tasks | Where-Object { $_.Status -eq $col.Status })
        $col.Count.Text = "$($items.Count)"

        foreach ($task in $items) {
            $card = New-Object System.Windows.Controls.Border
            $card.Background = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#14FFFFFF"))
            $card.BorderBrush = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#20FFFFFF"))
            $card.BorderThickness = New-Object System.Windows.Thickness(1)
            $card.CornerRadius = New-Object System.Windows.CornerRadius(10)
            $card.Padding = New-Object System.Windows.Thickness(8, 6, 8, 6)
            $card.Margin = New-Object System.Windows.Thickness(0, 0, 0, 6)
            $card.Cursor = [System.Windows.Input.Cursors]::Hand

            $tId = $task.Id
            $card.Add_MouseMove({
                param($s, $ev)
                if ($ev.LeftButton -eq [System.Windows.Input.MouseButtonState]::Pressed) {
                    $data = New-Object System.Windows.DataObject([System.Windows.DataFormats]::UnicodeText, "KANBAN_TASK:$tId")
                    $null = [System.Windows.DragDrop]::DoDragDrop($s, $data, [System.Windows.DragDropEffects]::Move)
                }
            }.GetNewClosure())

            $sp = New-Object System.Windows.Controls.StackPanel
            $top = New-Object System.Windows.Controls.DockPanel
            $top.Margin = New-Object System.Windows.Thickness(0, 0, 0, 3)

            $pCol = switch ($task.Priority) { "high" { "#F87171" } "low" { "#34D399" } default { "#FACC15" } }
            $pLbl = switch ($task.Priority) { "high" { "Alta" } "low" { "Baixa" } default { "Média" } }
            $badge = New-Object System.Windows.Controls.TextBlock
            $badge.Text = $pLbl; $badge.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor $pCol))
            $badge.FontSize = 9.5; $badge.FontWeight = "Bold"; $badge.VerticalAlignment = "Center"

            $delBtn = New-Object System.Windows.Controls.Button
            $delBtn.Content = "×"; $delBtn.Background = [System.Windows.Media.Brushes]::Transparent
            $delBtn.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#71717A"))
            $delBtn.BorderThickness = New-Object System.Windows.Thickness(0); $delBtn.FontSize = 12
            $delBtn.Cursor = [System.Windows.Input.Cursors]::Hand; $delBtn.HorizontalAlignment = "Right"
            [System.Windows.Controls.DockPanel]::SetDock($delBtn, "Right")
            $delBtn.Add_Click({
                $script:AppData.Tasks = @($script:AppData.Tasks | Where-Object { $_.Id -ne $tId })
                Save-AppData
                Render-Kanban
            }.GetNewClosure())

            $null = $top.Children.Add($delBtn)
            $null = $top.Children.Add($badge)

            $titleTb = New-Object System.Windows.Controls.TextBlock
            $titleTb.Text = $task.Title; $titleTb.Foreground = [System.Windows.Media.Brushes]::White
            $titleTb.FontSize = 11.5; $titleTb.FontWeight = "SemiBold"; $titleTb.TextWrapping = "Wrap"

            $null = $sp.Children.Add($top)
            $null = $sp.Children.Add($titleTb)
            $card.Child = $sp
            $null = $col.List.Children.Add($card)
        }
    }
}

function Add-KanbanTask {
    $txt = $TaskInputBox.Text.Trim()
    if ([string]::IsNullOrEmpty($txt)) { return }
    $prio = if ($TaskPriorityCombo.SelectedItem) { $TaskPriorityCombo.SelectedItem.Tag } else { "medium" }
    $script:AppData.Tasks = @(@{
        Id = [guid]::NewGuid().ToString()
        Title = $txt
        Priority = $prio
        Status = "todo"
    }) + @($script:AppData.Tasks)
    $TaskInputBox.Text = ""
    Save-AppData
    Render-Kanban
}

$NavChatBtn.Add_Click({ Switch-Tab "Chat" })
$NavTasksBtn.Add_Click({ Switch-Tab "Tasks"; Render-Kanban })
$BtnAddTask.Add_Click({ Add-KanbanTask })
$TaskInputBox.Add_KeyDown({ if ($_.Key -eq "Enter") { $_.Handled = $true; Add-KanbanTask } })
$TaskInputBox.Add_TextChanged({ $TaskInputPh.Visibility = if ([string]::IsNullOrEmpty($TaskInputBox.Text)) { "Visible" } else { "Collapsed" } })

foreach ($pair in @(
    @{ Col = $ColTodo;  Status = "todo" },
    @{ Col = $ColDoing; Status = "doing" },
    @{ Col = $ColDone;  Status = "done" }
)) {
    $st = $pair.Status
    $pair.Col.Add_DragOver({
        param($s, $e)
        if ($e.Data.GetDataPresent([System.Windows.DataFormats]::UnicodeText)) { $e.Effects = [System.Windows.DragDropEffects]::Move }
        $e.Handled = $true
    })
    $pair.Col.Add_Drop({
        param($s, $e)
        if ($e.Data.GetDataPresent([System.Windows.DataFormats]::UnicodeText)) {
            $raw = $e.Data.GetData([System.Windows.DataFormats]::UnicodeText)
            if ($raw -match '^KANBAN_TASK:(.+)$') {
                $id = $Matches[1]
                foreach ($t in $script:AppData.Tasks) {
                    if ($t.Id -eq $id) { $t.Status = $st; break }
                }
                Save-AppData
                Render-Kanban
            }
        }
        $e.Handled = $true
    }.GetNewClosure())
}
$NavSettingsBtn.Add_Click({ Switch-Tab "Settings" })
$AiStatusPill.Add_MouseLeftButtonUp({ Switch-Tab "Settings" })
$DashAiCard.Add_MouseLeftButtonUp({
    if ($script:AppData.Config.Provider -eq "local" -or [string]::IsNullOrWhiteSpace($script:AppData.Config.ApiKey)) {
        Switch-Tab "Settings"
    } else {
        Switch-Tab "Chat"
    }
})
$BtnOpenAiStudio.Add_Click({ try { Start-Process "https://aistudio.google.com/apikey" } catch {} })
$BtnTestApi.Add_Click({
    $prov = if ($CfgProvider.SelectedItem) { $CfgProvider.SelectedItem.Tag } else { "local" }
    $key = $CfgApiKey.Password.Trim()
    if ($prov -eq "local") {
        $ApiTestResult.Text = "Modo Local ativo (sem API externa)."
        $ApiTestResult.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#A1A1AA"))
        return
    }
    if ([string]::IsNullOrWhiteSpace($key)) {
        $ApiTestResult.Text = "❌ Cole sua API Key primeiro."
        $ApiTestResult.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#FCA5A5"))
        return
    }
    $ApiTestResult.Text = "Testando conexão..."
    $ApiTestResult.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#93C5FD"))
    [System.Windows.Forms.Application]::DoEvents()
    try {
        if ($prov -eq "gemini") {
            $m = if ([string]::IsNullOrWhiteSpace($CfgModel.Text)) { "gemini-3.8-flash" } else { $CfgModel.Text.Trim() }
            $u = "https://generativelanguage.googleapis.com/v1beta/models/${m}:generateContent?key=$key"
            $b = @{ contents = @(@{ role = "user"; parts = @(@{ text = "OK" }) }) } | ConvertTo-Json -Depth 5
            $r = Invoke-RestMethod -Uri $u -Method Post -ContentType "application/json" -Body $b -TimeoutSec 15
            $null = $r.candidates[0].content.parts[0].text
            $ApiTestResult.Text = "✅ Gemini conectada ($m)!"
            $ApiTestResult.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#34D399"))
        } elseif ($prov -eq "claude") {
            $m = if ([string]::IsNullOrWhiteSpace($CfgModel.Text)) { "claude-sonnet-4-20250514" } else { $CfgModel.Text.Trim() }
            $b = @{ model = $m; max_tokens = 16; messages = @(@{ role = "user"; content = "OK" }) } | ConvertTo-Json -Depth 5
            $r = Invoke-RestMethod -Uri "https://api.anthropic.com/v1/messages" -Method Post -Headers @{ "x-api-key" = $key; "anthropic-version" = "2023-06-01" } -ContentType "application/json" -Body $b -TimeoutSec 15
            $null = $r.content[0].text
            $ApiTestResult.Text = "✅ Claude conectada ($m)!"
            $ApiTestResult.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#34D399"))
        } else {
            $m = if ([string]::IsNullOrWhiteSpace($CfgModel.Text)) { "gpt-4o-mini" } else { $CfgModel.Text.Trim() }
            $base = if ([string]::IsNullOrWhiteSpace($CfgBaseUrl.Text)) { "https://api.openai.com/v1" } else { $CfgBaseUrl.Text.TrimEnd('/') }
            $b = @{ model = $m; messages = @(@{ role = "user"; content = "OK" }) } | ConvertTo-Json -Depth 5
            $r = Invoke-RestMethod -Uri "$base/chat/completions" -Method Post -Headers @{ Authorization = "Bearer $key" } -ContentType "application/json" -Body $b -TimeoutSec 15
            $null = $r.choices[0].message.content
            $ApiTestResult.Text = "✅ OpenAI conectada ($m)!"
            $ApiTestResult.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#34D399"))
        }
    } catch {
        $ApiTestResult.Text = "❌ Falhou: $($_.Exception.Message)"
        $ApiTestResult.Foreground = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#FCA5A5"))
    }
})
$DashGitCard.Add_MouseLeftButtonUp({
    try { Start-Process $script:GitUrl } catch {}
})

$BtnMediaPrev.Add_Click({ Invoke-MediaAction "prev" })
$BtnMediaPlayPause.Add_Click({ Invoke-MediaAction "toggle" })
$BtnMediaNext.Add_Click({ Invoke-MediaAction "next" })

$NavCleanBtn.Add_Click({ Switch-Tab "Chat"; Send-UserMessage "limpar pc" })
$TileCleanBtn.Add_Click({ Switch-Tab "Chat"; Send-UserMessage "limpar pc" })
$TilePomoBtn.Add_Click({ Switch-Tab "Chat"; Send-UserMessage "pomodoro" })
$TileCalcBtn.Add_Click({ try { Start-Process "calc.exe" } catch {} })
$TileFilesBtn.Add_Click({ try { Start-Process "explorer.exe" } catch {} })
$TileChatBtn.Add_Click({ Switch-Tab "Chat" })

$BtnSend.Add_Click({ Send-UserMessage $ChatInput.Text })
$BtnMic.Add_Click({ Start-VoiceListen })
$BtnHeaderMic.Add_Click({ Switch-Tab "Chat"; Start-VoiceListen })
$BtnTtsToggle.Add_Click({
    $script:AppData.Config.VoiceEnabled = -not $script:AppData.Config.VoiceEnabled
    $TxtTtsIcon.Text = if ($script:AppData.Config.VoiceEnabled) { "🔊" } else { "🔇" }
    if (-not $script:AppData.Config.VoiceEnabled -and $script:SoundPlayer) { $script:SoundPlayer.Stop() }
    Save-AppData
    if ($script:AppData.Config.VoiceEnabled) { Speak-Text "Leitura em voz alta ativada." }
})
$ChatInput.Add_KeyDown({ if ($_.Key -eq "Enter") { $_.Handled = $true; Send-UserMessage $ChatInput.Text } })
$ChatInput.Add_TextChanged({ $InputPlaceholder.Visibility = if ([string]::IsNullOrEmpty($ChatInput.Text)) { "Visible" } else { "Collapsed" } })

foreach ($chip in @($ChipClean, $ChipPomo, $ChipStatus, $ChipNotes, $ChipHelp)) {
    $chip.Add_Click({ param($s, $e) Send-UserMessage $s.Tag })
}

$CfgTheme.Add_SelectionChanged({
    if ($CfgTheme.SelectedItem -and $CfgTheme.SelectedItem.Tag) { Apply-Theme $CfgTheme.SelectedItem.Tag }
})
$CfgProvider.Add_SelectionChanged({
    $prov = if ($CfgProvider.SelectedItem) { $CfgProvider.SelectedItem.Tag } else { "local" }
    $ApiKeyGroup.Visibility = if ($prov -eq "local") { "Collapsed" } else { "Visible" }
    $BaseUrlGroup.Visibility = if ($prov -eq "openai") { "Visible" } else { "Collapsed" }
    if ($prov -eq "gemini" -and ([string]::IsNullOrWhiteSpace($CfgModel.Text) -or $CfgModel.Text -like "claude*" -or $CfgModel.Text -like "gpt*")) {
        $CfgModel.Text = "gemini-3.8-flash"
    } elseif ($prov -eq "claude" -and ([string]::IsNullOrWhiteSpace($CfgModel.Text) -or $CfgModel.Text -like "gemini*" -or $CfgModel.Text -like "gpt*")) {
        $CfgModel.Text = "claude-sonnet-4-20250514"
    } elseif ($prov -eq "openai" -and ([string]::IsNullOrWhiteSpace($CfgModel.Text) -or $CfgModel.Text -like "gemini*" -or $CfgModel.Text -like "claude*")) {
        $CfgModel.Text = "gpt-4o-mini"
    }
})
function Open-ControlPanel {
    $cpPath = Join-Path $AppDir "ControlPanel.xaml"
    if (-not (Test-Path $cpPath)) { return }
    [xml]$cpx = Get-Content -Path $cpPath -Raw -Encoding UTF8
    $cpReader = New-Object System.Xml.XmlNodeReader $cpx
    $cpWin = [System.Windows.Markup.XamlReader]::Load($cpReader)
    $cpWin.Owner = $Window

    $el = { param($n) $cpWin.FindName($n) }
    $navs = @{
        General    = (& $el "CpNavGeneral")
        Appearance = (& $el "CpNavAppearance")
        Wellness   = (& $el "CpNavWellness")
        Widgets    = (& $el "CpNavWidgets")
        Accounts   = (& $el "CpNavAccounts")
        System     = (& $el "CpNavSystem")
    }
    $pages = @{
        General    = (& $el "CpPageGeneral")
        Appearance = (& $el "CpPageAppearance")
        Wellness   = (& $el "CpPageWellness")
        Widgets    = (& $el "CpPageWidgets")
        Accounts   = (& $el "CpPageAccounts")
        System     = (& $el "CpPageSystem")
    }

    $switchPage = {
        param($key)
        $blue = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#007AFF"))
        foreach ($k in $pages.Keys) {
            $pages[$k].Visibility = if ($k -eq $key) { "Visible" } else { "Collapsed" }
            $navs[$k].Background  = if ($k -eq $key) { $blue } else { [System.Windows.Media.Brushes]::Transparent }
        }
    }
    foreach ($k in @($navs.Keys)) {
        $kCopy = $k
        $navs[$k].Add_Click({ & $switchPage $kCopy }.GetNewClosure())
    }

    $cardClassic  = & $el "CardStyleClassic"
    $cardFloating = & $el "CardStyleFloating"
    $wSlider      = & $el "CpWidthSlider"
    $hSlider      = & $el "CpHeightSlider"
    $wVal         = & $el "CpWidthVal"
    $hVal         = & $el "CpHeightVal"
    $themeCombo   = & $el "CpThemeCombo"
    $nameBox      = & $el "CpNameBox"
    $voiceCombo   = & $el "CpVoiceCombo"
    $voiceChk     = & $el "CpVoiceEnabled"
    $fullChk      = & $el "CpHideFullscreen"
    $hkCombo      = & $el "CpHotkeyCombo"
    $langCombo    = & $el "CpLanguageCombo"
    $wellChk      = & $el "CpWellnessEnabled"
    $wellStats    = & $el "CpWellnessStats"
    $btnTestWell  = & $el "CpBtnTestWellness"
    $wdgScreen    = & $el "WdgScreenTime"
    $wdgSys       = & $el "WdgSystem"
    $wdgAi        = & $el "WdgAiTokens"
    $wdgGit       = & $el "WdgGitHub"
    $wdgClock     = & $el "WdgClock"
    $wdgLaunch    = & $el "WdgLaunch"
    foreach ($pair in @(
        @{ El = (& $el "DragWdgScreenTime"); Key = "ScreenTime"; Chk = $wdgScreen },
        @{ El = (& $el "DragWdgSystem");     Key = "System";     Chk = $wdgSys },
        @{ El = (& $el "DragWdgAiTokens");   Key = "AiTokens";   Chk = $wdgAi },
        @{ El = (& $el "DragWdgGitHub");     Key = "GitHub";     Chk = $wdgGit },
        @{ El = (& $el "DragWdgClock");      Key = "Clock";      Chk = $wdgClock },
        @{ El = (& $el "DragWdgLaunch");     Key = "Launch";     Chk = $wdgLaunch }
    )) {
        $pCopy = $pair
        $pCopy.El.Add_MouseMove({
            param($s, $ev)
            if ($ev.LeftButton -eq [System.Windows.Input.MouseButtonState]::Pressed) {
                $pCopy.Chk.IsChecked = $true
                $data = New-Object System.Windows.DataObject([System.Windows.DataFormats]::UnicodeText, "WIDGET:$($pCopy.Key)")
                $null = [System.Windows.DragDrop]::DoDragDrop($pCopy.El, $data, [System.Windows.DragDropEffects]::Copy)
            }
        }.GetNewClosure())
    }
    $provCombo    = & $el "CpProviderCombo"
    $apiKeyBox    = & $el "CpApiKeyBox"
    $modelBox     = & $el "CpModelBox"
    $baseUrlBox   = & $el "CpBaseUrlBox"
    $repoBox      = & $el "CpRepoPathBox"
    $gitBox       = & $el "CpGitUrlBox"
    $btnSave      = & $el "CpBtnSaveAll"

    $cfg = $script:AppData.Config
    $wSlider.Value = [double]$cfg.NotchWidth
    $hSlider.Value = [double]$cfg.NotchHeight
    $wVal.Text = "$([int]$wSlider.Value) px"
    $hVal.Text = "$([int]$hSlider.Value) px"
    $nameBox.Text = $cfg.AssistantName
    $voiceChk.IsChecked = [bool]$cfg.VoiceEnabled
    $fullChk.IsChecked  = [bool]$cfg.HideInFullscreen
    $wellChk.IsChecked  = [bool]$cfg.WellnessEnabled
    $wdgScreen.IsChecked = [bool]$script:AppData.Widgets.ScreenTime
    $wdgSys.IsChecked    = [bool]$script:AppData.Widgets.System
    $wdgAi.IsChecked     = [bool]$script:AppData.Widgets.AiTokens
    $wdgGit.IsChecked    = [bool]$script:AppData.Widgets.GitHub
    $wdgClock.IsChecked  = [bool]$script:AppData.Widgets.Clock
    $wdgLaunch.IsChecked = [bool]$script:AppData.Widgets.Launch
    $wellStats.Text = "Água: $($script:AppData.WaterToday) copos · Pausas: $($script:AppData.BreaksToday) hoje"
    $apiKeyBox.Password = $cfg.ApiKey
    $modelBox.Text = $cfg.Model
    $baseUrlBox.Text = $cfg.OpenAiBaseUrl
    $repoBox.Text = $cfg.RepoPath
    $gitBox.Text  = $cfg.GitHubUrl

    foreach ($it in $themeCombo.Items) { if ($it.Tag -eq $cfg.Theme) { $themeCombo.SelectedItem = $it; break } }
    foreach ($it in $voiceCombo.Items) { if ($it.Tag -eq $cfg.VoiceProfile) { $voiceCombo.SelectedItem = $it; break } }
    foreach ($it in $hkCombo.Items)    { if ($it.Tag -eq $cfg.GlobalHotkey) { $hkCombo.SelectedItem = $it; break } }
    foreach ($it in $langCombo.Items)  { if ($it.Tag -eq $cfg.Language) { $langCombo.SelectedItem = $it; break } }
    foreach ($it in $provCombo.Items)  { if ($it.Tag -eq $cfg.Provider) { $provCombo.SelectedItem = $it; break } }

    $highlightStyle = {
        $isF = ($script:AppData.Config.NotchStyle -eq "floating")
        $act = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#38BDF8"))
        $inact = New-Object System.Windows.Media.SolidColorBrush((ConvertFrom-HexColor "#22FFFFFF"))
        $cardClassic.BorderBrush  = if ($isF) { $inact } else { $act }
        $cardFloating.BorderBrush = if ($isF) { $act } else { $inact }
    }
    & $highlightStyle

    $cardClassic.Add_MouseLeftButtonUp({
        $script:AppData.Config.NotchStyle = "classic"
        & $highlightStyle
        Apply-NotchStyle
    })
    $cardFloating.Add_MouseLeftButtonUp({
        $script:AppData.Config.NotchStyle = "floating"
        & $highlightStyle
        Apply-NotchStyle
    })
    $wSlider.Add_ValueChanged({
        $v = [int]$wSlider.Value
        $wVal.Text = "$v px"
        $script:AppData.Config.NotchWidth = $v
        if ($script:Mode -eq "Compact") { Switch-Mode "Compact" }
    })
    $hSlider.Add_ValueChanged({
        $v = [int]$hSlider.Value
        $hVal.Text = "$v px"
        $script:AppData.Config.NotchHeight = $v
        if ($script:Mode -eq "Compact") { Switch-Mode "Compact" }
    })
    $themeCombo.Add_SelectionChanged({
        if ($themeCombo.SelectedItem -and $themeCombo.SelectedItem.Tag) {
            $script:AppData.Config.Theme = $themeCombo.SelectedItem.Tag
            Apply-Theme $script:AppData.Config.Theme
        }
    })
    $btnTestWell.Add_Click({ Trigger-WellnessNotification })

    $btnSave.Add_Click({
        $script:AppData.Config.AssistantName = if ([string]::IsNullOrWhiteSpace($nameBox.Text)) { "Sauron" } else { $nameBox.Text.Trim() }
        if ($voiceCombo.SelectedItem) { $script:AppData.Config.VoiceProfile = $voiceCombo.SelectedItem.Tag }
        $script:AppData.Config.VoiceEnabled = [bool]$voiceChk.IsChecked
        $script:AppData.Config.HideInFullscreen = [bool]$fullChk.IsChecked
        if ($hkCombo.SelectedItem) { $script:AppData.Config.GlobalHotkey = $hkCombo.SelectedItem.Tag }
        if ($langCombo.SelectedItem) { $script:AppData.Config.Language = $langCombo.SelectedItem.Tag }
        $script:AppData.Config.WellnessEnabled = [bool]$wellChk.IsChecked
        if ($provCombo.SelectedItem) { $script:AppData.Config.Provider = $provCombo.SelectedItem.Tag }
        $script:AppData.Config.ApiKey = $apiKeyBox.Password.Trim()
        $script:AppData.Config.Model = $modelBox.Text.Trim()
        $script:AppData.Config.OpenAiBaseUrl = $baseUrlBox.Text.Trim()
        $script:AppData.Config.RepoPath = $repoBox.Text.Trim()
        $script:AppData.Config.GitHubUrl = $gitBox.Text.Trim()
        $script:AppData.Widgets.ScreenTime = [bool]$wdgScreen.IsChecked
        $script:AppData.Widgets.System     = [bool]$wdgSys.IsChecked
        $script:AppData.Widgets.AiTokens   = [bool]$wdgAi.IsChecked
        $script:AppData.Widgets.GitHub     = [bool]$wdgGit.IsChecked
        $script:AppData.Widgets.Clock      = [bool]$wdgClock.IsChecked
        $script:AppData.Widgets.Launch     = [bool]$wdgLaunch.IsChecked
        Save-AppData
        Apply-Theme $script:AppData.Config.Theme
        Apply-NotchStyle
        Apply-WidgetsVisibility
        Apply-CardLanguage
        Apply-GlobalHotkey
        $TxtTtsIcon.Text = if ($script:AppData.Config.VoiceEnabled) { "🔊" } else { "🔇" }
        Update-LiveStatus
        $cpWin.Close()
    })

    $null = $cpWin.ShowDialog()
}

$BtnOpenControlPanel.Add_Click({ Open-ControlPanel })
$BtnCancelSettings.Add_Click({ Switch-Tab "Dashboard" })
$BtnClearChat.Add_Click({
    $script:History.Clear()
    $ChatMessages.Children.Clear()
    $null = Add-ChatMessage "assistant" "Histórico limpo. Como posso ajudar?"
    Switch-Tab "Chat"
})
$BtnSaveSettings.Add_Click({
    $prov = if ($CfgProvider.SelectedItem) { $CfgProvider.SelectedItem.Tag } else { "local" }
    $theme = if ($CfgTheme.SelectedItem) { $CfgTheme.SelectedItem.Tag } else { "default" }
    $vprof = if ($CfgVoiceProfile.SelectedItem) { $CfgVoiceProfile.SelectedItem.Tag } else { "vision" }
    $script:AppData.Config.AssistantName = if ([string]::IsNullOrWhiteSpace($CfgName.Text)) { "Sauron" } else { $CfgName.Text.Trim() }
    $script:AppData.Config.WellnessEnabled = [bool]$CfgWellness.IsChecked
    $script:AppData.Config.Theme = $theme
    $script:AppData.Config.VoiceProfile = $vprof
    $script:AppData.Config.Provider = $prov
    $script:AppData.Config.ApiKey = $CfgApiKey.Password.Trim()
    $script:AppData.Config.Model = $CfgModel.Text.Trim()
    $script:AppData.Config.OpenAiBaseUrl = if ([string]::IsNullOrWhiteSpace($CfgBaseUrl.Text)) { "https://api.openai.com/v1" } else { $CfgBaseUrl.Text.Trim() }
    Save-AppData
    Apply-Theme $theme
    Switch-Tab "Chat"
    $null = Add-ChatMessage "assistant" "Configurações salvas! Motor: $($prov.ToUpperInvariant()) · Tema: $theme."
})

# Drag & Drop Shelf
$IslandBorder.Add_DragEnter({
    param($s, $e)
    if ($e.Data.GetDataPresent([System.Windows.DataFormats]::FileDrop)) {
        $e.Effects = [System.Windows.DragDropEffects]::Copy
        $DropOverlay.Visibility = "Visible"
    } elseif ($e.Data.GetDataPresent([System.Windows.DataFormats]::UnicodeText)) {
        $txt = $e.Data.GetData([System.Windows.DataFormats]::UnicodeText)
        if ($txt -notmatch '^KANBAN_TASK:') {
            $e.Effects = [System.Windows.DragDropEffects]::Copy
            $DropOverlay.Visibility = "Visible"
        }
    } else {
        $e.Effects = [System.Windows.DragDropEffects]::None
    }
    $e.Handled = $true
})
$IslandBorder.Add_DragLeave({ $DropOverlay.Visibility = "Collapsed" })
$IslandBorder.Add_Drop({
    param($s, $e)
    $DropOverlay.Visibility = "Collapsed"
    if ($e.Data.GetDataPresent([System.Windows.DataFormats]::FileDrop)) {
        $files = $e.Data.GetData([System.Windows.DataFormats]::FileDrop)
        $added = 0
        foreach ($f in $files) {
            if (-not $script:ShelfPaths.Contains($f)) { $script:ShelfPaths.Add($f); $added++ }
        }
        Rebuild-Shelf
        Switch-Tab "Chat"
        Switch-Mode "Expanded"
        if ($added -gt 0) { $null = Add-ChatMessage "assistant" "📎 $added item(ns) fixado(s) na bandeja." }
    } elseif ($e.Data.GetDataPresent([System.Windows.DataFormats]::UnicodeText)) {
        $txt = $e.Data.GetData([System.Windows.DataFormats]::UnicodeText)
        if ($txt -match '^WIDGET:(ScreenTime|System|AiTokens|GitHub|Clock|Launch)$') {
            $wKey = $Matches[1]
            $script:AppData.Widgets[$wKey] = $true
            Save-AppData
            Apply-WidgetsVisibility
            Switch-Tab "Dashboard"
            Switch-Mode "Expanded"
        } else {
            Switch-Tab "Chat"
            Switch-Mode "Expanded"
            $ChatInput.Text = $txt.Trim()
        }
    }
    $e.Handled = $true
})
$BtnClearShelf.Add_Click({ $script:ShelfPaths.Clear(); Rebuild-Shelf })

$Window.Add_PreviewKeyDown({
    param($s, $e)
    if ($e.Key -eq "Escape" -and $script:Mode -eq "Expanded") { Switch-Mode "Compact"; $e.Handled = $true }
    if ($e.Key -eq "M" -and ([System.Windows.Input.Keyboard]::Modifiers -band [System.Windows.Input.ModifierKeys]::Control)) {
        Switch-Mode "Expanded"
        Switch-Tab "Chat"
        Start-VoiceListen
        $e.Handled = $true
    }
})

# --- Timer ---
$tick = New-Object System.Windows.Threading.DispatcherTimer
$tick.Interval = [TimeSpan]::FromSeconds(1)
$tick.Add_Tick({
    $today = (Get-Date).ToString("yyyy-MM-dd")
    $cur = if ($script:AppData.DailyScreenSeconds.ContainsKey($today)) { [long]$script:AppData.DailyScreenSeconds[$today] } else { 0 }
    $script:AppData.DailyScreenSeconds[$today] = $cur + 1
    $script:SaveCounter++
    if ($script:SaveCounter -ge 30) { $script:SaveCounter = 0; Save-AppData }
    if (($cur % 2) -eq 0) {
        Poll-NotificationsAndScreenshots
        Update-FullscreenAutoHide
    }

    if ($script:AppData.Config.WellnessEnabled -and ($cur -gt 0) -and (($cur % 2700) -eq 0)) {
        Trigger-WellnessNotification
    }
    if ($script:WellnessActive) {
        $script:WellnessSecondsLeft--
        if ($script:WellnessSecondsLeft -le 0) {
            $script:WellnessActive = $false
            if ($script:Mode -eq "Activity") { Switch-Mode "Compact" }
        }
    }

    if ($script:TimerRemaining -gt 0 -and $script:TimerRunning) {
        $script:TimerRemaining--
        if ($script:TimerRemaining -eq 0) {
            $script:TimerRunning = $false
            $null = Add-ChatMessage "assistant" "⏰ $($script:TimerLabel) finalizado!"
            if ($script:Mode -eq "Activity") { Switch-Mode "Compact" }
        }
    }
    Update-LiveStatus
})
$tick.Start()

$null = $Window.ShowDialog()
if ($script:WindowHwnd -ne [IntPtr]::Zero) {
    try { $null = [Win32.HotkeyApi]::UnregisterHotKey($script:WindowHwnd, $script:HotkeyId) } catch {}
}
Save-AppData
