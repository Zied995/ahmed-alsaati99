# أيقونات التطبيق - متطلبات iOS

## مطلوب للبناء على Codemagic/App Store:

### 1. أيقونة التطبيق (App Icon) - 1024x1024 px
- **المسار**: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- **الملفات المطلوبة** (يولدها Xcode تلقائياً من 1024x1024):

| الحجم | الاستخدام |
|--------|-----------|
| 1024x1024 | App Store |
| 180x180 | iPhone App Icon (iOS 13+) |
| 167x167 | iPad Pro App Icon |
| 152x152 | iPad App Icon |
| 120x120 | iPhone App Icon (iOS 11-12) |
| 87x87 | Settings Icon (iPhone) |
| 80x80 | Spotlight/Notification (iPad) |
| 76x76 | iPad App Icon (legacy) |
| 60x60 | iPhone App Icon (legacy) |
| 58x58 | Settings Icon (legacy) |
| 40x40 | Spotlight/Notification (legacy) |
| 29x29 | Settings Icon (small) |
| 20x20 | Notification Icon |

### 2. شاشة البداية (Launch Screen)
- **الملف**: `ios/Runner/LaunchScreen.storyboard`
- **الصور المطلوبة**:
  - `LaunchImage@2x.png` - 1242x2688 (iPhone XS Max)
  - `LaunchImage@3x.png` - 1242x2688 (iPhone 12/13/14 Pro Max)
  - أو استخدم storyboard مع صورة متجهة (مفضل)

---

## 🎨 إنشاء الأيقونات بسرعة:

### خيار أ: موقع ويب (أسهل)
1. اذهب إلى: **appicon.co** أو **makeappicon.com**
2. ارفع صورة **1024x1024** (شعار التطبيق)
3. حمّل الملف المضغوط
4. فك الضغط واستبدل محتويات `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

### خيار ب: Flutter Launcher Icons (تلقائي)
```bash
# أضف في pubspec.yaml تحت flutter_launcher_icons:
flutter_launcher_icons:
  android: "launcher_icon"
  ios: true
  image_path: "assets/icon/app_icon.png"  # صورة 1024x1024
  min_sdk_android: 21
```
ثم شغل:
```bash
flutter pub get
flutter pub run flutter_launcher_icons:main
```

### خيار ج: Xcode (على ماك)
1. افتح `ios/Runner.xcworkspace`
2. اختر **Runner** → **Assets.xcassets** → **AppIcon**
3. اسحب صورة 1024x1024 لمربع **App Store** → سيولد الباقي تلقائياً

---

## 📐 مواصفات التصميم المقترحة لـ "أحمد الساعاتي":

### الألوان (من ثيم التطبيق):
- **الأزرق الأساسي**: `#1E3A8A` (Primary)
- **الأزرق الفاتح**: `#3B82F6` (Secondary)
- **الأبيض**: `#FFFFFF`

### عناصر الشعار:
- أيقونة محفظة/ميزان: `account_balance_wallet_rounded`
- نص "أحمد الساعاتي" أو اختصار "أح"
- خلفية متدرجة: `linear-gradient(135deg, #1E3A8A 0%, #3B82F6 100%)`

### أدوات تصميم مجانية:
- **Figma** (مجاني، أونلاين) - figma.com
- **Canva** - canva.com
- **Adobe Express** - express.adobe.com
- **Icon Kitchen** (أندرويد/آي أو إس) - icon.kitchen

---

## ✅ قائمة تحقق قبل البناء:

- [ ] صورة 1024x1024 PNG (بدون شفافية للـ App Store)
- [ ] استبدال محتويات `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- [ ] التأكد من وجود `Contents.json` صحيح
- [ ] اختبار: `flutter build ios --release --no-codesign` ينجح محلياً