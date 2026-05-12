# 📱 بناء تطبيق APK لـ Engine X (Dark Zero)

## المتطلبات الأساسية

### 1. تثبيت Flutter SDK
```bash
# تحميل Flutter من الموقع الرسمي
# https://flutter.dev/docs/get-started/install/windows

# بعد التثبيت، أضف Flutter إلى PATH
# مثال: C:\flutter\bin
```

### 2. تثبيت Android Studio
```bash
# تحميل Android Studio
# https://developer.android.com/studio

# تثبيت المكونات الإضافية:
# - Android SDK
# - Android SDK Platform-Tools
# - Android SDK Build-Tools
# - Flutter Plugin
# - Dart Plugin
```

### 3. إعداد متغيرات البيئة
```bash
# في Windows:
# إضافة المسارات التالية إلى PATH:
# C:\flutter\bin
# C:\Users\%USERNAME%\AppData\Local\Android\Sdk\platform-tools
# C:\Users\%USERNAME%\AppData\Local\Android\Sdk\tools
```

## خطوات بناء APK

### الخطوة 1: التحقق من البيئة
```bash
# في مجلد المشروع
cd "a:\زياد\zed\Engine_X_Dark_Zero"

# التحقق من Flutter
flutter doctor

# يجب أن تظهر جميع العناصر ✓
```

### الخطوة 2: تثبيت الاعتماديات
```bash
# تثبيت حزم Flutter
flutter pub get

# تحديث Android dependencies
cd android
./gradlew build
cd ..
```

### الخطوة 3: إنشاء مفتاح التوقيع (للإصدار النهائي)
```bash
# إنشاء keystore
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# نسخ مفتاح التوقيع إلى مجلد android/app
cp ~/upload-keystore.jks android/app/
```

### الخطوة 4: إعداد التوقيع
```bash
# إنشاء ملف key.properties
echo "storePassword=your_password" > android/key.properties
echo "keyPassword=your_password" >> android/key.properties
echo "keyAlias=upload" >> android/key.properties
echo "storeFile=../app/upload-keystore.jks" >> android/key.properties
```

### الخطوة 5: بناء APK
```bash
# بناء APK للإصدار النهائي
flutter build apk --release

# أو بناء APK للتجربة
flutter build apk --debug
```

## ملفات الإعداد المطلوبة

### 1. android/key.properties
```properties
storePassword=your_password
keyPassword=your_password
keyAlias=upload
storeFile=../app/upload-keystore.jks
```

### 2. android/app/build.gradle (معدل)
```gradle
// ... في قسم android
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    // ... إعدادات أخرى
    
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}
```

## مكان ملف APK النهائي

بعد بناء التطبيق بنجاح، ستجد ملف APK في:
```
build/app/outputs/flutter-apk/app-release.apk
```

## تثبيت APK على الجهاز

### الطريقة 1: عبر ADB
```bash
# تفعيل USB Debugging على الجهاز
# تثبيت APK
adb install build/app/outputs/flutter-apk/app-release.apk
```

### الطريقة 2: نسخ مباشر
```bash
# نسخ ملف APK إلى الجهاز
# تثبيت عبر مدير الملفات أو الإعدادات
```

## استكشاف الأخطاء

### مشكلة شائعة: Flutter not found
```bash
# الحل: إضافة Flutter إلى PATH
# في PowerShell:
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\flutter\bin", "User")
```

### مشكلة شائعة: Android license not accepted
```bash
# قبول تراخيص Android
flutter doctor --android-licenses
```

### مشكلة شائحة: Gradle build failed
```bash
# تنظيف وإعادة بناء
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

## مواصفات التطبيق

- **اسم التطبيق**: Engine X Dark Zero
- **الحزمة**: com.enginex.darkzero
- **الإصدار**: 1.0.0
- **مستوى API الأدنى**: 21 (Android 5.0)
- **مستوى API المستهدف**: 34 (Android 14)
- **البنية**: arm64-v8a, armeabi-v7a

## ملاحظات هامة

1. **Python Engine**: يجب أن يكون Python مثبتاً على الجهاز لتشغيل محرك اللعبة
2. **الصلاحيات**: التطبيق يحتاج إلى صلاحيات الإنترنت والشبكة
3. **الأداء**: التطبيق مُحسّن للأجهزة الحديثة مع معالج 64-bit
4. **الحجم**: حجم التطبيق حوالي 50-100 MB بعد البناء

## دعم الأجهزة

- **موصى به**: Android 8.0+ مع 4GB RAM+
- **أدنى**: Android 5.0 مع 2GB RAM
- **المعمارية**: ARM64 و ARMv7

---

بعد اتباع هذه الخطوات، ستحصل على ملف APK جاهز للتثبيت على أي جهاز أندرويد!
