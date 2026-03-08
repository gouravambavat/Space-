# Charav Space - Automated Setup Script
# This script helps you get started quickly

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Charav Space - Setup Assistant" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Check if Flutter is installed
Write-Host "Checking Flutter installation..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version 2>&1
    Write-Host "✓ Flutter is installed!" -ForegroundColor Green
    Write-Host "$flutterVersion" -ForegroundColor Gray
} catch {
    Write-Host "✗ Flutter not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install Flutter first:" -ForegroundColor Yellow
    Write-Host "1. Download from: https://docs.flutter.dev/get-started/install/windows" -ForegroundColor White
    Write-Host "2. Extract to C:\src\flutter" -ForegroundColor White
    Write-Host "3. Add C:\src\flutter\bin to your PATH" -ForegroundColor White
    Write-Host "4. Restart your terminal" -ForegroundColor White
    Write-Host ""
    exit 1
}

Write-Host ""
Write-Host "Checking Android SDK..." -ForegroundColor Yellow
try {
    $androidLicense = adb version 2>&1
    Write-Host "✓ Android SDK tools found!" -ForegroundColor Green
} catch {
    Write-Host "! Android SDK not fully configured" -ForegroundColor Yellow
    Write-Host "Run: flutter doctor --android-licenses" -ForegroundColor White
}

Write-Host ""
Write-Host "Installing dependencies..." -ForegroundColor Yellow
flutter pub get

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Dependencies installed!" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to install dependencies" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Running flutter doctor..." -ForegroundColor Yellow
flutter doctor -v

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Connect an Android device or start an emulator" -ForegroundColor White
Write-Host "2. Run: flutter run" -ForegroundColor White
Write-Host ""
Write-Host "For Firebase configuration, see:" -ForegroundColor White
Write-Host "- INSTALL_AND_RUN.md" -ForegroundColor Cyan
Write-Host "- SETUP_GUIDE.md" -ForegroundColor Cyan
Write-Host ""
