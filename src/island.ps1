# "Чолка" вгорі екрана: показує, що прийшло з телефона. Працює в окремому потоці, події бере з черги $Link.Queue
param($Link, $Dir)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Drawing, System.Windows.Forms
if (-not ('IslandNative' -as [type])) {
    Add-Type 'using System;using System.Runtime.InteropServices;public class IslandNative{[DllImport("user32.dll")]public static extern int GetWindowLong(IntPtr h,int i);[DllImport("user32.dll")]public static extern int SetWindowLong(IntPtr h,int i,int v);[DllImport("dwmapi.dll")]public static extern int DwmSetWindowAttribute(IntPtr h,int a,ref int v,int s);[DllImport("shell32.dll",CharSet=CharSet.Unicode)]public static extern int SetCurrentProcessExplicitAppUserModelID(string id);[DllImport("kernel32.dll")]public static extern uint SetThreadExecutionState(uint f);}'
}
# Щоб на панелі завдань була власна іконка, а не іконка PowerShell
[void][IslandNative]::SetCurrentProcessExplicitAppUserModelID('PhoneClipboardIsland.App')
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
  Title="Буфер" Width="560" Height="170" WindowStyle="None" AllowsTransparency="True" Background="Transparent"
  Topmost="True" ShowInTaskbar="False" ShowActivated="False" ResizeMode="NoResize" UseLayoutRounding="True">
  <Border x:Name="Pill" Background="#FF000000" BorderBrush="#33FFFFFF" BorderThickness="1" CornerRadius="17" Width="120" Height="34"
          HorizontalAlignment="Center" VerticalAlignment="Top" Margin="0,10,0,0" Opacity="0">
    <Border.Effect><DropShadowEffect BlurRadius="22" ShadowDepth="4" Opacity="0.45"/></Border.Effect>
    <Grid x:Name="Body" Margin="14,0,20,0" Opacity="0" VerticalAlignment="Center">
      <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
      <Border x:Name="Thumb" Width="48" Height="48" CornerRadius="14" Background="#FF1F6FEB">
        <TextBlock x:Name="Icon" FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" FontSize="22" Foreground="White" HorizontalAlignment="Center" VerticalAlignment="Center"/>
      </Border>
      <StackPanel Grid.Column="1" Margin="14,0,0,0" VerticalAlignment="Center">
        <TextBlock x:Name="Head" FontFamily="Segoe UI Variable Text, Segoe UI" FontSize="15" FontWeight="SemiBold" Foreground="White" TextTrimming="CharacterEllipsis"/>
        <TextBlock x:Name="Sub" FontFamily="Segoe UI Variable Text, Segoe UI" FontSize="13" Foreground="#FFB8B8BE" Margin="0,2,0,0" TextWrapping="Wrap" MaxHeight="36" TextTrimming="CharacterEllipsis"/>
      </StackPanel>
      <Border x:Name="FaceBox" Grid.Column="2" VerticalAlignment="Center" Margin="14,0,0,0"/>
    </Grid>
  </Border>
</Window>
"@
$win = [Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xaml))
$pill = $win.FindName('Pill'); $body = $win.FindName('Body'); $thumb = $win.FindName('Thumb')
$icon = $win.FindName('Icon'); $head = $win.FindName('Head'); $sub = $win.FindName('Sub')
$faceBox = $win.FindName('FaceBox')
$ui = @{ File = $null; Hold = 4; Window = $null; V = $null; Page = 'Look'; Tiles = @(); Holds = @{}; Armed = $null; Logo = $null; TrayText = $null; Seen = $null }
$motion = [Windows.SystemParameters]::ClientAreaAnimation   # поважаємо "Ефекти анімації" у Windows

foreach ($part in 'strings.ps1', 'faces.ps1', 'window.ps1') { . ([ScriptBlock]::Create([IO.File]::ReadAllText((Join-Path $Dir $part)))) }

# Вікно не забирає фокус, коли ви друкуєте, і не з'являється в Alt+Tab
$win.Add_SourceInitialized({
    $h = (New-Object Windows.Interop.WindowInteropHelper $win).Handle
    [void][IslandNative]::SetWindowLong($h, -20, ([IslandNative]::GetWindowLong($h, -20) -bor 0x08000080))
})

function Move-Value($el, $prop, $to, $ms, $ease, $delay = 0) {
    $a = New-Object Windows.Media.Animation.DoubleAnimation
    $a.To = $to
    if (-not $motion) { $ms = 1; $delay = 0 }
    $a.Duration = [TimeSpan]::FromMilliseconds($ms)
    $a.BeginTime = [TimeSpan]::FromMilliseconds($delay)
    $a.EasingFunction = $ease
    $el.BeginAnimation($prop, $a)
}
$spring = New-Object Windows.Media.Animation.BackEase -Property @{ Amplitude = 0.45; EasingMode = 'EaseOut' }
$smooth = New-Object Windows.Media.Animation.CubicEase -Property @{ EasingMode = 'EaseInOut' }
$W = [Windows.FrameworkElement]::WidthProperty; $H = [Windows.FrameworkElement]::HeightProperty; $O = [Windows.UIElement]::OpacityProperty

$hide = New-Object Windows.Threading.DispatcherTimer
$gone = New-Object Windows.Threading.DispatcherTimer
$gone.Interval = [TimeSpan]::FromMilliseconds(650)

