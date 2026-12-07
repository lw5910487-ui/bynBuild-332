# نظام شؤون الطلاب – المعهد المهني الصناعي جول مسحة

مشروع Flutter لإدارة شؤون الطلاب والحضور والتقارير.

## التشغيل محلياً

1. ثبّت Flutter stable (المشروع مضبوط على Flutter 3.27.2 في GitHub Actions) وAndroid SDK.
2. نفّذ `flutter pub get`.
3. نفّذ `flutter run` لتشغيل التطبيق.
4. لإنشاء APK: `flutter build apk --release`.

## البناء عبر GitHub Actions

ارفع المشروع إلى مستودع GitHub، ثم شغّل workflow المسمى **Build Student Affairs APK** من تبويب Actions أو ادفع commit جديداً. سيُنفّذ تنسيق Dart والتحليل والاختبارات ثم يبني APK إصدار Release ويرفعه كـ Artifact باسم `student-affairs-release-apk`.

## حفظ التقارير

تُنشأ التقارير بصيغة PDF داخل مساحة التطبيق. استخدم زر **حفظ / تحميل PDF** لاختيار مكان الحفظ. إذا لم يوفر إصدار أندرويد نافذة اختيار الملف، تُفتح نافذة المشاركة لاختيار تطبيق الملفات أو Drive لحفظ نسخة على الجهاز. ويمكن استخدام زر المشاركة لإرسال التقرير.

## بيانات المشروع

- نقطة الدخول: `lib/main.dart`.
- قاعدة البيانات: `lib/db/database_helper.dart`.
- الصلاحيات وحالة الجلسة والألوان: `lib/state/app_state.dart`.
- التقارير: `lib/pdf/report_pdf.dart` و`lib/screens/reports_screen.dart`.
- شاشة المطور: `lib/screens/developer_screen.dart`.

لا يحتوي المشروع على مفاتيح توقيع أو مفاتيح API خارجية.
