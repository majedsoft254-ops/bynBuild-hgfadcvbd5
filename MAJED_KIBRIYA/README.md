# MAJED KIBRIYA

تطبيق Android عربي للعبارات والحكم والغيرة، بتصميم أسود وذهبي. المطور: ماجد برهوت.

## محتويات المشروع
- `lib/main.dart`: كود التطبيق.
- `assets/background.png`: خلفية التطبيق (PNG حقيقي).
- `assets/app_icon.png`: أيقونة التطبيق.
- `.github/workflows/build-apk.yml`: بناء APK تلقائياً عبر GitHub Actions.

## طريقة رفع المشروع إلى GitHub من الهاتف
1. فك ضغط ملف المشروع على هاتفك.
2. افتح مستودع GitHub جديداً.
3. ارفع **محتويات المجلد** إلى جذر المستودع، وليس ملف ZIP نفسه.
4. تأكد أن مجلد `.github/workflows` مرفوع مع الملفات. إذا لم يظهر في منتقي الملفات، فعّل إظهار الملفات المخفية أو ارفع مجلد workflow من GitHub عبر المتصفح.
5. ارفع الملفات إلى الفرع `main`.

## بناء APK تلقائياً
- افتح تبويب **Actions** في مستودع GitHub.
- اختر **Build MAJED KIBRIYA APK** ثم **Run workflow**، أو انتظر انتهاء البناء الذي يبدأ بعد رفع الملفات إلى `main`.
- عند نجاح المهمة، افتح نتيجة التشغيل ثم قسم **Artifacts** ونزّل `MAJED-KIBRIYA-APK`.
- فك ضغط ملف Artifact وستجد `app-release.apk`.

سير العمل ينشئ ملفات Android/Gradle على خادم GitHub باستخدام Flutter، ثم يجلب الحزم وينشئ أيقونة التطبيق ويبني APK إصداراً.

## البناء محلياً (اختياري)
يتطلب Flutter SDK وAndroid SDK:
```bash
flutter create --platforms=android --org com.majedbarhout --project-name majed_kibriya .
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release
```

## ملاحظات
- يجب رفع مجلد `.github` مع المشروع حتى يعمل البناء التلقائي.
- لا ترفع مفاتيح توقيع خاصة أو كلمات مرور إلى GitHub.
- أيقونة الدعم تفتح واتساب بالرقم المخصص داخلياً دون عرضه في واجهة التطبيق. تيليجرام يحاول فتح الحساب بالرقم، وقد تمنع إعدادات خصوصية تيليجرام العثور عليه.
- هذا المستودع يحتوي على مصدر التطبيق وإعداد البناء التلقائي؛ ملف APK ينتج بعد تشغيل GitHub Actions بنجاح.

## إصلاح بناء Flutter 3.50.4
تم استبدال `SwitchListTile.secondary(...)` غير المدعوم بالمنشئ `SwitchListTile(...)` مع الخاصية `secondary:`. هذا يعالج خطأ Dart الظاهر في سجل GitHub Actions عند السطر 228 من `lib/main.dart`.

لإعادة البناء بعد رفع الملفات:
1. ارفع محتويات هذا المجلد إلى جذر المستودع في GitHub مع مجلد `.github`.
2. افتح Actions وأعد تشغيل Build MAJED KIBRIYA APK.
