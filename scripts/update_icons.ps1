Add-Type -AssemblyName System.Drawing

$sourcePath = 'application/assets/images/branding/figma_app_icon_1024.png'
if (-not (Test-Path $sourcePath)) {
    Write-Error "Source image not found: $sourcePath"
    exit 1
}

$srcImg = [System.Drawing.Image]::FromFile((Resolve-Path $sourcePath).Path)

function Resize-Image($img, $width, $height, $destPath) {
    $destDir = Split-Path $destPath -Parent
    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }
    $destBmp = New-Object System.Drawing.Bitmap($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($destBmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($img, 0, 0, $width, $height)
    $g.Dispose()

    $tmp = [System.IO.Path]::GetTempFileName() + ".png"
    $destBmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
    $destBmp.Dispose()
    Move-Item -Path $tmp -Destination $destPath -Force
    Write-Host "Generated: $destPath ($width x $height)"
}

# 1. Branding Assets
Copy-Item $sourcePath -Destination 'application/assets/images/branding/app_icon.png' -Force
Copy-Item $sourcePath -Destination 'application/assets/images/branding/sacred_diya_logo.png' -Force
Copy-Item $sourcePath -Destination 'public/assets/images/branding/sacred_diya_logo.png' -Force

# 2. Android Mipmaps
Resize-Image $srcImg 48 48 'application/android/app/src/main/res/mipmap-mdpi/ic_launcher.png'
Resize-Image $srcImg 72 72 'application/android/app/src/main/res/mipmap-hdpi/ic_launcher.png'
Resize-Image $srcImg 96 96 'application/android/app/src/main/res/mipmap-xhdpi/ic_launcher.png'
Resize-Image $srcImg 144 144 'application/android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png'
Resize-Image $srcImg 192 192 'application/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png'

# 3. iOS Icons
$iosDir = 'application/ios/Runner/Assets.xcassets/AppIcon.appiconset'
Resize-Image $srcImg 1024 1024 "$iosDir/Icon-App-1024x1024@1x.png"
Resize-Image $srcImg 20 20 "$iosDir/Icon-App-20x20@1x.png"
Resize-Image $srcImg 40 40 "$iosDir/Icon-App-20x20@2x.png"
Resize-Image $srcImg 60 60 "$iosDir/Icon-App-20x20@3x.png"
Resize-Image $srcImg 29 29 "$iosDir/Icon-App-29x29@1x.png"
Resize-Image $srcImg 58 58 "$iosDir/Icon-App-29x29@2x.png"
Resize-Image $srcImg 87 87 "$iosDir/Icon-App-29x29@3x.png"
Resize-Image $srcImg 40 40 "$iosDir/Icon-App-40x40@1x.png"
Resize-Image $srcImg 80 80 "$iosDir/Icon-App-40x40@2x.png"
Resize-Image $srcImg 120 120 "$iosDir/Icon-App-40x40@3x.png"
Resize-Image $srcImg 120 120 "$iosDir/Icon-App-60x60@2x.png"
Resize-Image $srcImg 180 180 "$iosDir/Icon-App-60x60@3x.png"
Resize-Image $srcImg 76 76 "$iosDir/Icon-App-76x76@1x.png"
Resize-Image $srcImg 152 152 "$iosDir/Icon-App-76x76@2x.png"
Resize-Image $srcImg 167 167 "$iosDir/Icon-App-83.5x83.5@2x.png"

# 4. macOS Icons
$macosDir = 'application/macos/Runner/Assets.xcassets/AppIcon.appiconset'
Resize-Image $srcImg 16 16 "$macosDir/app_icon_16.png"
Resize-Image $srcImg 32 32 "$macosDir/app_icon_32.png"
Resize-Image $srcImg 64 64 "$macosDir/app_icon_64.png"
Resize-Image $srcImg 128 128 "$macosDir/app_icon_128.png"
Resize-Image $srcImg 256 256 "$macosDir/app_icon_256.png"
Resize-Image $srcImg 512 512 "$macosDir/app_icon_512.png"
Resize-Image $srcImg 1024 1024 "$macosDir/app_icon_1024.png"

# 5. Web Icons
Resize-Image $srcImg 32 32 'application/web/favicon.png'
Resize-Image $srcImg 192 192 'application/web/icons/Icon-192.png'
Resize-Image $srcImg 512 512 'application/web/icons/Icon-512.png'
Resize-Image $srcImg 192 192 'application/web/icons/Icon-maskable-192.png'
Resize-Image $srcImg 512 512 'application/web/icons/Icon-maskable-512.png'

# 6. Windows .ico icon
$bmp256 = New-Object System.Drawing.Bitmap($srcImg, 256, 256)
$iconHandle = $bmp256.GetHicon()
$icon = [System.Drawing.Icon]::FromHandle($iconHandle)
$icoStream = [System.IO.File]::OpenWrite('application/windows/runner/resources/app_icon.ico')
$icon.Save($icoStream)
$icoStream.Close()
$bmp256.Dispose()
Write-Host "Generated: application/windows/runner/resources/app_icon.ico"

$srcImg.Dispose()
Write-Host "All icons generated successfully!"
