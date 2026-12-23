# دليل بناء IPA على Codemagic - خطوة بخطوة

## المتطلبات المسبقة (جهزها أولاً):

### 1. حساب Apple Developer ($99/سنة)
- سجل في: https://developer.apple.com/programs/
- ادفع الرسوم السنوية

### 2. شهادات التوقيع (من Apple Developer Portal)
انتقل إلى: https://developer.apple.com/account/resources/certificates/list

**أنشئ Certificate:**
1. اضغط **+** → اختر **Apple Distribution** (للـ App Store)
2. اتبع التعليمات لإنشاء **CSR** من Keychain Access على ماك
   - أو: استخدم **Codemagic Certificate Generator** (أسهل)
3. حمّل الملف `.cer` وثبّته على ماك
4. صدّره كـ `.p12` مع **كلمة مرور قوية**
   - Keychain Access → My Certificates → كليك يمين → Export → .p12

**أنشئ Provisioning Profile:**
1. انتقل إلى: https://developer.apple.com/account/resources/profiles/list
2. اضغط **+** → **App Store** → اختر **App ID** (`com.ahmedalsaati.accounting`)
3. اختر الـ Certificate الذي أنشأته
4. اكتب اسماً (مثلاً: `AhmedAlsaati_AppStore`)
5. حمّل `.mobileprovision`

### 3. App Store Connect API Key (للنشر التلقائي)
1. في App Store Connect: **Users and Access** → **Keys** → **Generate API Key**
2. الصلاحيات: **Admin** أو **App Manager**
3. حمّل ملف `.p8` (لا يمكن تحميله مرة أخرى!)
4. سجّل: **Key ID** و **Issuer ID**

---

## على Codemagic (في التبويب المفتوح لديك):

### الخطوة 1: ربط المستودع
1. **Sign up with GitHub**
2. اختر مستودع `ahmed_alsaati_accounting`
3. اختر **Flutter App** → **iOS** → **Set up build**

### الخطوة 2: تكوين Code Signing
في القائمة الجانبية: **Code signing** → **iOS**

| الحقل | القيمة |
|--------|--------|
| **Code signing** | **Manual** |
| **Distribution Certificate** | ارفع ملف `.p12` + اكتب كلمة المرور |
| **Provisioning Profile** | ارفع ملف `.mobileprovision` |
| **Bundle identifier** | `com.ahmedalsaati.accounting` (تلقائي) |

### الخطوة 3: ربط App Store Connect
في القائمة الجانبية: **Publishing** → **App Store Connect**

1. اضغط **Add integration**
2. أدخل:
   - **Issuer ID** (من الخطوة 3 أعلاه)
   - **Key ID** (من الخطوة 3 أعلاه)
   - **Private Key** (محتوى ملف `.p8` - انسخ والصق)
3. احفظ → سيظهر **Integration ID** (استخدمه في `codemagic.yaml`)

### الخطوة 4: إضافة الأيقونات
**مهم جداً** - بدون أيقونات سيفشل البناء:

```bash
# محلياً على جهازك:
# 1. أنشئ صورة 1024x1024 (PNG) لشعار التطبيق
# 2. اذهب إلى: https://appicon.co
# 3. ارفع الصورة → حمّل iOS icons
# 4. فك الضغط واستبدل:
#    ios/Runner/Assets.xcassets/AppIcon.appiconset/
# 5. كوميت وادفع:
git add ios/Runner/Assets.xcassets/AppIcon.appiconset/
git commit -m "Add app icons"
git push
```

### الخطوة 5: تحديث `codemagic.yaml` بمفتاح App Store Connect
في الملف الذي أنشأته، غيّر:
```yaml
app_store_connect:
  auth: YOUR_INTEGRATION_ID_HERE  # ضع الـ Integration ID الحقيقي
```

### الخطوة 6: بدء البناء!
1. اضغط **Start new build** (أعلى اليمين)
2. اختر **ios-build** workflow
3. انتظر 10-20 دقيقة...
4. ستحصل على:
   - **IPA** في Artifacts
   - رفع تلقائي لـ **TestFlight** (إذا ضبطت النشر)

---

## استكشاف الأخطاء الشائعة:

| الخطأ | الحل |
|--------|-------|
| `No signing certificate found` | تأكد من رفع `.p12` و `.mobileprovision` بشكل صحيح |
| `Bundle ID mismatch` | تأكد من تطابق Bundle ID في: Xcode project، Provisioning Profile، App Store Connect |
| `Icon missing` | أضف الأيقونات في `AppIcon.appiconset` كما في الخطوة 4 |
| `Pod install failed` | تأكد من وجود `ios/Podfile` صحيح، جرّب `pod repo update` محلياً |
| `Flutter version not found` | في `codemagic.yaml` غيّر `flutter: stable` لإصدار محدد مثل `flutter: "3.24.0"` |

---

## أوامر مفيدة للاختبار محلياً (قبل الدفع):

```bash
# تنظيف
flutter clean
flutter pub get
cd ios && pod install && cd ..

# بناء بدون توقيع (للتأكد من عدم أخطاء الكود)
flutter build ios --release --no-codesign

# إذا نجح → الكود جاهز للبناء على Codemagic
```

---

## 📞 دعم إضافي:

- **Codemagic Docs**: https://docs.codemagic.io (الصفحة التي تفتحها)
- **Codemagic Community**: https://community.codemagic.io
- **Flutter iOS Build Issues**: https://docs.flutter.dev/platform-integration/ios/build

---

## ✅ ملخص ما يجب عليك فعله الآن:

1. [ ] **حساب Apple Developer** نشط
2. [ ] **Certificate (.p12)** + **Provisioning Profile (.mobileprovision)**
3. [ ] **App Store Connect API Key** (.p8 + Key ID + Issuer ID)
4. [ ] **أيقونة 1024x1024** → توليد باقي الأحجام → وضع في `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
5. [ ] **كود على GitHub** (مع `codemagic.yaml` و الأيقونات)
6. [ ] **إعداد Code Signing** على Codemagic
7. [ ] **ربط App Store Connect** على Codemagic
8. [ ] **Start Build** → انتظر IPA! 🎉

---

**هل تريد أن أساعدك في أي خطوة محددة؟** مثل:
- إنشاء CSR للحصول على Certificate؟
- استخدام أداة لتوليد الأيقونات؟
- مراجعة `codemagic.yaml` بعد إضافة Integration ID؟