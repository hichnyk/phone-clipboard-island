# Вікно програми: фігурка, колір, мова, підключення. Підключається з island.ps1
$quickColors = '#FFFFD60A', '#FF30D158', '#FF0A84FF', '#FFFF375F', '#FFBF5AF2', '#FFFF9F0A', '#FFFFFFFF'
$pick = @{ H = 0.0; S = 1.0; V = 1.0; Busy = $false; Old = $look.Color }

$pageXaml = @"
<Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" xmlns:s="clr-namespace:System;assembly=mscorlib"
      Background="#FF1C1C1E" TextElement.Foreground="#FFF2F2F7" TextElement.FontSize="14" AllowDrop="True">
  <Grid.Resources>
    <s:Double x:Key="{x:Static SystemParameters.VerticalScrollBarButtonHeightKey}">72</s:Double>
    <Style TargetType="ScrollBar"><Setter Property="Width" Value="10"/><Setter Property="MinWidth" Value="10"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ScrollBar"><Grid Background="Transparent"><Track x:Name="PART_Track" IsDirectionReversed="True">
      <Track.DecreaseRepeatButton><RepeatButton Command="ScrollBar.PageUpCommand" Opacity="0" Focusable="False"/></Track.DecreaseRepeatButton>
      <Track.IncreaseRepeatButton><RepeatButton Command="ScrollBar.PageDownCommand" Opacity="0" Focusable="False"/></Track.IncreaseRepeatButton>
      <Track.Thumb><Thumb><Thumb.Template><ControlTemplate TargetType="Thumb"><Border CornerRadius="3" Width="6" Background="#FF6E6E73"/></ControlTemplate></Thumb.Template></Thumb></Track.Thumb>
    </Track></Grid></ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Glyph" TargetType="TextBlock"><Setter Property="FontFamily" Value="Segoe Fluent Icons, Segoe MDL2 Assets"/><Setter Property="VerticalAlignment" Value="Center"/><Setter Property="HorizontalAlignment" Value="Center"/></Style>
    <Style x:Key="H" TargetType="TextBlock"><Setter Property="FontSize" Value="15"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="VerticalAlignment" Value="Center"/></Style>
    <Style x:Key="Nav" TargetType="RadioButton"><Setter Property="Foreground" Value="#FFF2F2F7"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Height" Value="42"/><Setter Property="Margin" Value="0,0,0,4"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
      <Border x:Name="B" CornerRadius="10" Background="Transparent" BorderThickness="1.5" BorderBrush="Transparent"><DockPanel Margin="11,0"><TextBlock Text="{TemplateBinding Tag}" Style="{StaticResource Glyph}" FontSize="17" Width="20" Margin="0,0,12,0"/><ContentPresenter VerticalAlignment="Center"/></DockPanel></Border>
      <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="#FF2A2A2C"/></Trigger><Trigger Property="IsChecked" Value="True"><Setter TargetName="B" Property="Background" Value="#FF3A3A3C"/><Setter Property="TextElement.FontWeight" Value="SemiBold"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#FF8E8E93"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Seg" TargetType="RadioButton"><Setter Property="Foreground" Value="#FFF2F2F7"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
      <Border x:Name="B" CornerRadius="8" Background="Transparent" Padding="14,7" BorderThickness="1.5" BorderBrush="Transparent"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
      <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="#FF38383A"/></Trigger><Trigger Property="IsChecked" Value="True"><Setter TargetName="B" Property="Background" Value="#FF636366"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#FFAEAEB2"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Tile" TargetType="RadioButton"><Setter Property="Foreground" Value="#FFF2F2F7"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
      <Border x:Name="B" CornerRadius="16" Background="#FF2C2C2E" BorderThickness="2" BorderBrush="Transparent"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
      <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="#FF38383A"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#FF8E8E93"/></Trigger><Trigger Property="IsChecked" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#FF0A84FF"/><Setter TargetName="B" Property="Background" Value="#FF303D50"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Dot" TargetType="RadioButton"><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="Width" Value="36"/><Setter Property="Height" Value="36"/><Setter Property="Margin" Value="0,0,8,0"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
      <Border x:Name="B" CornerRadius="18" Background="Transparent" BorderThickness="2" BorderBrush="Transparent"><Border Margin="3" CornerRadius="13" Background="{TemplateBinding Background}"/></Border>
      <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#FF636366"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#FF8E8E93"/></Trigger><Trigger Property="IsChecked" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="White"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Row" TargetType="RadioButton"><Setter Property="Foreground" Value="#FFF2F2F7"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="Height" Value="48"/><Setter Property="FontSize" Value="15"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
      <Border x:Name="B" CornerRadius="10" Background="Transparent" BorderThickness="1.5" BorderBrush="Transparent" Margin="4,3"><DockPanel Margin="12,0"><TextBlock x:Name="V" DockPanel.Dock="Right" Text="&#xE73E;" Style="{StaticResource Glyph}" FontSize="17" Foreground="#FF0A84FF" Visibility="Hidden"/><ContentPresenter VerticalAlignment="Center"/></DockPanel></Border>
      <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="#FF3A3A3C"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#FF8E8E93"/></Trigger><Trigger Property="IsChecked" Value="True"><Setter TargetName="V" Property="Visibility" Value="Visible"/><Setter Property="FontWeight" Value="SemiBold"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Soft" TargetType="Button"><Setter Property="Foreground" Value="#FFF2F2F7"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="Background" Value="#FF3A3A3C"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
      <Border x:Name="B" Background="{TemplateBinding Background}" CornerRadius="9" Padding="14,7" BorderThickness="1.5" BorderBrush="Transparent"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
      <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Opacity" Value="0.82"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#FFAEAEB2"/></Trigger><Trigger Property="IsEnabled" Value="False"><Setter TargetName="B" Property="Opacity" Value="0.4"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Mini" TargetType="ButtonBase"><Setter Property="Foreground" Value="#FFF2F2F7"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="MinWidth" Value="32"/><Setter Property="Height" Value="32"/><Setter Property="Background" Value="Transparent"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ButtonBase">
      <Border x:Name="B" Background="{TemplateBinding Background}" CornerRadius="9" BorderThickness="1.5" BorderBrush="Transparent" Padding="5,0"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
      <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="#FF545456"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="#FFAEAEB2"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Switch" TargetType="CheckBox"><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="CheckBox">
      <Border x:Name="F" CornerRadius="17" BorderThickness="1.5" BorderBrush="Transparent" Padding="1.5"><Border x:Name="B" Width="50" Height="30" CornerRadius="15" Background="#FF545458"><Ellipse Width="26" Height="26" Fill="White" HorizontalAlignment="Left" Margin="2,0,0,0"><Ellipse.RenderTransform><TranslateTransform x:Name="K"/></Ellipse.RenderTransform><Ellipse.Effect><DropShadowEffect BlurRadius="4" ShadowDepth="1" Opacity="0.35"/></Ellipse.Effect></Ellipse></Border></Border>
      <ControlTemplate.Triggers><Trigger Property="IsChecked" Value="True"><Setter TargetName="B" Property="Background" Value="#FF30D158"/>
        <Trigger.EnterActions><BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetName="K" Storyboard.TargetProperty="X" To="20" Duration="0:0:0.18"><DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction></DoubleAnimation></Storyboard></BeginStoryboard></Trigger.EnterActions>
        <Trigger.ExitActions><BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetName="K" Storyboard.TargetProperty="X" To="0" Duration="0:0:0.18"><DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction></DoubleAnimation></Storyboard></BeginStoryboard></Trigger.ExitActions></Trigger>
        <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="F" Property="BorderBrush" Value="#FFAEAEB2"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="Cell" TargetType="Button"><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
      <Border x:Name="B" Background="{TemplateBinding Background}" CornerRadius="7" Margin="1.5" BorderThickness="1" BorderBrush="#33FFFFFF"/>
      <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="White"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="White"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate></Setter.Value></Setter></Style>
    <Style TargetType="Slider"><Setter Property="Height" Value="28"/><Setter Property="Margin" Value="0,4,0,0"/><Setter Property="IsMoveToPointEnabled" Value="True"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Slider"><Grid Background="Transparent">
      <Border Height="6" CornerRadius="3" Background="{TemplateBinding Background}"/>
      <Track x:Name="PART_Track"><Track.DecreaseRepeatButton><RepeatButton Command="Slider.DecreaseLarge" Opacity="0" Focusable="False"/></Track.DecreaseRepeatButton><Track.IncreaseRepeatButton><RepeatButton Command="Slider.IncreaseLarge" Opacity="0" Focusable="False"/></Track.IncreaseRepeatButton>
        <Track.Thumb><Thumb><Thumb.Template><ControlTemplate TargetType="Thumb"><Border Width="18" Height="18" CornerRadius="9" BorderThickness="2" BorderBrush="White" Background="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Slider}}"/></ControlTemplate></Thumb.Template></Thumb></Track.Thumb></Track>
    </Grid></ControlTemplate></Setter.Value></Setter></Style>
  </Grid.Resources>
  <Grid.ColumnDefinitions><ColumnDefinition Width="216"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>

  <Border Background="#FF161618"><DockPanel Margin="14,18,14,16">
    <DockPanel DockPanel.Dock="Top" Margin="4,0,0,22"><Image x:Name="Logo" Width="38" Height="38" Margin="0,0,11,0"/><TextBlock Text="{{app}}" FontWeight="SemiBold" FontSize="15" TextWrapping="Wrap" VerticalAlignment="Center"/></DockPanel>
    <StackPanel DockPanel.Dock="Bottom" Orientation="Horizontal" Margin="12,0,0,0"><Ellipse x:Name="Lamp" Width="9" Height="9" Fill="#FF30D158" Margin="0,0,9,0" VerticalAlignment="Center"/><TextBlock x:Name="Status" MaxWidth="160" TextWrapping="Wrap" FontSize="13" Foreground="#FFB8B8BE"/></StackPanel>
    <StackPanel>
      <RadioButton x:Name="NavLook" GroupName="nav" Style="{StaticResource Nav}" Tag="&#xE76E;" Content="{{nav_look}}"/>
      <RadioButton x:Name="NavColor" GroupName="nav" Style="{StaticResource Nav}" Tag="&#xE790;" Content="{{nav_color}}"/>
      <RadioButton x:Name="NavLang" GroupName="nav" Style="{StaticResource Nav}" Tag="&#xE774;" Content="{{nav_lang}}"/>
      <RadioButton x:Name="NavLink" GroupName="nav" Style="{StaticResource Nav}" Tag="&#xE701;" Content="{{nav_link}}"/>
      <RadioButton x:Name="NavGuide" GroupName="nav" Style="{StaticResource Nav}" Tag="&#xE82D;" Content="{{nav_guide}}"/>
    </StackPanel>
  </DockPanel></Border>

  <DockPanel Grid.Column="1" Margin="26,22,18,0">
    <Border x:Name="Stage" DockPanel.Dock="Top" Height="116" CornerRadius="18" Margin="0,0,10,20">
      <Border.Background><LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FF243B60"/><GradientStop Color="#FF39335C" Offset="0.55"/><GradientStop Color="#FF59334F" Offset="1"/></LinearGradientBrush></Border.Background>
      <Border Width="390" Height="76" CornerRadius="30" Background="Black" BorderBrush="#33FFFFFF" BorderThickness="1" VerticalAlignment="Center" HorizontalAlignment="Center">
        <Border.Effect><DropShadowEffect BlurRadius="16" ShadowDepth="4" Direction="270" Opacity="0.3"/></Border.Effect>
        <DockPanel Margin="14,0,20,0"><Border Width="48" Height="48" CornerRadius="14" Background="#FF1F6FEB"><TextBlock Text="&#xE8C8;" Style="{StaticResource Glyph}" FontSize="22" Foreground="White"/></Border>
          <Border x:Name="PreviewFace" DockPanel.Dock="Right" Width="46" Height="46"/>
          <StackPanel VerticalAlignment="Center" Margin="14,0"><TextBlock Text="{{text_in}}" FontSize="15" FontWeight="SemiBold" Foreground="White" TextTrimming="CharacterEllipsis"/><TextBlock Text="{{sample}}" FontSize="13" Foreground="#FFB8B8BE" Margin="0,2,0,0" TextTrimming="CharacterEllipsis"/></StackPanel>
        </DockPanel></Border>
    </Border>
    <Grid>
      <ScrollViewer x:Name="PageLook" VerticalScrollBarVisibility="Visible" Focusable="False" Visibility="Collapsed"><StackPanel Margin="0,0,0,18">
        <Border Background="#FF2C2C2E" CornerRadius="14" Padding="18,13" Margin="0,0,0,18"><DockPanel><CheckBox x:Name="IslandOn" DockPanel.Dock="Right" Style="{StaticResource Switch}" VerticalAlignment="Center" Margin="14,0,0,0" AutomationProperties.Name="{{island}}"/><StackPanel VerticalAlignment="Center"><TextBlock Text="{{island}}"/><TextBlock Text="{{island_sub}}" FontSize="13" Foreground="#FFB8B8BE" Margin="0,2,0,0" TextWrapping="Wrap"/></StackPanel></DockPanel></Border>
        <DockPanel><TextBlock Text="{{show}}" Style="{StaticResource H}" Margin="0,0,16,0"/><Border Background="#FF2C2C2E" CornerRadius="11" Padding="3" HorizontalAlignment="Left"><StackPanel Orientation="Horizontal">
          <RadioButton x:Name="ModeOne" Tag="one" GroupName="mode" Style="{StaticResource Seg}" Content="{{mode_one}}"/><RadioButton x:Name="ModeAll" Tag="all" GroupName="mode" Style="{StaticResource Seg}" Content="{{mode_all}}"/><RadioButton x:Name="ModeFav" Tag="fav" GroupName="mode" Style="{StaticResource Seg}"/>
        </StackPanel></Border></DockPanel>
        <TextBlock x:Name="FavHint" Text="{{fav_hint}}" Foreground="#FFFFB340" FontSize="13" Margin="0,8,0,0" TextWrapping="Wrap" Visibility="Collapsed"/>
        <TextBlock Text="{{figures}}" Style="{StaticResource H}" Margin="0,20,0,10"/>
        <WrapPanel x:Name="Figures" Margin="0,0,-13,0"/>
        <DockPanel Margin="0,10,0,10"><Button x:Name="Add" DockPanel.Dock="Right" Style="{StaticResource Soft}" Background="#FF0A6CDB"><StackPanel Orientation="Horizontal"><TextBlock Text="&#xE710;" Style="{StaticResource Glyph}" FontSize="12" Foreground="White" Margin="0,0,8,0"/><TextBlock Text="{{add}}" Foreground="White"/></StackPanel></Button><TextBlock Text="{{pictures}}" Style="{StaticResource H}"/></DockPanel>
        <WrapPanel x:Name="Pictures" Margin="0,0,-13,0"/>
        <Button x:Name="AddEmpty" Style="{StaticResource Soft}" Background="#FF2C2C2E" Height="96"><StackPanel><TextBlock Text="&#xEB9F;" Style="{StaticResource Glyph}" FontSize="26" Foreground="#FFB8B8BE" Margin="0,0,0,8"/><TextBlock Text="{{add_hint}}" Foreground="#FFB8B8BE"/></StackPanel></Button>
      </StackPanel></ScrollViewer>

      <Grid x:Name="PageColor" Visibility="Collapsed" Margin="-12,-12,10,18"><Grid.ColumnDefinitions><ColumnDefinition Width="312"/><ColumnDefinition Width="26"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
        <StackPanel Margin="12,12,0,0">
          <Grid x:Name="Field" Width="300" Height="240" Cursor="Cross" Background="Transparent">
            <Rectangle x:Name="Base" RadiusX="12" RadiusY="12"/>
            <Rectangle RadiusX="12" RadiusY="12"><Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FFFFFFFF"/><GradientStop Color="#00FFFFFF" Offset="1"/></LinearGradientBrush></Rectangle.Fill></Rectangle>
            <Rectangle RadiusX="12" RadiusY="12"><Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#00000000"/><GradientStop Color="#FF000000" Offset="1"/></LinearGradientBrush></Rectangle.Fill></Rectangle>
            <Canvas><Ellipse x:Name="FieldDot" Width="20" Height="20" Stroke="White" StrokeThickness="2" IsHitTestVisible="False"><Ellipse.Effect><DropShadowEffect BlurRadius="5" ShadowDepth="1" Opacity="0.5"/></Ellipse.Effect></Ellipse></Canvas>
          </Grid>
          <Slider x:Name="Hue" Maximum="359.9" SmallChange="2" LargeChange="15" Margin="0,12,0,0" AutomationProperties.Name="{{hue}}"><Slider.Background><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FFFF0000" Offset="0"/><GradientStop Color="#FFFFFF00" Offset="0.167"/><GradientStop Color="#FF00FF00" Offset="0.333"/><GradientStop Color="#FF00FFFF" Offset="0.5"/><GradientStop Color="#FF0000FF" Offset="0.667"/><GradientStop Color="#FFFF00FF" Offset="0.833"/><GradientStop Color="#FFFF0000" Offset="1"/></LinearGradientBrush></Slider.Background></Slider>
          <Slider x:Name="Sat" Maximum="100" SmallChange="1" LargeChange="10" AutomationProperties.Name="{{sat}}"/>
          <Slider x:Name="Val" Maximum="100" SmallChange="1" LargeChange="10" AutomationProperties.Name="{{val}}"><Slider.Background><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="Black"/><GradientStop Color="White" Offset="1"/></LinearGradientBrush></Slider.Background></Slider>
          <DockPanel Margin="0,10,0,0"><Border x:Name="Now" Width="44" Height="28" CornerRadius="7" BorderThickness="1" BorderBrush="#33FFFFFF"/><Button x:Name="OldColor" Width="47" Height="31" Margin="4,0,12,0" Style="{StaticResource Cell}" ToolTip="{{back_color}}" AutomationProperties.Name="{{back_color}}"/><TextBlock x:Name="Code" VerticalAlignment="Center" Foreground="#FFB8B8BE"/></DockPanel>
          <TextBlock x:Name="DarkHint" Text="{{dark_hint}}" FontSize="12" Foreground="#FFFFB340" TextWrapping="Wrap" Margin="0,6,0,0"/>
        </StackPanel>
        <DockPanel Grid.Column="2" Margin="0,12,0,0">
          <TextBlock DockPanel.Dock="Top" Text="{{quick}}" Style="{StaticResource H}" Margin="0,0,0,8"/>
          <StackPanel DockPanel.Dock="Top" x:Name="Quick" Orientation="Horizontal" Margin="0,0,0,14"/>
          <StackPanel DockPanel.Dock="Bottom" Margin="0,12,0,0"><DockPanel Margin="0,0,0,6"><Button x:Name="ClearHistory" DockPanel.Dock="Right" Style="{StaticResource Soft}" Content="{{clear}}" FontSize="13"/><TextBlock Text="{{history}}" Style="{StaticResource H}"/></DockPanel><UniformGrid x:Name="History" Columns="10" Height="34" Margin="-1.5,0"/></StackPanel>
          <Border x:Name="SearchFrame" DockPanel.Dock="Top" Background="#FF2C2C2E" CornerRadius="10" BorderThickness="1.5" BorderBrush="#FF2C2C2E" Height="38" Margin="0,0,0,8"><DockPanel Margin="12,0"><TextBlock Text="&#xE721;" Style="{StaticResource Glyph}" FontSize="15" Foreground="#FFB8B8BE" Margin="0,0,10,0"/><Grid><TextBlock x:Name="Ghost" Text="{{search}}" Foreground="#FF9A9AA0" VerticalAlignment="Center" Margin="2,0,0,0" IsHitTestVisible="False"/><TextBox x:Name="Search" Background="Transparent" BorderThickness="0" Foreground="White" CaretBrush="White" SelectionBrush="#FF0A84FF" VerticalContentAlignment="Center" AutomationProperties.Name="{{search}}"/></Grid></DockPanel></Border>
          <Grid><TextBlock x:Name="Nothing" Text="{{nothing}}" Foreground="#FFB8B8BE" HorizontalAlignment="Center" VerticalAlignment="Center" Visibility="Collapsed"/>
            <ListBox x:Name="Names" Background="Transparent" BorderThickness="0" Padding="0" Foreground="#FFF2F2F7" ScrollViewer.HorizontalScrollBarVisibility="Disabled" ScrollViewer.CanContentScroll="False">
              <ListBox.ItemsPanel><ItemsPanelTemplate><UniformGrid Columns="2" VerticalAlignment="Top"/></ItemsPanelTemplate></ListBox.ItemsPanel>
              <ListBox.ItemContainerStyle><Style TargetType="ListBoxItem"><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="AutomationProperties.Name" Value="{Binding Name}"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ListBoxItem">
                <Border x:Name="B" Background="#FF2C2C2E" CornerRadius="10" BorderThickness="1.5" BorderBrush="Transparent" Margin="0,0,6,6" Padding="8,0" Height="50"><DockPanel><Border Width="26" Height="26" CornerRadius="7" Background="{Binding Code}" BorderBrush="#33FFFFFF" BorderThickness="1" Margin="0,0,9,0"/><StackPanel VerticalAlignment="Center"><TextBlock Text="{Binding Name}" FontSize="13" TextTrimming="CharacterEllipsis" ToolTip="{Binding Name}"/><TextBlock Text="{Binding Code}" FontSize="11" Foreground="#FFAEAEB2"/></StackPanel></DockPanel></Border>
                <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="#FF38383A"/></Trigger><Trigger Property="IsSelected" Value="True"><Setter TargetName="B" Property="BorderBrush" Value="White"/></Trigger></ControlTemplate.Triggers>
              </ControlTemplate></Setter.Value></Setter></Style></ListBox.ItemContainerStyle>
            </ListBox></Grid>
        </DockPanel>
      </Grid>

      <ScrollViewer x:Name="PageLang" VerticalScrollBarVisibility="Visible" Focusable="False" Visibility="Collapsed"><Border Background="#FF2C2C2E" CornerRadius="14" Margin="0,0,0,18"><StackPanel x:Name="Langs"/></Border></ScrollViewer>

      <ScrollViewer x:Name="PageLink" VerticalScrollBarVisibility="Auto" Focusable="False" Visibility="Collapsed"><StackPanel Margin="0,0,10,18">
        <Border Background="#FF2C2C2E" CornerRadius="14" Padding="18,14"><DockPanel><Border Width="42" Height="42" CornerRadius="21" Background="#3330D158" Margin="0,0,14,0"><TextBlock Text="&#xE73E;" Style="{StaticResource Glyph}" FontSize="18" Foreground="#FF30D158"/></Border><StackPanel VerticalAlignment="Center"><TextBlock Text="{{ready}}" Style="{StaticResource H}"/><TextBlock Text="{{ready_sub}}" FontSize="13" Foreground="#FFB8B8BE" Margin="0,2,0,0" TextWrapping="Wrap"/><TextBlock x:Name="LastSeen" FontSize="13" Foreground="#FFB8B8BE" Margin="0,2,0,0"/></StackPanel></DockPanel></Border>
        <Border Background="#FF2C2C2E" CornerRadius="14" Padding="18,6" Margin="0,12,0,0"><StackPanel x:Name="Links"/></Border>
        <Border Background="#FF2C2C2E" CornerRadius="14" Padding="18,13" Margin="0,12,0,0"><DockPanel><CheckBox x:Name="Auto" DockPanel.Dock="Right" Style="{StaticResource Switch}" VerticalAlignment="Center" AutomationProperties.Name="{{auto}}"/><StackPanel VerticalAlignment="Center"><TextBlock Text="{{auto}}"/><TextBlock Text="{{auto_sub}}" FontSize="13" Foreground="#FFB8B8BE" Margin="0,2,0,0"/></StackPanel></DockPanel></Border>
        <DockPanel Margin="0,14,0,0" LastChildFill="False"><Button x:Name="Photos" Style="{StaticResource Soft}"><StackPanel Orientation="Horizontal"><TextBlock Text="&#xE8B7;" Style="{StaticResource Glyph}" Margin="0,0,9,0"/><TextBlock Text="{{photos}}"/></StackPanel></Button><Button x:Name="Desk" Style="{StaticResource Soft}" Margin="8,0,0,0" Content="{{desk}}"/><Button x:Name="Quit" DockPanel.Dock="Right" Style="{StaticResource Soft}" Content="{{quit}}" Background="#FF2C2C2E"/></DockPanel>
      </StackPanel></ScrollViewer>

      <ScrollViewer x:Name="PageGuide" VerticalScrollBarVisibility="Visible" Focusable="False" Visibility="Collapsed"><StackPanel x:Name="Guide" Margin="0,0,0,18"/></ScrollViewer>
    </Grid>
  </DockPanel>
