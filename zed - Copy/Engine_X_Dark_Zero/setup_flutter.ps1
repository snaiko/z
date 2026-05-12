# PowerShell Script to Setup Flutter Environment for Engine X
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Engine X (Dark Zero) - Flutter Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Check if Flutter is installed
$flutterPath = Get-Command flutter -ErrorAction SilentlyContinue

if (-not $flutterPath) {
    Write-Host "Flutter not found. Installing Flutter..." -ForegroundColor Yellow
    
    # Download Flutter
    $flutterZip = "flutter_windows_3.16.0-stable.zip"
    $flutterUrl = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip"
    $downloadPath = "$env:USERPROFILE\Downloads\$flutterZip"
    
    Write-Host "Downloading Flutter from: $flutterUrl" -ForegroundColor Green
    Invoke-WebRequest -Uri $flutterUrl -OutFile $downloadPath
    
    # Extract Flutter
    Write-Host "Extracting Flutter to C:\" -ForegroundColor Green
    Expand-Archive -Path $downloadPath -DestinationPath "C:\" -Force
    
    # Add Flutter to PATH
    $flutterBinPath = "C:\flutter\bin"
    $currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
    
    if ($currentPath -notlike "*$flutterBinPath*") {
        [Environment]::SetEnvironmentVariable("PATH", "$currentPath;$flutterBinPath", "User")
        Write-Host "Flutter added to PATH. Please restart PowerShell." -ForegroundColor Green
    }
    
    Remove-Item $downloadPath -Force
} else {
    Write-Host "Flutter is already installed at: $($flutterPath.Source)" -ForegroundColor Green
}

# Check Android SDK
$androidSdkPath = "$env:LOCALAPPDATA\Android\Sdk"
if (-not (Test-Path $androidSdkPath)) {
    Write-Host "Android SDK not found. Please install Android Studio first." -ForegroundColor Red
    Write-Host "Download from: https://developer.android.com/studio" -ForegroundColor Yellow
    exit 1
} else {
    Write-Host "Android SDK found at: $androidSdkPath" -ForegroundColor Green
}

# Add Android tools to PATH
$androidToolsPath = "$androidSdkPath\platform-tools"
$androidCmdPath = "$androidSdkPath\tools"

$currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
if ($currentPath -notlike "*$androidToolsPath*") {
    [Environment]::SetEnvironmentVariable("PATH", "$currentPath;$androidToolsPath;$androidCmdPath", "User")
    Write-Host "Android tools added to PATH." -ForegroundColor Green
}

# Refresh environment variables
$env:PATH = [Environment]::GetEnvironmentVariable("PATH", "User") + ";" + [Environment]::GetEnvironmentVariable("PATH", "Machine")

# Run Flutter doctor
Write-Host "`nRunning Flutter doctor..." -ForegroundColor Cyan
flutter doctor

# Accept Android licenses
Write-Host "`nAccepting Android licenses..." -ForegroundColor Cyan
flutter doctor --android-licenses

# Navigate to project and get dependencies
Set-Location $PSScriptRoot
Write-Host "`nInstalling Flutter dependencies..." -ForegroundColor Cyan
flutter pub get

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "You can now run: .\build_apk.bat" -ForegroundColor Yellow
Write-Host "Or manually: flutter build apk --release" -ForegroundColor Yellow
