# Фігурки, свої картинки й збережені налаштування. Підключається з island.ps1
$figureIds = 'smile', 'wink', 'cat', 'heart', 'stars', 'wave', 'check', 'none'
$settingsFile = Join-Path $Dir 'settings.json'
$picDir = Join-Path $Dir 'pictures'
$look = @{ Face = 'smile'; Mode = 'one'; Fav = @(); Color = '#FFFFD60A'; Lang = $defaultLang; History = @(); Island = $true }
if (-not [IO.Directory]::Exists($picDir)) { [void][IO.Directory]::CreateDirectory($picDir) }

function L($key) { Get-Text $key $look.Lang }
function Save-Look { try { [IO.File]::WriteAllText($settingsFile, ($look | ConvertTo-Json)) } catch {} }
function Test-Face($id) { $figureIds -contains $id -or ($id -like 'pic:*' -and [IO.File]::Exists((Join-Path $picDir $id.Substring(4)))) }
function Get-Pictures { [IO.Directory]::GetFiles($picDir) | Where-Object { $_ -match '\.(png|jpe?g|gif|bmp)$' } | Sort-Object { [IO.File]::GetCreationTimeUtc($_) } | ForEach-Object { 'pic:' + [IO.Path]::GetFileName($_) } }
function Import-Picture($file) {
    $ext = [IO.Path]::GetExtension($file).ToLower()
    if ($ext -notin '.png', '.jpg', '.jpeg', '.gif', '.bmp' -or (New-Object IO.FileInfo $file).Length -gt 30MB) { throw 'bad picture' }
    $bytes = [IO.File]::ReadAllBytes($file)
    [Drawing.Image]::FromStream((New-Object IO.MemoryStream(, $bytes))).Dispose()
    $base = [IO.Path]::GetFileNameWithoutExtension($file); $name = $base + $ext; $n = 2
    while ([IO.File]::Exists((Join-Path $picDir $name))) { $name = "$base ($n)$ext"; $n++ }
    [IO.File]::WriteAllBytes((Join-Path $picDir $name), $bytes)
    return "pic:$name"
}

$lastFace = @{ Id = '' }
function Get-Favorites { @($look.Fav | Where-Object { Test-Face $_ }) }
# Яку фігурку показати зараз: вибрану, будь-яку або з улюблених. Двічі поспіль ту саму не показуємо
function Get-NextFace {
    $pool = switch ($look.Mode) { 'all' { @($figureIds | Where-Object { $_ -ne 'none' }) + @(Get-Pictures) } 'fav' { @(Get-Favorites) } default { @() } }
    $pool = @($pool | Where-Object { $_ })
    if (-not $pool.Count) { $id = if (Test-Face $look.Face) { $look.Face } else { 'smile' } }
    else {
        $fresh = @($pool | Where-Object { $_ -ne $lastFace.Id })
        $id = if ($fresh.Count) { $fresh | Get-Random } else { $pool[0] }
    }
    $lastFace.Id = $id
    return $id
}