</Grid>
"@

function Brush($hex) { New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString($hex)) }
function Glyph($code, $size, $color) {
    $t = New-Object Windows.Controls.TextBlock
    $t.FontFamily = 'Segoe Fluent Icons, Segoe MDL2 Assets'; $t.Text = [string][char]$code; $t.FontSize = $size; $t.Foreground = Brush $color
    $t.HorizontalAlignment = 'Center'; $t.VerticalAlignment = 'Center'
    return $t
}
function Name-For($el, $text) { $el.ToolTip = $text; [Windows.Automation.AutomationProperties]::SetName($el, $text) }

# ---- сторінка "Фігурка"
function Update-IslandSwitch { $v = $ui.V; $v.IslandOn.IsChecked = $look.Island; $v.Stage.Opacity = if ($look.Island) { 1 } else { 0.35 } }
function Update-Preview {
    $v = $ui.V; if (-not $v) { return }
    $v.PreviewFace.Child = try { New-Face (Get-NextFace) $look.Color } catch { $null }
}
function Update-Marks {
    $v = $ui.V
    foreach ($t in $ui.Tiles) { $t.IsChecked = ($look.Mode -eq 'one' -and $t.Tag -eq $look.Face) }
    foreach ($m in 'ModeOne', 'ModeAll', 'ModeFav') { $v[$m].IsChecked = ($v[$m].Tag -eq $look.Mode) }
    $count = @(Get-Favorites).Count
    $v.ModeFav.Content = (L 'mode_fav') + $(if ($count) { "  $count" })
    $v.FavHint.Visibility = if ($look.Mode -eq 'fav' -and $count -lt 2) { 'Visible' } else { 'Collapsed' }
}
function Set-Star($b) {
    $on = $look.Fav -contains $b.Tag
    $b.Content = if ($on) { Glyph 0xE735 16 '#FFFFD60A' } else { Glyph 0xE734 16 '#FFAEAEB2' }
    Name-For $b (L $(if ($on) { 'unstar' } else { 'star' }))
}
function New-Tile($id) {
    $res = $ui.V.Root.Resources
    $isPic = $id -like 'pic:*'
    $cell = New-Object Windows.Controls.Grid
    $cell.Width = 128.6; $cell.Height = 114; $cell.Margin = '0,0,12,12'
    $b = New-Object Windows.Controls.RadioButton
    $b.Style = $res['Tile']; $b.GroupName = 'tile'; $b.Tag = $id
    $box = New-Object Windows.Controls.StackPanel
    $hold = New-Object Windows.Controls.Border
    $hold.Width = $hold.Height = $(if ($isPic) { 62 } else { 50 })
    $hold.Margin = $(if ($isPic) { '0,18,0,0' } else { '0,12,0,0' })
    $hold.Child = if ($id -eq 'none') { Glyph 0xE711 26 '#FFB8B8BE' } else { try { New-Face $id $look.Color } catch { Glyph 0xEB90 26 '#FFFF453A' } }
    [void]$box.Children.Add($hold)
    if ($isPic) { [Windows.Automation.AutomationProperties]::SetName($b, $id.Substring(4)) }
    else {
        $name = New-Object Windows.Controls.TextBlock
        $name.Text = L $id; $name.FontSize = 13; $name.Margin = '4,7,4,0'; $name.HorizontalAlignment = 'Center'; $name.TextTrimming = 'CharacterEllipsis'
        [void]$box.Children.Add($name)
        [Windows.Automation.AutomationProperties]::SetName($b, (L $id))
    }
    $b.Content = $box
    $b.Add_Click({ $look.Face = $this.Tag; $look.Mode = 'one'; Save-Look; Update-Marks; Update-Preview })
    $ui.Tiles += $b; $ui.Holds[$id] = $hold
    [void]$cell.Children.Add($b)
    if ($id -ne 'none') {
        $star = New-Object Windows.Controls.Button
        $star.Style = $res['Mini']; $star.Tag = $id; $star.HorizontalAlignment = 'Right'; $star.VerticalAlignment = 'Top'; $star.Margin = '3'
        Set-Star $star
        $star.Add_Click({
            $id = $this.Tag
            $look.Fav = if ($look.Fav -contains $id) { @($look.Fav | Where-Object { $_ -ne $id }) } else { @($look.Fav) + $id }
            Save-Look; Set-Star $this; Update-Marks
            if ($look.Mode -eq 'fav') { Update-Preview }
        })
        [void]$cell.Children.Add($star)
    }
    if ($isPic) {
        $del = New-Object Windows.Controls.Button
        $del.Style = $res['Mini']; $del.Tag = $id; $del.HorizontalAlignment = 'Left'; $del.VerticalAlignment = 'Top'; $del.Margin = '3'
        $del.Content = Glyph 0xE74D 16 '#FFAEAEB2'; Name-For $del (L 'delete')
        # Перше натискання питає, друге видаляє
        $del.Add_Click({
            if ($ui.Armed -eq $this.Tag) { $ui.Armed = $null; Remove-Picture $this.Tag; return }
            $ui.Armed = $this.Tag
            $t = New-Object Windows.Controls.TextBlock; $t.Text = L 'delete_sure'; $t.FontSize = 12; $t.Foreground = Brush '#FFFFFFFF'
            $this.Content = $t; $this.Background = Brush '#FFD70015'
        })
        $del.Add_MouseEnter({ if ($ui.Armed -ne $this.Tag) { $this.Content = Glyph 0xE74D 16 '#FFFF453A' } })
        $del.Add_MouseLeave({ if ($ui.Armed -eq $this.Tag) { $ui.Armed = $null }; & { $this.Content = Glyph 0xE74D 16 '#FFAEAEB2'; $this.Background = Brush '#00000000' } })
        [void]$cell.Children.Add($del)
    }
    return $cell
}
function Update-Pictures {
    $v = $ui.V
    $ui.Tiles = @($ui.Tiles | Where-Object { $_.Tag -notlike 'pic:*' })
    $v.Pictures.Children.Clear()
    $ids = @(Get-Pictures)
    foreach ($id in $ids) { [void]$v.Pictures.Children.Add((New-Tile $id)) }
    $v.AddEmpty.Visibility = if ($ids.Count) { 'Collapsed' } else { 'Visible' }
    Update-Marks
}
function Add-Pictures($files) {
    $bad = @(); $last = $null
    foreach ($f in $files) { try { $last = Import-Picture $f } catch { $bad += [IO.Path]::GetFileName($f) } }
    if ($last) { $look.Face = $last; if (@($files).Count -eq 1) { $look.Mode = 'one' }; Save-Look; Update-Pictures; Update-Preview }
    if ($bad) { [void][Windows.MessageBox]::Show($ui.Window, (L 'pick_bad') + "`n" + ($bad -join "`n"), (L 'app')) }
}
function Remove-Picture($id) {
    try { [IO.File]::Delete((Join-Path $picDir $id.Substring(4))) } catch { return }
    $picCache.Remove($id); $ui.Holds.Remove($id)
    $look.Fav = @($look.Fav | Where-Object { $_ -ne $id })
    if ($look.Face -eq $id) { $look.Face = 'smile' }
    Save-Look; Update-Pictures; Update-Preview
}
function Ask-Pictures {
    $dlg = New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Title = L 'pick_title'; $dlg.Filter = (L 'pick_filter') + '|*.png;*.jpg;*.jpeg;*.gif;*.bmp'; $dlg.Multiselect = $true
    if ($dlg.ShowDialog($ui.Window)) { Add-Pictures $dlg.FileNames }
}

