# Rehace los iconos de STICK QUANTITY a partir de LOGO.png, que es la fuente unica del logo.
# El ultimo numero es el acercamiento: el favicon agranda el dibujo para que se lea a 16 px.
# Uso: powershell -ExecutionPolicy Bypass -File tools\gen-favicon.ps1   (desde la raiz del proyecto)
Add-Type -AssemblyName System.Drawing
$OUT = Split-Path -Parent $PSScriptRoot
$logo = [System.Drawing.Image]::FromFile((Join-Path $OUT "LOGO.png"))

function New-Icono($size, $zoom, $nombre) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.Clear([System.Drawing.Color]::FromArgb(30, 31, 31))   # #1E1F1F
  $lado = $size * $zoom
  $o = ($size - $lado) / 2
  $g.DrawImage($logo, [float]$o, [float]$o, [float]$lado, [float]$lado)
  $g.Dispose()
  $bmp.Save((Join-Path $OUT $nombre), [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}

New-Icono 512 1.0 "icon-512.png"
# apple-touch-icon.png NO sale de aqui: se hace con icono_ios.py (STICK UI SYSTEM, nucleo/marca) desde icon-512.png
New-Icono 64 1.7 "favicon.png"
$logo.Dispose()
