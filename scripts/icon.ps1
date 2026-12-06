$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$Root = Split-Path -Parent $PSScriptRoot
$S = 1024

function New-RoundPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = [float](2 * $r)
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc(($x + $w - $d), $y, $d, $d, 270, 90)
    $p.AddArc(($x + $w - $d), ($y + $h - $d), $d, $d, 0, 90)
    $p.AddArc($x, ($y + $h - $d), $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

function Draw-CenteredText($g, [string]$text, [string]$family, [float]$em, [string]$style, [float]$cx, [float]$cy, [int]$alpha) {
    $fs = [System.Drawing.FontStyle]::Regular
    if ($style -eq 'italic') { $fs = [System.Drawing.FontStyle]::Italic }
    $font = New-Object System.Drawing.Font($family, $em, $fs, [System.Drawing.GraphicsUnit]::Pixel)
    $color = [System.Drawing.Color]::FromArgb($alpha, 255, 255, 255)
    $brush = New-Object System.Drawing.SolidBrush($color)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $rect = New-Object System.Drawing.RectangleF(($cx - $S), ($cy - $S), (2 * $S), (2 * $S))
    $g.DrawString($text, $font, $brush, $rect, $sf)
    $brush.Dispose()
    $font.Dispose()
    $sf.Dispose()
}

function New-SymbolBitmap {
    $bmp = New-Object System.Drawing.Bitmap($S, $S, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([System.Drawing.Color]::Transparent)

    $integral = [string][char]0x222B
    Draw-CenteredText $g $integral 'Cambria Math' ([float]($S * 0.585)) 'regular' ([float]($S * 0.462)) ([float]($S * 0.578)) 255
    Draw-CenteredText $g 'dx' 'Cambria' ([float]($S * 0.172)) 'italic' ([float]($S * 0.704)) ([float]($S * 0.636)) 234

    $g.Dispose()
    return $bmp
}

function New-LegacyBitmap($symbol) {
    $bmp = New-Object System.Drawing.Bitmap($S, $S, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.Clear([System.Drawing.Color]::Transparent)

    $rect = New-Object System.Drawing.RectangleF(0, 0, $S, $S)
    $path = New-RoundPath 0 0 $S $S ([float]($S * 0.235))
    $c1 = [System.Drawing.Color]::FromArgb(255, 96, 100, 241)
    $c2 = [System.Drawing.Color]::FromArgb(255, 67, 56, 202)
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $c1, $c2, [float]62)
    $g.FillPath($brush, $path)

    $hlRect = New-Object System.Drawing.RectangleF(0, 0, ($S * 0.9), ($S * 0.9))
    $hl1 = [System.Drawing.Color]::FromArgb(46, 255, 255, 255)
    $hl2 = [System.Drawing.Color]::FromArgb(0, 255, 255, 255)
    $hl = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $hl1, $hl2, [float]48)
    $g.FillPath($hl, $path)

    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(24, 255, 255, 255), [float]($S * 0.009))
    $g.DrawEllipse($pen, [float]($S * 0.66), [float](-$S * 0.30), [float]($S * 0.86), [float]($S * 0.86))
    $g.DrawEllipse($pen, [float](-$S * 0.34), [float]($S * 0.68), [float]($S * 0.76), [float]($S * 0.76))
    $pen.Dispose()

    $g.DrawImage($symbol, 0, 0, $S, $S)

    $brush.Dispose()
    $hl.Dispose()
    $path.Dispose()
    $g.Dispose()
    return $bmp
}

function New-ForegroundBitmap($symbol) {
    $bmp = New-Object System.Drawing.Bitmap($S, $S, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)

    $scale = 0.72
    $w = [float]($S * $scale)
    $x = [float](($S - $w) / 2 - $S * 0.028)
    $y = [float](($S - $w) / 2 + $S * 0.022)
    $g.DrawImage($symbol, (New-Object System.Drawing.RectangleF($x, $y, $w, $w)))

    $g.Dispose()
    return $bmp
}

function Save-Resized($src, [int]$size, [string]$outPath) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($src, (New-Object System.Drawing.Rectangle(0, 0, $size, $size)))
    $g.Dispose()
    $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

$symbol = New-SymbolBitmap
$legacy = New-LegacyBitmap $symbol
$fg = New-ForegroundBitmap $symbol

# previews
$legacy.Save((Join-Path $Root 'build\icon_preview.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$fg.Save((Join-Path $Root 'build\icon_fg_preview.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$symbol.Save((Join-Path $Root 'build\icon_symbol.png'), [System.Drawing.Imaging.ImageFormat]::Png)

$densities = @{
    'mdpi'    = 48
    'hdpi'    = 72
    'xhdpi'   = 96
    'xxhdpi'  = 144
    'xxxhdpi' = 192
}
$fgsizes = @{
    'mdpi'    = 108
    'hdpi'    = 162
    'xhdpi'   = 216
    'xxhdpi'  = 324
    'xxxhdpi' = 432
}

foreach ($key in $densities.Keys) {
    $dir = Join-Path $Root ("app\res\mipmap-" + $key)
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    Save-Resized $legacy $densities[$key] (Join-Path $dir 'ic_launcher.png')
    Save-Resized $fg $fgsizes[$key] (Join-Path $dir 'ic_launcher_fg.png')
}

$legacy.Dispose()
$fg.Dispose()
$symbol.Dispose()
Write-Output 'icons done'