# ---- сторінка "Колір"
function ConvertTo-Hex($h, $s, $v) {
    $rgb = foreach ($n in 5, 3, 1) { $k = ($n + $h / 60) % 6; [int][Math]::Round(255 * ($v - $v * $s * [Math]::Max(0.0, [Math]::Min([Math]::Min([double]$k, 4.0 - $k), 1.0)))) }
    return '#FF{0:X2}{1:X2}{2:X2}' -f $rgb[0], $rgb[1], $rgb[2]
}
function Read-Hex($hex) {
    $c = [Windows.Media.ColorConverter]::ConvertFromString($hex)
    $r = $c.R / 255.0; $g = $c.G / 255.0; $b = $c.B / 255.0
    $max = [Math]::Max($r, [Math]::Max($g, $b)); $gap = $max - [Math]::Min($r, [Math]::Min($g, $b))
    if ($gap -gt 0) {     # у сірих немає свого відтінку, лишаємо попередній
        $h = if ($max -eq $r) { 60 * (($g - $b) / $gap) } elseif ($max -eq $g) { 60 * (($b - $r) / $gap + 2) } else { 60 * (($r - $g) / $gap + 4) }
        $pick.H = ($h + 360) % 360
    }
    if ($max -gt 0) { $pick.S = $gap / $max }
    $pick.V = $max
}
function Fade($from, $to) { New-Object Windows.Media.LinearGradientBrush ([Windows.Media.ColorConverter]::ConvertFromString($from)), ([Windows.Media.ColorConverter]::ConvertFromString($to)), 0 }
function Update-Picker {
    $v = $ui.V; if (-not $v) { return }
    $pick.Busy = $true
    $hex = ConvertTo-Hex $pick.H $pick.S $pick.V
    $v.Now.Background = Brush $hex; $v.OldColor.Background = Brush $pick.Old; $v.Code.Text = '#' + $hex.Substring(3)
    $v.Base.Fill = Brush (ConvertTo-Hex $pick.H 1 1)
    [Windows.Controls.Canvas]::SetLeft($v.FieldDot, $pick.S * $v.Field.Width - 10); [Windows.Controls.Canvas]::SetTop($v.FieldDot, (1 - $pick.V) * $v.Field.Height - 10)
    $v.FieldDot.Fill = Brush $hex
    $v.Hue.Value = $pick.H; $v.Hue.Foreground = Brush (ConvertTo-Hex $pick.H 1 1)
    $v.Sat.Value = $pick.S * 100; $v.Sat.Foreground = Brush $hex; $v.Sat.Background = Fade (ConvertTo-Hex $pick.H 0 $pick.V) (ConvertTo-Hex $pick.H 1 $pick.V)
    $v.Val.Value = $pick.V * 100; $v.Val.Foreground = Brush (ConvertTo-Hex 0 0 $pick.V)
    $v.DarkHint.Visibility = if ($pick.V -lt 0.35) { 'Visible' } else { 'Hidden' }
    $pick.Busy = $false
}
function Set-Pick($hex) { Read-Hex $hex; Update-Picker }
function Use-Pick($remember) {
    $late.Stop()
    $hex = ConvertTo-Hex $pick.H $pick.S $pick.V
    if ($hex -eq $look.Color -or -not $ui.V) { return }
    $pick.Old = $look.Color; $look.Color = $hex
    if ($remember) { $look.History = @(@($hex) + @($look.History | Where-Object { $_ -ne $hex }) | Select-Object -First 10); Update-History }
    Save-Look; Update-Picker; Update-Preview
    foreach ($id in $figureIds) { if ($id -ne 'none' -and $ui.Holds[$id]) { $ui.Holds[$id].Child = New-Face $id $look.Color } }
    foreach ($b in $ui.V.Quick.Children) { $b.IsChecked = ($b.Tag -eq $hex) }
}
function Update-History {
    $v = $ui.V; $v.History.Children.Clear()
    foreach ($hex in $look.History) {
        $b = New-Object Windows.Controls.Button
        $b.Style = $v.Root.Resources['Cell']; $b.Background = Brush $hex; $b.Tag = $hex; Name-For $b ('#' + $hex.Substring(3))
        $b.Add_Click({ Set-Pick $this.Tag; Use-Pick })
        [void]$v.History.Children.Add($b)
    }
    $v.ClearHistory.IsEnabled = $look.History.Count -gt 0
}
# Поки людина тягне повзунок, лише показуємо колір, а застосовуємо, коли вона зупинилася
$late = New-Object Windows.Threading.DispatcherTimer
$late.Interval = [TimeSpan]::FromMilliseconds(300)
$late.Add_Tick({ if ([Windows.Input.Mouse]::LeftButton -ne 'Pressed') { Use-Pick $true } })
function Start-Late { Update-Picker; $late.Stop(); $late.Start() }
function Move-Field($at) {
    $f = $ui.V.Field
    $pick.S = [Math]::Max(0.0, [Math]::Min(1.0, $at.X / $f.Width)); $pick.V = 1 - [Math]::Max(0.0, [Math]::Min(1.0, $at.Y / $f.Height))
    Start-Late
}
$named = @(try {
    foreach ($row in [IO.File]::ReadAllLines((Join-Path $Dir 'colors.txt'))) {
        $p = $row.Trim() -split '\s*\|\s*'
        if ($p.Count -ge 3 -and $p[2] -match '^#?[0-9A-Fa-f]{6}$') { @{ Uk = $p[0]; En = $p[1]; Hex = $p[2].TrimStart('#').ToUpper() } }
    }
} catch {})
function New-ColorItem($name, $hex) { [pscustomobject]@{ Name = $name; Code = "#$hex" } }
function Find-Colors($query) {
    $q = ([string]$query).Trim() -replace "[\u2019\u02BC``]", "'"
    $key = if ($look.Lang -eq 'uk') { 'Uk' } else { 'En' }
    $code = $null
    if ($q -match '^#?([0-9A-Fa-f]{6})$') { $code = $Matches[1].ToUpper() }
    elseif ($q -match '^#([0-9A-Fa-f])([0-9A-Fa-f])([0-9A-Fa-f])$') { $code = ($Matches[1] * 2 + $Matches[2] * 2 + $Matches[3] * 2).ToUpper() }
    elseif ($q -match '^(?:rgb)?\s*\(?\s*(\d{1,3})[\s,;]+(\d{1,3})[\s,;]+(\d{1,3})\s*\)?$') {
        $rgb = [int]$Matches[1], [int]$Matches[2], [int]$Matches[3]
        if (($rgb | Measure-Object -Maximum).Maximum -le 255) { $code = '{0:X2}{1:X2}{2:X2}' -f $rgb[0], $rgb[1], $rgb[2] }
    }
    if ($code) {
        $same = @($named | Where-Object { $_.Hex -eq $code })
        if ($same) { return @($same | ForEach-Object { New-ColorItem $_[$key] $_.Hex }) }
        return @(New-ColorItem (L 'your_color') $code)
    }
    $hits = if ($q) {
        $cmp = [StringComparison]::OrdinalIgnoreCase
        $named | Where-Object { $_.Uk.IndexOf($q, $cmp) -ge 0 -or $_.En.IndexOf($q, $cmp) -ge 0 -or "#$($_.Hex)".IndexOf($q, $cmp) -ge 0 } |
            Sort-Object { if ($_.Uk.StartsWith($q, $cmp) -or $_.En.StartsWith($q, $cmp)) { 0 } else { 1 } }, { $_[$key] }
    } else { $named | Sort-Object { $_[$key] } }
    return @($hits | ForEach-Object { New-ColorItem $_[$key] $_.Hex })
}

