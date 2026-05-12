# 🚀 دليل بناء APK مجاني باستخدام GitHub Actions

## 🎯 نظرة عامة
GitHub Actions مجاني تماماً للمشاريع العامة وسيقوم ببناء APK تلقائياً دون الحاجة لتثبيت Flutter على جهازك.

## 📋 المتطلبات
- حساب GitHub (مجاني)
- اتصال بالإنترنت
- المشروع جاهز (تم إنشاؤه بالفعل)

## 🛠️ الخطوات

### الخطوة 1: إنشاء Repository على GitHub

1. افتح https://github.com
2. سجل الدخول (أو أنشئ حساب جديد مجاني)
3. اضغط على "+" في الزاوية العلوية اليمنى
4. اختر "New repository"
5. املأ المعلومات:
   - **Repository name**: `engine-x-dark-zero`
   - **Description**: `2D Game Engine with Python/Kotlin/Dart`
   - **Public**: اختر ✅ Public (مجاني للبناء)
   - **Initialize repository**: ✅ Add a README file
6. اضغط "Create repository"

### الخطوة 2: رفع المشروع إلى GitHub

#### الطريقة A: باستخدام Git (موصى به)

افتح CMD في مجلد المشروع:
```bash
cd "a:\زياد\zed\Engine_X_Dark_Zero"
git init
git add .
git commit -m "Initial commit - Engine X Dark Zero Game Engine"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/engine-x-dark-zero.git
git push -u origin main
```

**استبدل YOUR_USERNAME باسم المستخدم الخاص بك على GitHub**

#### الطريقة B: رفع يدوياً

1. في صفحة GitHub repository الجديد
2. اضغط "uploading an existing file"
3. اسحب وأفلت جميع ملفات المشروع
4. اضغط "Commit changes"

### الخطوة 3: تفعيل GitHub Actions

1. بعد رفع الملفات، اذهب إلى GitHub repository
2. اضغط على تبويب "Actions"
3. GitHub سيكتشف ملف `.github/workflows/build-apk.yml` تلقائياً
4. اضغط "I understand my workflows, go ahead and enable them"

### الخطوة 4: تشغيل البناء

#### تلقائياً:
- البناء سيعمل تلقائياً عند دفع الكود إلى GitHub

#### يدوياً:
1. اذهب إلى تبويب "Actions"
2. اختر workflow "Build APK"
3. اضغط "Run workflow"
4. اضغط "Run workflow" للتأكيد

### الخطوة 5: تحميل APK

1. انتظر اكتمال البناء (5-10 دقائق)
2. اذهب إلى تبويب "Actions"
3. انقر على أحدث build
4. في الأسفل، ستجد قسم "Artifacts"
5. حمّل:
   - `app-release-apk` - للإصدار النهائي
   - `app-debug-apk` - للتجربة

## 📱 تثبيت APK على جهازك

1. حمّل ملف APK من GitHub
2. انسخ الملف إلى جهاز أندرويد
3. افتح الملف من مدير الملفات
4. اضغط "Install"
5. قد تحتاج السماح بتثبيت من مصادر غير معروفة

## 🔧 إعدادات إضافية

### بناء عند كل push (مفعل بالفعل)
الـ workflow سيعمل تلقائياً عند كل دفع للكود.

### بناء يدوي فقط
عدّل ملف `.github/workflows/build-apk.yml` وأزل السطر:
```yaml
on:
  push:
    branches: [ main, master ]
```

### تخصيص إصدار Flutter
عدّل في ملف workflow:
```yaml
flutter-version: '3.16.0'  # غيّر للإصدار المطلوب
```

## 📊 مراقبة البناء

### في GitHub:
- تبويب "Actions" يعرض جميع عمليات البناء
- الأخضر ✅ = نجح
- الأحمر ❌ = فشل

### في حالة الفشل:
1. انقر على build الفاشل
2. انقر على الخطوة الفاشلة لرؤية التفاصيل
3. اقرأ رسالة الخطأ وحاول إصلاحها

## 💡 نصائح مهمة

1. **استخدم Public repository** - مجاني للبناء
2. **لا تضع مفاتيح سرية** في الكود
3. **البناء الأول قد يستغرق وقتاً أطول** (10-15 دقيقة)
4. **البناء اللاحق أسرع** (5-8 دقائق)
5. **APK محفوظ لمدة 30 يوماً** في GitHub

## 🎯 ميزات هذه الطريقة

✅ مجاني تماماً
✅ لا يحتاج مساحة محلية
✅ بناء أونلاين
✅ بناء آلي عند كل push
✅ يمكن التحميل من أي مكان
✅ تاريخ البناء محفوظ

## 🆚 مقارنة مع الطرق الأخرى

| الطريقة | التكلفة | المساحة المطلوبة | السرعة |
|--------|---------|------------------|---------|
| GitHub Actions | مجاني | 0 MB | 5-10 دقائق |
| البناء المحلي | مجاني | 10+ GB | 5-10 دقائق |
| Codemagic | مدفوع | 0 MB | 5-10 دقائق |

## 🚀 بعد أول بناء ناجح

1. حمّل APK من GitHub
2. اختبر على جهازك
3. إذا كانت هناك مشاكل، عدّل الكود
4. ادفع التغييرات إلى GitHub
5. سيتم بناء APK جديد تلقائياً

## 📞 المساعدة

### إذا فشل البناء:
1. انقر على build الفاشل
2. اقرأ رسالة الخطأ
3. عدّل الكود لإصلاح المشكلة
4. ادفع التغييرات
5. سيتم إعادة البناء تلقائياً

### إذا لم يعمل workflow:
1. تأكد أن الملف في المسار الصحيح:
   `.github/workflows/build-apk.yml`
2. تأكد أن repository public
3. تأكد أن Actions مفعّل

---

## 🎉 تهانينا!

بعد اتباع هذه الخطوات، ستحصل على APK مجاني دون الحاجة لتثبيت Flutter على جهازك!