try {
    $saved = [IO.File]::ReadAllText($settingsFile) | ConvertFrom-Json
    if ($saved.Island -is [bool]) { $look.Island = $saved.Island }
    if ($saved.Color -match '^#FF[0-9A-F]{6}$') { $look.Color = [string]$saved.Color }
    if ($langs -contains $saved.Lang) { $look.Lang = [string]$saved.Lang }
    $look.History = @($saved.History | Where-Object { $_ -match '^#FF[0-9A-F]{6}$' } | Select-Object -First 10)
    if ($saved.Mode -in 'one', 'all', 'fav') { $look.Mode = [string]$saved.Mode } elseif ($saved.Face -eq 'random') { $look.Mode = 'all' }
    $look.Fav = @($saved.Fav | Where-Object { $_ } | ForEach-Object { [string]$_ })
    # Своя картинка зі старої версії переїжджає в папку pictures
    foreach ($old in [IO.Directory]::GetFiles($Dir, 'my-picture.*')) {
        $moved = Import-Picture $old; [IO.File]::Delete($old)
        if ($saved.Face -eq 'own') { $look.Face = $moved }
    }
    if (Test-Face $saved.Face) { $look.Face = [string]$saved.Face }
} catch {}
# Анімація: кадри "секунда:значення", літера b в кінці робить рух пружним
function Frames($target, $prop, $frames, $loop) {
    $keys = foreach ($f in $frames -split ' ') {
        $p = $f -split ':'
        if ($p[2]) { "<EasingDoubleKeyFrame KeyTime='0:0:$($p[0])' Value='$($p[1])'><EasingDoubleKeyFrame.EasingFunction><BackEase Amplitude='0.6' EasingMode='EaseOut'/></EasingDoubleKeyFrame.EasingFunction></EasingDoubleKeyFrame>" }
        else { "<SplineDoubleKeyFrame KeyTime='0:0:$($p[0])' Value='$($p[1])' KeySpline='0.35,0 0.25,1'/>" }
    }
    $rep = if ($loop) { "RepeatBehavior='Forever' Duration='0:0:$loop'" }
    "<DoubleAnimationUsingKeyFrames Storyboard.TargetName='$target' Storyboard.TargetProperty='$prop' $rep>$($keys -join '')</DoubleAnimationUsingKeyFrames>"
}
function Eye($name, $x, $y) { "<Rectangle Canvas.Left='$x' Canvas.Top='$y' Width='9' Height='17' RadiusX='4.5' RadiusY='4.5' Fill='{C}'><Rectangle.RenderTransform><ScaleTransform x:Name='$name' CenterX='4.5' CenterY='8.5'/></Rectangle.RenderTransform></Rectangle>" }
function Star($name, $x, $y, $r) {
    $q = [int]($r * 0.22)
    "<Path Canvas.Left='$x' Canvas.Top='$y' Fill='{C}' Data='M 0,-$r Q $q,-$q $r,0 Q $q,$q 0,$r Q -$q,$q -$r,0 Q -$q,-$q 0,-$r Z'><Path.RenderTransform><ScaleTransform x:Name='$name'/></Path.RenderTransform></Path>"
}
$ring = "<Ellipse x:Name='ring' Canvas.Left='7' Canvas.Top='7' Width='86' Height='86' Stroke='{C}' StrokeThickness='7' StrokeDashArray='36 36'/>"
$line = "Stroke='{C}' StrokeThickness='7' StrokeStartLineCap='Round' StrokeEndLineCap='Round' StrokeLineJoin='Round'"

