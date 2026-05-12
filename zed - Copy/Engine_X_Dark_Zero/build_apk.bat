@echo off
echo ========================================
echo Building Engine X (Dark Zero) APK
echo ========================================

REM Check if Flutter is installed
where flutter >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Flutter not found in PATH
    echo Please install Flutter SDK and add it to PATH
    echo Download from: https://flutter.dev/docs/get-started/install/windows
    pause
    exit /b 1
)

echo Flutter found: 
flutter --version

REM Navigate to project directory
cd /d "%~dp0"

REM Check if we're in the right directory
if not exist "pubspec.yaml" (
    echo ERROR: Not in Flutter project directory
    echo Please run this script from the Engine_X_Dark_Zero folder
    pause
    exit /b 1
)

echo.
echo Step 1: Getting dependencies...
flutter pub get

echo.
echo Step 2: Checking Android setup...
flutter doctor --android-licenses

echo.
echo Step 3: Building APK...
echo This may take several minutes...

REM Build release APK
flutter build apk --release

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo BUILD SUCCESSFUL!
    echo ========================================
    echo APK Location: build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo To install on device:
    echo adb install build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo Or copy the APK file to your device and install manually
) else (
    echo.
    echo ========================================
    echo BUILD FAILED!
    echo ========================================
    echo Please check the error messages above
    echo Common fixes:
    echo 1. Run "flutter doctor" and fix any issues
    echo 2. Make sure Android Studio and SDK are installed
    echo 3. Accept Android licenses: flutter doctor --android-licenses
    echo 4. Clean and rebuild: flutter clean && flutter pub get
)

echo.
pause