# ---- сторінка "Підключення"
function Copy-Text($text) { try { [Windows.Forms.Clipboard]::SetDataObject($text, $true, 10, 50); $true } catch { $false } }
function Add-LinkRow($title, $value, $secret, $copyValue = $value) {
    $v = $ui.V; $res = $v.Root.Resources
    $row = New-Object Windows.Controls.DockPanel; $row.Margin = '0,9'
    $copy = New-Object Windows.Controls.Button; $copy.Style = $res['Soft']; $copy.FontSize = 13; $copy.Content = L 'copy'; $copy.Tag = $copyValue
    [Windows.Controls.DockPanel]::SetDock($copy, 'Right')
    [Windows.Automation.AutomationProperties]::SetName($copy, "$(L 'copy'): $title")
    $copy.Add_Click({ if (Copy-Text $this.Tag) { $this.Content = L 'copied' } })
    $copy.Add_MouseLeave({ $this.Content = L 'copy' })
    [void]$row.Children.Add($copy)
    $text = New-Object Windows.Controls.StackPanel; $text.VerticalAlignment = 'Center'
    $a = New-Object Windows.Controls.TextBlock; $a.Text = $title; $a.FontSize = 13; $a.Foreground = Brush '#FFB8B8BE'
    $b = New-Object Windows.Controls.TextBlock; $b.FontFamily = 'Cascadia Mono, Consolas'; $b.FontSize = 14; $b.Margin = '0,2,0,0'
    $b.Text = if ($secret) { [string]([char]0x2022) * 12 } else { $value }
    [void]$text.Children.Add($a); [void]$text.Children.Add($b)
    if ($secret) {
        $eye = New-Object Windows.Controls.Button; $eye.Style = $res['Soft']; $eye.FontSize = 13; $eye.Content = L 'reveal'; $eye.Margin = '0,0,8,0'
        $eye.Tag = @{ Box = $b; Value = $value; On = $false }
        [Windows.Controls.DockPanel]::SetDock($eye, 'Right')
        $eye.Add_Click({
            $s = $this.Tag; $s.On = -not $s.On
            $s.Box.Text = if ($s.On) { $s.Value } else { [string]([char]0x2022) * 12 }
            $this.Content = L $(if ($s.On) { 'conceal' } else { 'reveal' })
        })
        [void]$row.Children.Add($eye)
    }
    [void]$row.Children.Add($text)
    [void]$v.Links.Children.Add($row)
}
# Автозапуск це ярлик у папці "Автозавантаження". Диспетчер завдань може вимкнути його окремо, позначкою в реєстрі
$autoLink = Join-Path ([Environment]::GetFolderPath('Startup')) 'Phone Clipboard Island.lnk'
$autoMark = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder'
function Test-AutoStart {
    if (-not [IO.File]::Exists($autoLink)) { return $false }
    $mark = (Get-ItemProperty -LiteralPath $autoMark -ErrorAction SilentlyContinue).([IO.Path]::GetFileName($autoLink))
    return -not ($mark -and ($mark[0] -band 1))
}
function New-Shortcut($path, $arguments) {
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($path)
    $s.TargetPath = Join-Path $Dir 'PhoneClipboardIsland.exe'; $s.Arguments = $arguments; $s.WorkingDirectory = $Dir; $s.IconLocation = (Join-Path $Dir 'icon.ico') + ',0'
    $s.Save()
}
function Add-DesktopShortcut($button) {
    try { New-Shortcut (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Phone Clipboard Island.lnk') ''; $button.Content = L 'desk_ok' }
    catch { $Link.Error = "ярлик: $($_.Exception.Message)" }
}
function Set-AutoStart($on) {
    if (-not $on) { [IO.File]::Delete($autoLink); return }
    New-Shortcut $autoLink '--quiet'
    Remove-ItemProperty -LiteralPath $autoMark -Name ([IO.Path]::GetFileName($autoLink)) -ErrorAction SilentlyContinue
}
function Update-Link {
    $v = $ui.V; $v.Links.Children.Clear()
    foreach ($ip in @($Link.Ips)) { Add-LinkRow (L 'to_pc') "http://${ip}:$($Link.Port)/set"; Add-LinkRow (L 'from_pc') "http://${ip}:$($Link.Port)/get"; Add-LinkRow (L 'f_link') "http://${ip}:$($Link.Port)/files" $false "http://${ip}:$($Link.Port)/files#k=$($Link.Key)" }
    Add-LinkRow (L 'key') $Link.Key $true
    $v.Auto.IsChecked = Test-AutoStart
    $v.LastSeen.Text = if ($Link.Last) { "$(L 'last'): $($Link.Last)" } else { '' }
    $v.LastSeen.Visibility = if ($Link.Last) { 'Visible' } else { 'Collapsed' }
}

# ---- сторінка "Інструкція"
function New-Text($text, $size, $color) {
    $t = New-Object Windows.Controls.TextBlock
    $t.Text = $text; $t.FontSize = $size; $t.Foreground = Brush $color; $t.TextWrapping = 'Wrap'; $t.LineHeight = $size * 1.45; $t.VerticalAlignment = 'Center'
    return $t
}
# Картка з номером, назвою і рядками. Рядок це текст або @{ Value = те, що треба скопіювати; Secret = $true для ключа }
function New-Card($badge, $title, $lines, $numbered) {
    $card = New-Object Windows.Controls.Border
    $card.Background = Brush '#FF2C2C2E'; $card.CornerRadius = New-Object Windows.CornerRadius 14; $card.Padding = '18,15,18,16'; $card.Margin = '0,0,0,12'
    $box = New-Object Windows.Controls.StackPanel
    $top = New-Object Windows.Controls.DockPanel
    $dot = New-Object Windows.Controls.Border
    $dot.Width = $dot.Height = 30; $dot.CornerRadius = New-Object Windows.CornerRadius 15; $dot.Margin = '0,0,12,0'; $dot.VerticalAlignment = 'Top'
    $dot.Background = Brush $(if ($badge -is [int]) { '#FF0A6CDB' } else { '#FF48484A' })
    $dot.Child = if ($badge -is [int]) { $n = New-Text "$badge" 15 '#FFFFFFFF'; $n.FontWeight = 'SemiBold'; $n.HorizontalAlignment = 'Center'; $n } else { Glyph $badge.Code 14 '#FFFFFFFF' }
    $name = New-Text $title 15 '#FFF2F2F7'; $name.FontWeight = 'SemiBold'
    [void]$top.Children.Add($dot); [void]$top.Children.Add($name); [void]$box.Children.Add($top)
    $i = 0
    foreach ($line in $lines) {
        if ($line -is [string]) {
            $i++
            $row = New-Object Windows.Controls.DockPanel; $row.Margin = '42,9,0,0'
            if ($numbered) { $m = New-Text "$i." 14 '#FFB8B8BE'; $m.Width = 22; $m.VerticalAlignment = 'Top'; [void]$row.Children.Add($m) }
            [void]$row.Children.Add((New-Text $line 14 '#FFE5E5EA'))
        } else {
            $row = New-Object Windows.Controls.Border; $row.Background = Brush '#FF1C1C1E'; $row.CornerRadius = New-Object Windows.CornerRadius 10; $row.Margin = '64,8,0,0'; $row.Padding = '14,5,5,5'
            $in = New-Object Windows.Controls.DockPanel
            $copy = New-Object Windows.Controls.Button; $copy.Style = $ui.V.Root.Resources['Soft']; $copy.FontSize = 13; $copy.Content = L 'copy'; $copy.Tag = if ($line.Copy) { $line.Copy } else { $line.Value }
            [Windows.Controls.DockPanel]::SetDock($copy, 'Right')
            $copy.Add_Click({ if (Copy-Text $this.Tag) { $this.Content = L 'copied' } }); $copy.Add_MouseLeave({ $this.Content = L 'copy' })
            [void]$in.Children.Add($copy)
            $code = New-Text $line.Value 14 '#FFF2F2F7'; $code.FontFamily = 'Cascadia Mono, Consolas'
            if ($line.Secret) {
                $code.Text = [string]([char]0x2022) * 12
                $eye = New-Object Windows.Controls.Button; $eye.Style = $ui.V.Root.Resources['Soft']; $eye.FontSize = 13; $eye.Content = L 'reveal'; $eye.Margin = '0,0,6,0'; $eye.Tag = @{ Box = $code; Value = $line.Value; On = $false }
                [Windows.Controls.DockPanel]::SetDock($eye, 'Right')
                $eye.Add_Click({ $s = $this.Tag; $s.On = -not $s.On; $s.Box.Text = if ($s.On) { $s.Value } else { [string]([char]0x2022) * 12 }; $this.Content = L $(if ($s.On) { 'conceal' } else { 'reveal' }) })
                [void]$in.Children.Add($eye)
            }
            [void]$in.Children.Add($code); $row.Child = $in
        }
        [void]$box.Children.Add($row)
    }
    $card.Child = $box
    [void]$ui.V.Guide.Children.Add($card)
    return $box
}
function Update-Guide {
    $v = $ui.V; $v.Guide.Children.Clear()
    $ip = @(@($Link.Ips) | Where-Object { $_ }) + '192.168.x.x' | Select-Object -First 1
    $base = "http://${ip}:$($Link.Port)"
    $one = New-Card 1 (L 'g1') @((L 'g1_t')) $false
    $row = New-Object Windows.Controls.StackPanel; $row.Orientation = 'Horizontal'; $row.Margin = '42,12,0,0'
    if ($Link.Allowed) {
        $ok = Glyph 0xE73E 15 '#FF30D158'; $ok.Margin = '0,0,8,0'; [void]$row.Children.Add($ok); [void]$row.Children.Add((New-Text (L 'g1_ok') 14 '#FF30D158'))
    } else {
        $b = New-Object Windows.Controls.Button; $b.Style = $v.Root.Resources['Soft']; $b.Background = Brush '#FF0A6CDB'; $b.Foreground = Brush '#FFFFFFFF'; $b.Content = L 'g1_b'
        $b.Add_Click({ Request-Access })
        [void]$row.Children.Add($b)
    }
    [void]$one.Children.Add($row)
    [void](New-Card 2 (L 'g2') @((L 'g2_1'), (L 'g2_2'), @{ Value = "$base/set" }, (L 'g2_3'), @{ Value = $Link.Key; Secret = $true }, (L 'g2_4'), (L 'g2_5')) $true)
    [void](New-Card 3 (L 'g3') @((L 'g3_1'), @{ Value = "$base/get" }, (L 'g3_2')) $true)
    [void](New-Card 4 (L 'g4') @((L 'g4_1'), (L 'g4_2'), (L 'g4_3')) $false)
    [void](New-Card 5 (L 'gf') @((L 'gf_1'), @{ Value = "$base/files"; Copy = "$base/files#k=$($Link.Key)" }, (L 'gf_2'), (L 'gf_3'), (L 'gf_4')) $true)
    [void](New-Card @{ Code = 0xE897 } (L 'g5') @((L 'g5_1'), (L 'g5_2'), (L 'g5_3'), (L 'g5_4'), @{ Value = "$base/" }) $true)
    $warn = New-Text (L 'g_warn') 13 '#FFFFB340'; $warn.Margin = '4,2,4,0'; [void]$v.Guide.Children.Add($warn)
}
function Request-Access {
    try { Start-Process "$([Environment]::SystemDirectory)\WindowsPowerShell\v1.0\powershell.exe" -Verb RunAs -WindowStyle Hidden -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $Dir 'allow.ps1')`"" }
    catch {}     # людина натиснула "Ні" у вікні Windows
}
function Update-Access {
    $v = $ui.V; $ui.Seen = $Link.Allowed
    $v.Lamp.Fill = Brush $(if ($Link.Allowed) { '#FF30D158' } else { '#FFFFB340' })
    $v.Status.Text = L $(if ($Link.Allowed) { 'running' } else { 'g1' })
    if ($ui.Page -eq 'Guide') { Update-Guide }
}

# ---- саме вікно
function Show-Page($page) {
    $v = $ui.V; $ui.Page = $page
    foreach ($p in 'Look', 'Color', 'Lang', 'Link', 'Guide') { $v["Page$p"].Visibility = if ($p -eq $page) { 'Visible' } else { 'Collapsed' } }
    $v["Nav$page"].IsChecked = $true
    $v.Stage.Visibility = if ($page -notin 'Link', 'Guide') { 'Visible' } else { 'Collapsed' }
    if ($page -eq 'Link') { Update-Link }
    if ($page -eq 'Guide') { Update-Guide }
}
function Get-UiFont { switch ($look.Lang) { 'zh' { 'Segoe UI, Microsoft YaHei UI' } 'ja' { 'Segoe UI, Yu Gothic UI' } default { 'Segoe UI Variable Text, Segoe UI, Sylfaen' } } }
function Build-Content {
    $text = [regex]::Replace($pageXaml, '\{\{(\w+)\}\}', { param($m) [Security.SecurityElement]::Escape((L $m.Groups[1].Value)) })
    $root = [Windows.Markup.XamlReader]::Parse($text)
    $v = @{ Root = $root }
    foreach ($n in [regex]::Matches($pageXaml, 'x:Name="(\w+)"')) { $k = $n.Groups[1].Value; $el = $root.FindName($k); if ($el) { $v[$k] = $el } }
    $ui.V = $v; $ui.Tiles = @(); $ui.Holds = @{}; $ui.Armed = $null
    $w = $ui.Window
    $w.Title = L 'app'; $w.FontFamily = Get-UiFont
    $w.Language = [Windows.Markup.XmlLanguage]::GetLanguage(@{ zh = 'zh-CN'; ja = 'ja-JP' }[$look.Lang] + $(if ($look.Lang -notin 'zh', 'ja') { $look.Lang }))
    if ($w.Icon) { $v.Logo.Source = $ui.Logo }
    foreach ($p in 'Look', 'Color', 'Lang', 'Link', 'Guide') { $v["Nav$p"].Add_Checked({ Show-Page $this.Name.Substring(3) }) }

    foreach ($id in $figureIds) { [void]$v.Figures.Children.Add((New-Tile $id)) }
    Update-Pictures
    foreach ($m in 'ModeOne', 'ModeAll', 'ModeFav') { $v[$m].Add_Click({ $look.Mode = $this.Tag; Save-Look; Update-Marks; Update-Preview }) }
    $v.IslandOn.Add_Click({
        $look.Island = [bool]$this.IsChecked; Save-Look; Update-IslandSwitch
        if (-not $look.Island -and $win.IsVisible) { Close-Island }
    })
    Update-IslandSwitch
    $v.Add.Add_Click({ Ask-Pictures }); $v.AddEmpty.Add_Click({ Ask-Pictures })
    $root.Add_Drop({ if ($_.Data.GetDataPresent('FileDrop')) { Show-Page 'Look'; Add-Pictures $_.Data.GetData('FileDrop') } })

    foreach ($hex in $quickColors) {
        $b = New-Object Windows.Controls.RadioButton
        $b.Style = $root.Resources['Dot']; $b.GroupName = 'quick'; $b.Tag = $hex; $b.Background = Brush $hex; $b.IsChecked = ($hex -eq $look.Color); Name-For $b ('#' + $hex.Substring(3))
        $b.Add_Click({ Set-Pick $this.Tag; Use-Pick })
        [void]$v.Quick.Children.Add($b)
    }
    $v.Field.Add_MouseLeftButtonDown({ [void]$this.CaptureMouse(); Move-Field $_.GetPosition($this) })
    $v.Field.Add_MouseMove({ if ($this.IsMouseCaptured) { Move-Field $_.GetPosition($this) } })
    $v.Field.Add_MouseLeftButtonUp({ $this.ReleaseMouseCapture() })
    $v.Hue.Add_ValueChanged({ if (-not $pick.Busy) { $pick.H = $this.Value; Start-Late } })
    $v.Sat.Add_ValueChanged({ if (-not $pick.Busy) { $pick.S = $this.Value / 100; Start-Late } })
    $v.Val.Add_ValueChanged({ if (-not $pick.Busy) { $pick.V = $this.Value / 100; Start-Late } })
    $v.OldColor.Add_Click({ Set-Pick $pick.Old; Use-Pick })
    $v.ClearHistory.Add_Click({ $look.History = @(); Save-Look; Update-History })
    $v.Search.Add_GotKeyboardFocus({ $ui.V.SearchFrame.BorderBrush = Brush '#FF8E8E93' })
    $v.Search.Add_LostKeyboardFocus({ $ui.V.SearchFrame.BorderBrush = Brush '#FF2C2C2E' })
    $v.Search.Add_TextChanged({
        $v = $ui.V
        $v.Ghost.Visibility = if ($v.Search.Text) { 'Collapsed' } else { 'Visible' }
        $found = [object[]]@(Find-Colors $v.Search.Text)
        $v.Names.ItemsSource = $found
        $v.Nothing.Visibility = if ($found.Count) { 'Collapsed' } else { 'Visible' }
    })
    $v.Search.Add_PreviewKeyDown({
        if ($_.Key -eq 'Return' -and $ui.V.Names.Items.Count) { $ui.V.Names.SelectedIndex = 0; $_.Handled = $true }
        elseif ($_.Key -eq 'Escape' -and $this.Text) { $this.Text = ''; $_.Handled = $true }
    })
    $v.Names.ItemsSource = [object[]]@(Find-Colors '')
    $v.Names.Add_SelectionChanged({ $one = $ui.V.Names.SelectedItem; if ($one) { Set-Pick ('#FF' + $one.Code.Substring(1)); Start-Late } })
    Update-History; Set-Pick $look.Color

    foreach ($code in $langs) {
        if ($v.Langs.Children.Count) { $sep = New-Object Windows.Controls.Border; $sep.Height = 1; $sep.Margin = '16,0,0,0'; $sep.Background = Brush '#FF3A3A3C'; [void]$v.Langs.Children.Add($sep) }
        $b = New-Object Windows.Controls.RadioButton
        $b.Style = $root.Resources['Row']; $b.GroupName = 'lang'; $b.Tag = $code; $b.Content = Get-Text 'name' $code; $b.IsChecked = ($code -eq $look.Lang)
        $b.Add_Click({
            if ($look.Lang -eq $this.Tag) { return }
            $look.Lang = $this.Tag; Save-Look
            $at = $ui.V.PageLang.VerticalOffset
            Build-Content
            $ui.V.PageLang.UpdateLayout(); $ui.V.PageLang.ScrollToVerticalOffset($at)
            if ($ui.TrayText) { & $ui.TrayText }
        })
        [void]$v.Langs.Children.Add($b)
    }

    $v.Auto.Add_Click({
        try { Set-AutoStart ([bool]$this.IsChecked) } catch { $Link.Error = "автозапуск: $($_.Exception.Message)" }
        $this.IsChecked = Test-AutoStart
    })
    $v.Desk.Add_Click({ Add-DesktopShortcut $this })
    $v.Photos.Add_Click({ Open-Photos })
    $v.Quit.Add_Click({ Stop-App })
    $w.Content = $root
    Show-Page $ui.Page
    Update-Access
    Update-Preview
}
function Open-Photos {
    $folder = Get-PhotoFolder
    if (-not [IO.Directory]::Exists($folder)) { [void][IO.Directory]::CreateDirectory($folder) }
    Start-Process "$env:SystemRoot\explorer.exe" "`"$folder`""
}
function Open-Window($page) {
    if ($ui.Window) {
        if ($ui.Window.WindowState -eq 'Minimized') { $ui.Window.WindowState = 'Normal' }
        if ($page) { Show-Page $page }
        [void]$ui.Window.Activate(); $ui.Window.Topmost = $true; $ui.Window.Topmost = $false
        return
    }
    $w = New-Object Windows.Window
    $w.Width = 976; $w.Height = [Math]::Min(700, [Windows.SystemParameters]::WorkArea.Height - 20); $w.ResizeMode = 'CanMinimize'; $w.WindowStartupLocation = 'CenterScreen'
    $w.Background = Brush '#FF1C1C1E'; $w.UseLayoutRounding = $true
    try {
        $icon = [Windows.Media.Imaging.BitmapDecoder]::Create((New-Object IO.MemoryStream(, [IO.File]::ReadAllBytes((Join-Path $Dir 'icon.ico')))), 'None', 'OnLoad')
        $w.Icon = $icon.Frames[0]; $ui.Logo = $icon.Frames | Sort-Object PixelWidth | Where-Object { $_.PixelWidth -ge 64 } | Select-Object -First 1
    } catch {}
    # Темна смуга заголовка, щоб вона не вибивалася з вікна
    $w.Add_SourceInitialized({
        $h = (New-Object Windows.Interop.WindowInteropHelper $this).Handle
        $on = 1; [void][IslandNative]::DwmSetWindowAttribute($h, 20, [ref]$on, 4)
        $bar = 0x181616; [void][IslandNative]::DwmSetWindowAttribute($h, 35, [ref]$bar, 4)
    })
    $w.Add_Closed({ $late.Stop(); $ui.Window = $null; $ui.V = $null; $ui.Tiles = @(); $ui.Holds = @{} })
    $ui.Window = $w
    if ($page) { $ui.Page = $page }
    Build-Content
    $w.Show(); [void]$w.Activate(); $w.Topmost = $true; $w.Topmost = $false
}