function New-Face($id, $color) {
    if ($id -like 'pic:*') { return New-PictureFace $id }
    $draw = Frames 'ring' 'StrokeDashOffset' '0:36 0.3:36 0.95:0'
    $nod = Frames 'turn' 'Angle' '0:0 1.3:0 1.5:-13 1.75:11 1.95:-5 2.15:0' '3.6'
    $pop = (Frames 'size' 'ScaleX' '0:0.6 0.25:0.6 0.75:1:b') + (Frames 'size' 'ScaleY' '0:0.6 0.25:0.6 0.75:1:b')
    switch ($id) {
        'smile' {
            $shape = $ring + (Eye 'e1' 31 31) + (Eye 'e2' 60 31) + "<Path x:Name='mouth' $line StrokeDashArray='10 10' Data='M 28,59 Q 50,83 72,59'/>"
            $move = $pop + $draw + $nod + (Frames 'mouth' 'StrokeDashOffset' '0:10 0.75:10 1.15:0')
            foreach ($e in 'e1', 'e2') { $move += Frames $e 'ScaleY' '0:1 2.5:1 2.6:0.1 2.72:1' '3.6' }
        }
        'wink' {
            $shape = $ring + (Eye 'e1' 31 31) + (Eye 'e2' 60 31) + "<Path Fill='#FFFF6482' Data='M 50,69 L 66,64 Q 70,82 60,83 Q 51,83 50,69 Z'/><Path x:Name='mouth' $line StrokeDashArray='10 10' Data='M 28,59 Q 50,80 72,59'/>"
            $move = $pop + $draw + (Frames 'turn' 'Angle' '0:0 1.1:0 1.35:12 2:12 2.3:0' '3.2') + (Frames 'mouth' 'StrokeDashOffset' '0:10 0.6:10 1:0') + (Frames 'e2' 'ScaleY' '0:1 1.15:1 1.3:0.14 1.95:0.14 2.1:1' '3.2')
        }
        'cat' {
            $shape = "<Path $line Data='M 20,14 L 35,29 Q 50,24 65,29 L 80,14 L 85,52 Q 83,87 50,87 Q 17,87 15,52 Z'/>" + (Eye 'e1' 31 42) + (Eye 'e2' 60 42) +
                "<Path $($line.Replace("'7'", "'5'")) Data='M 39,67 Q 44.5,74 50,67 Q 55.5,74 61,67'/><Path $($line.Replace("'7'", "'4'")) Data='M 3,56 L 13,58 M 3,69 L 14,67 M 97,56 L 87,58 M 97,69 L 86,67'/>"
            $move = $pop + $nod
            foreach ($e in 'e1', 'e2') { $move += Frames $e 'ScaleY' '0:1 1:1 1.1:0.1 1.22:1 2.6:1 2.7:0.1 2.95:0.1 3.1:1' '3.6' }
        }
        'heart' {
            $shape = "<Path Fill='{C}' Data='M 50,88 C 6,56 8,16 33,16 C 43,16 50,25 50,31 C 50,25 57,16 67,16 C 92,16 94,56 50,88 Z'/>"
            $beat = '0:0.86 0.16:1.06 0.32:0.92 0.48:1.04 0.8:0.86'
            $move = (Frames 'size' 'ScaleX' $beat '1.15') + (Frames 'size' 'ScaleY' $beat '1.15')
        }
        'stars' {
            $shape = (Star 's1' 42 58 36) + (Star 's2' 80 24 18) + (Star 's3' 84 82 12)
            $move = Frames 'turn' 'Angle' '0:-14 1:10 2:-14' '2'
            $n = 0
            foreach ($v in '0:0.75 0.5:1.05 1:0.75', '0:0.2 0.3:0.2 0.7:1.1 1.2:0.2', '0:1 0.5:0.15 1:1') { $n++; foreach ($axis in 'ScaleX', 'ScaleY') { $move += Frames "s$n" $axis $v @('1', '1.3', '1')[$n - 1] } }
        }
        'wave' {
            $shape = ''; $move = ''
            $steps = '0:0.35 0.3:0.9 0.6:0.5 0.9:0.35', '0:0.8 0.25:0.4 0.6:1 0.9:0.8', '0:0.5 0.35:1 0.65:0.35 0.9:0.5', '0:1 0.3:0.45 0.55:0.85 0.9:1', '0:0.4 0.25:0.75 0.6:0.3 0.9:0.4'
            0..4 | ForEach-Object {
                $shape += "<Rectangle Canvas.Left='$(8 + $_ * 18)' Canvas.Top='12' Width='11' Height='76' RadiusX='5.5' RadiusY='5.5' Fill='{C}'><Rectangle.RenderTransform><ScaleTransform x:Name='b$_' CenterY='38' ScaleY='0.7'/></Rectangle.RenderTransform></Rectangle>"
                $move += Frames "b$_" 'ScaleY' $steps[$_] '0.9'
            }
        }
        'check' {
            $shape = $ring + "<Path x:Name='tick' $($line.Replace("'7'", "'9'")) StrokeDashArray='8 8' Data='M 30,52 L 44,66 L 71,37'/>"
            $move = $draw + (Frames 'tick' 'StrokeDashOffset' '0:8 0.85:8 1.2:0') + (Frames 'size' 'ScaleX' '0:1 1.1:1 1.25:1.13 1.6:1:b') + (Frames 'size' 'ScaleY' '0:1 1.1:1 1.25:1.13 1.6:1:b')
        }
        default { return $null }
    }
    $go = if ($motion) { "<Viewbox.Triggers><EventTrigger RoutedEvent='FrameworkElement.Loaded'><BeginStoryboard><Storyboard>$move</Storyboard></BeginStoryboard></EventTrigger></Viewbox.Triggers>" }
    $x = "<Viewbox xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' xmlns:x='http://schemas.microsoft.com/winfx/2006/xaml'>$go<Canvas Width='100' Height='100'><Canvas.RenderTransform><TransformGroup><ScaleTransform x:Name='size' CenterX='50' CenterY='50'/><RotateTransform x:Name='turn' CenterX='50' CenterY='50'/></TransformGroup></Canvas.RenderTransform>$shape</Canvas></Viewbox>"
    return [Windows.Markup.XamlReader]::Parse($x.Replace('{C}', $color))
}

