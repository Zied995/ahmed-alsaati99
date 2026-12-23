# تطبيق أحمد الساعاتي - محاسبة

تطبيق محاسبة متكامل وعصري لإدارة المعاملات المالية، الرواتب، والنسخ الاحتياطي السحابي.

## المميزات الرئيسية

### 💰 إدارة المعاملات المالية
- **الرصيد الإجمالي**: عرض فوري للرصيد بالدولار الأمريكي والدينار العراقي
- **الداخل (الإيرادات)**: تسجيل المبيعات، الخدمات، الاستثمارات، وغيرها
- **الخارج (المصروفات)**: تسجيل الإيجار، المشتريات، الصيانة، الفواتير، إلخ
- **الرواتب**: إدارة رواتب الموظفين مع بدلات واستقطاعات
- **التاريخ والوقت**: كل معاملة مسجلة بالتاريخ والوقت بدقة

### 🌍 دعم العملات المتعددة
- **الدولار الأمريكي (USD)**: مع دعم الكسور (سنتات)
- **الدينار العراقي (IQD)**: مع خيار إظهار/إخفاء الكسور
- تحويل تلقائي وعرض مزدوج للعملات

### 👥 إدارة الموظفين
- إضافة/تعديل/حذف الموظفين
- معلومات كاملة: الاسم، المنصب، الراتب، العملة، 연락처
- حالة نشط/غير نشط
- تاريخ التعيين

### 📊 التقارير والإحصائيات
- رسوم بيانية تفاعلية (يومياً/أسبوعياً/شهرياً/سنوياً)
- تفصيل حسب الفئات
- فلترة متقدمة بالفترة والعملة
- ملخصات سريعة للإيرادات والمصروفات والرواتب

### 💾 النسخ الاحتياطي والاستعادة
- **Google Drive**: نسخ احتياطي سحابي آمن ومزامنة
- **محلي**: حفظ ملفات JSON على الجهاز
- **تلقائي**: جدولة نسخ احتياطية دورية (كل 6/12/24/48 ساعة أو أسبوعياً)
- استعادة سهلة بنقرة واحدة

### 🎨 تصميم عصري وجميل
- واجهة عربية RTL كاملة
- ثيم فاتح/داكن/تلقائي
- رسوم متحركة سلسة
- بطاقات تفاعلية مع تدرجات لونية جميلة
- أيقونات Material Design 3

### ⚙️ الإعدادات المتقدمة
- تخصيص المظهر واللغة
- إعدادات العملة الافتراضية
- إدارة الإشعارات (صوت، اهتزاز)
- سياسات الخصوصية وشروط الاستخدام

## المتطلبات التقنية

- **Flutter 3.19+**
- **Dart 3.3+**
- **Android 5.0+ (API 21+)**
- **iOS 13.0+**

## التثبيت والتشغيل

### 1. استنساخ المستودع
```bash
git clone https://github.com/your-repo/ahmed_alsaati_accounting.git
cd ahmed_alsaati_accounting
```

### 2. تثبيت التبعيات
```bash
flutter pub get
```

### 3. إعداد iOS (للمستخدمين على macOS)
```bash
cd ios
pod install
cd ..
```

### 4. تشغيل التطبيق
```bash
# للتشغيل على جهاز متصل أو محاكي
flutter run

# لبناء نسخة إصدار
flutter build apk --release        # Android
flutter build ios --release        # iOS
```

## هيكل المشروع

```
lib/
├── main.dart                 # نقطة الدخول
├── models/                   # نماذج البيانات
│   ├── transaction.dart      # نموذج المعاملة
│   ├── employee.dart         # نموذج الموظف
│   ├── salary_sheet.dart     # نموذج منشيت الراتب
│   └── settings.dart         # نموذج الإعدادات والنسخ الاحتياطي
├── providers/                # إدارة الحالة (Provider)
│   ├── app_provider.dart     # مقدم التطبيق العام
│   ├── transaction_provider.dart  # مقدم المعاملات
│   ├── employee_provider.dart     # مقدم الموظفين
│   ├── salary_sheet_provider.dart # مقدم أوراق الرواتب
│   ├── settings_provider.dart     # مقدم الإعدادات
│   └── currency_provider.dart     # مقدم العملات
├── screens/                  # الشاشات
│   ├── splash_screen.dart    # شاشة البداية
│   ├── main_screen.dart      # الشاشة الرئيسية
│   ├── add_transaction_screen.dart    # إضافة/تعديل معاملة
│   ├── transaction_detail_screen.dart # تفاصيل معاملة
│   ├── reports_screen.dart   # التقارير والإحصائيات
│   ├── salary_sheet_screen.dart       # ورقة الرواتب (المناشيت)
│   ├── settings_screen.dart  # الإعدادات
│   ├── backup_screen.dart    # النسخ الاحتياطي
│   └── employees_screen.dart # إدارة الموظفين
├── widgets/                  # ويدجتس قابلة لإعادة الاستخدام
│   ├── balance_card.dart     # بطاقة الرصيد
│   ├── transaction_list_item.dart     # عنصر معاملة في القائمة
│   └── quick_action_button.dart       # زر إجراء سريع
├── services/                 # الخدمات
│   ├── database_service.dart # قاعدة البيانات المحلية (SQLite)
│   └── google_drive_backup_service.dart  # خدمة Google Drive
├── utils/                    # أدوات مساعدة
│   ├── constants.dart        # الثوابت
│   ├── app_theme.dart        # ثيم التطبيق
│   └── app_router.dart       # موجه المسارات
└── assets/                   # الأصول (خطوط، صور، أنيميشن)
```

## التكوين

### Google Drive API
1. أنشئ مشروع في [Google Cloud Console](https://console.cloud.google.com)
2. فعّل **Google Drive API**
3. أنشئ **OAuth 2.0 Client ID** لنوع iOS و Android
4. أضف `SHA-1` fingerprint للـ Android
5. حدّث `android/app/src/main/res/values/strings.xml` بـ `default_web_client_id`
6. حدّث `ios/Runner/Info.plist` بـ `CFBundleURLSchemes`

### Firebase (اختياري)
للإحصائيات وتقارير الأعطال:
1. أضف التطبيق لـ Firebase
2. حمّل `google-services.json` وضعه في `android/app/`
3. حمّل `GoogleService-Info.plist` وضعه في `ios/Runner/`

## المساهمة

نرحب بمساهماتكم! يرجى اتباع الخطوات التالية:

1. Fork المستودع
2. أنشئ فرع للميزة الجديدة (`git checkout -b feature/amazing-feature`)
3. Commit التغييرات (`git commit -m 'Add amazing feature'`)
4. Push للفرع (`git push origin feature/amazing-feature`)
5. افتح Pull Request

## الترخيص

هذا المشروع مرخص تحت رخصة MIT - راجع ملف [LICENSE](LICENSE) للتفاصيل.

## المطور

**زيد أياد** - جميع الحقوق محفوظة

---

**أحمد الساعاتي - محاسبة** | إدارة مالية ذكية بأسلوب عصري