function Close-Island {
    $hide.Stop()
    Move-Value $body $O 0 120 $smooth
    Move-Value $pill $W 120 320 $smooth 80
    Move-Value $pill $H 34 320 $smooth 80
    Move-Value $pill $O 0 180 $smooth 400
    $gone.Stop(); $gone.Start()
}
function Show-Island($e) {
    $gone.Stop(); $hide.Stop()
    $ui.File = $e.File
    $win.FontFamily = $head.FontFamily = $sub.FontFamily = Get-UiFont
    $head.Text = L $e.Head
    $sub.Text = if ($e.SubKey) { L $e.SubKey } else { $e.Sub }
    $width = 400; $height = 78; $side = 48; $ui.Hold = 4
    $thumb.Background = New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString($e.Color))
    $icon.Text = [string][char]$e.Glyph
    if ($e.Thumb) {
        $bmp = New-Object Windows.Media.Imaging.BitmapImage
        $bmp.BeginInit(); $bmp.CacheOption = 'OnLoad'; $bmp.StreamSource = New-Object IO.MemoryStream(, [byte[]]$e.Thumb); $bmp.EndInit()
        $brush = New-Object Windows.Media.ImageBrush $bmp
        $brush.Stretch = 'UniformToFill'
        $thumb.Background = $brush; $icon.Text = ''
        $width = 440; $height = 112; $side = 84; $ui.Hold = 8
    }
    $thumb.Width = $side; $thumb.Height = $side
    $pill.Cursor = if ($e.File) { [Windows.Input.Cursors]::Hand } else { [Windows.Input.Cursors]::Arrow }
    $faceBox.Child = $null
    $face = try { New-Face (Get-NextFace) $look.Color } catch { $null }
    $faceBox.Width = $faceBox.Height = if ($face) { if ($e.Thumb) { 58 } else { 46 } } else { 0 }
    $body.Width = $width - 36
    $win.Left = ([Windows.SystemParameters]::PrimaryScreenWidth - $win.Width) / 2
    $win.Top = 0
    $win.Show()
    $faceBox.Child = $face
    $win.Topmost = $false; $win.Topmost = $true
    $body.BeginAnimation($O, $null); $body.Opacity = 0
    Move-Value $pill $O 1 120 $smooth
    Move-Value $pill $W $width 520 $spring 90
    Move-Value $pill $H $height 520 $spring 90
    Move-Value $body $O 1 220 $smooth 260
    $hide.Interval = [TimeSpan]::FromSeconds($ui.Hold); $hide.Start()
}
$pill.Add_SizeChanged({ $pill.CornerRadius = New-Object Windows.CornerRadius ([Math]::Min(30, $pill.ActualHeight / 2)) })
$hide.Add_Tick({ Close-Island })
$gone.Add_Tick({ $gone.Stop(); $win.Hide(); $faceBox.Child = $null })
$pill.Add_MouseEnter({ $hide.Stop() })
$pill.Add_MouseRightButtonUp({ Close-Island; Open-Window 'Look' })
$pill.Add_MouseLeave({ if ($win.IsVisible -and -not $gone.IsEnabled) { $hide.Interval = [TimeSpan]::FromSeconds(2); $hide.Start() } })
$pill.Add_MouseLeftButtonUp({
    $f = $ui.File
    Close-Island
    if ($f -and (Test-Path -LiteralPath $f)) { try { Invoke-Item -LiteralPath $f } catch {} }
})
# ---- іконка біля годинника: програма працює, навіть коли вікно закрите
$tray = New-Object Windows.Forms.NotifyIcon
$menu = New-Object Windows.Forms.ContextMenuStrip
$ui.TrayText = {
    $tray.Text = L 'app'
    $menu.Items.Clear()
    [void]$menu.Items.Add((L 'settings'), $null, { Open-Window })
    [void]$menu.Items.Add((L 'nav_guide'), $null, { Open-Window 'Guide' })
    [void]$menu.Items.Add((L 'photos'), $null, { Open-Photos })
    [void]$menu.Items.Add((New-Object Windows.Forms.ToolStripSeparator))
    [void]$menu.Items.Add((L 'quit'), $null, { Stop-App })
}
function Stop-App {
    $poll.Stop(); $tray.Visible = $false; $tray.Dispose()
    if ($ui.Window) { $ui.Window.Close() }
    $win.Hide(); $Link.Exit = $true
}
try { $tray.Icon = New-Object Drawing.Icon (Join-Path $Dir 'icon.ico'), ([Windows.Forms.SystemInformation]::SmallIconSize) } catch { $tray.Icon = [Drawing.SystemIcons]::Application }
& $ui.TrayText
$tray.ContextMenuStrip = $menu
$tray.Add_MouseClick({ if ($_.Button -eq 'Left') { Open-Window } })
$tray.Visible = $true

$poll = New-Object Windows.Threading.DispatcherTimer
$poll.Interval = [TimeSpan]::FromMilliseconds(120)
$poll.Add_Tick({
    if ($ui.V -and $ui.Seen -ne $Link.Allowed) { Update-Access }
    if ($Link.Open) { $Link.Open = $false; try { Open-Window $(if ($Link.First -or -not $Link.Allowed) { 'Guide' }) } catch { $Link.Error = "вікно: $_ $($_.ScriptStackTrace)" } }
    if ($Link.Show.WaitOne(0)) { try { Open-Window } catch { $Link.Error = "вікно: $_ $($_.ScriptStackTrace)" } }
    $e = $null; if ($Link.Queue.TryDequeue([ref]$e)) { if ($look.Island) { try { Show-Island $e } catch { $Link.Error = "чолка: $_" } } }   # вимкнена чолка просто пропускає подію
})
$poll.Start()
# Несподівана помилка в одній кнопці не повинна зупиняти всю програму
[Windows.Threading.Dispatcher]::CurrentDispatcher.Add_UnhandledException({ $_.Handled = $true; $Link.Error = "вікно: $($_.Exception.Message)" })
[Windows.Threading.Dispatcher]::Run()