# Своя картинка або GIF. Кадри складає System.Drawing (WPF сам GIF не оживляє) і вони лишаються в пам'яті
$picCache = @{}
function Read-Picture($id) {
    if ($picCache[$id]) { return $picCache[$id] }
    $src = [Drawing.Image]::FromStream((New-Object IO.MemoryStream(, [IO.File]::ReadAllBytes((Join-Path $picDir $id.Substring(4))))))
    try {
        if ($src.PropertyIdList -contains 274) {
            $turn = @{ 3 = 'Rotate180FlipNone'; 6 = 'Rotate90FlipNone'; 8 = 'Rotate270FlipNone' }[[int]$src.GetPropertyItem(274).Value[0]]
            if ($turn) { $src.RotateFlip($turn) }
        }
        $dim = New-Object Drawing.Imaging.FrameDimension $src.FrameDimensionsList[0]
        $count = if ($motion) { [Math]::Min(90, $src.GetFrameCount($dim)) } else { 1 }
        $delays = $null
        if ($count -gt 1 -and $src.PropertyIdList -contains 20736) { $delays = $src.GetPropertyItem(20736).Value }
        $k = [Math]::Min(1.0, 160 / [Math]::Min($src.Width, $src.Height))
        $pw = [Math]::Max(1, [Math]::Min(480, [int]($src.Width * $k))); $ph = [Math]::Max(1, [Math]::Min(480, [int]($src.Height * $k)))
        $anim = New-Object Windows.Media.Animation.ObjectAnimationUsingKeyFrames
        $at = 0; $first = $null; $cutout = $false
        for ($i = 0; $i -lt $count; $i++) {
            if ($count -gt 1) { [void]$src.SelectActiveFrame($dim, $i) }
            $small = New-Object Drawing.Bitmap $pw, $ph
            $g = [Drawing.Graphics]::FromImage($small); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'; $g.DrawImage($src, 0, 0, $pw, $ph); $g.Dispose()
            if ($i -eq 0) { $cutout = $small.GetPixel(0, 0).A -lt 40 -or $small.GetPixel($pw - 1, 0).A -lt 40 }
            $out = New-Object IO.MemoryStream; $small.Save($out, [Drawing.Imaging.ImageFormat]::Png); $small.Dispose(); $out.Position = 0
            $frame = [Windows.Media.Imaging.BitmapFrame]::Create($out, 'None', 'OnLoad'); $frame.Freeze()
            if (-not $first) { $first = $frame }
            [void]$anim.KeyFrames.Add((New-Object Windows.Media.Animation.DiscreteObjectKeyFrame $frame, ([Windows.Media.Animation.KeyTime]::FromTimeSpan([TimeSpan]::FromMilliseconds($at)))))
            $wait = if ($delays) { [BitConverter]::ToInt32($delays, $i * 4) * 10 } else { 100 }
            $at += if ($wait -lt 20) { 100 } else { $wait }
        }
    } finally { $src.Dispose() }
    $anim.Duration = [TimeSpan]::FromMilliseconds($at); $anim.RepeatBehavior = [Windows.Media.Animation.RepeatBehavior]::Forever
    $picCache[$id] = @{ First = $first; Anim = $(if ($count -gt 1) { $anim }); Cutout = $cutout }
    return $picCache[$id]
}
# Фото заповнює квадрат із заокругленими кутами, наліпка з прозорим тлом лишається цілою
function New-PictureFace($id) {
    $pic = Read-Picture $id
    $brush = New-Object Windows.Media.ImageBrush $pic.First
    $brush.Stretch = if ($pic.Cutout) { 'Uniform' } else { 'UniformToFill' }
    [Windows.Media.RenderOptions]::SetBitmapScalingMode($brush, 'HighQuality')
    if ($pic.Anim) { $brush.BeginAnimation([Windows.Media.ImageBrush]::ImageSourceProperty, $pic.Anim) }
    $box = New-Object Windows.Controls.Border
    $box.CornerRadius = New-Object Windows.CornerRadius $(if ($pic.Cutout) { 0 } else { 13 })
    $box.Background = $brush
    return $box
}