# پیام‌رسان کیهان (KEYHAN Messenger)
**شعار:** ارتباطی فراتر از فاصله‌ها

یک پیام‌رسان واقعی، امن و تمام‌عیار با **Flutter & Dart** برای **Android** و **iOS** همراه با رمزنگاری سرتاسری (**X25519 + HKDF-SHA256 + AES-GCM-256**)، تماس صوتی و تصویری **WebRTC**، استوری ۲۴ ساعته، گروه‌ها، حالت شب/روز و پشتیبانی کامل از فارسی (RTL) و انگلیسی (LTR).

RUN npm install --include=dev --no-audit --no-fund
## ۱. نصب Flutter
1. به سایت رسمی [flutter.dev](https://docs.flutter.dev/get-started/install) بروید و Flutter SDK (نسخه 3.24 به بالا) را متناسب با سیستم‌عامل خود (Windows / macOS / Linux) دانلود کنید.
2. فایل فشرده Flutter را در مسیری بدون فاصله استخراج کنید (مثلاً `C:\src\flutter`).
3. مسیر `flutter\bin` را به متغیر محیطی `PATH` اضافه کنید.
4. در ترمینال دستور زیر را اجرا کنید تا نصب بررسی شود:
   ```bash
   flutter doctor
   ```

---

## ۲. نصب Android Studio
1. [Android Studio](https://developer.android.com/studio) را دانلود و نصب کنید.
2. پس از اجرا، از بخش **SDK Manager** موارد زیر را نصب کنید:
   - Android SDK Platform (API 35)
   - Android SDK Build-Tools
   - Android SDK Command-line Tools
3. از بخش **Plugins** افزونه‌های `Flutter` و `Dart` را نصب کنید.
4. در ترمینال لایسنس‌های اندروید را تأیید کنید:
   ```bash
   flutter doctor --android-licenses
   ```

---

## ۳. استخراج فایل ZIP
1. فایل `KEYHAN_MESSENGER_COMPLETE.zip` را دانلود کنید.
2. آن را در یک مسیر بدون حروف فارسی یا فاصله استخراج کنید (مثلاً `C:\Projects\keyhan_messenger`).

---

## ۴. باز کردن پروژه
1. نرم‌افزار **Android Studio** را باز کنید.
2. گزینه **Open** را بزنید و پوشه استخراج‌شده `keyhan_messenger` را انتخاب کنید.
3. صبر کنید تا اندیکس اولیه پروژه توسط Android Studio کامل شود.

---

## ۵. نصب وابستگی‌ها
در ترمینال داخل Android Studio دستور زیر را اجرا کنید:
```bash
flutter pub get
```
در صورت نیاز به بازسازی کدهای iOS روی macOS:
```bash
cd ios && pod install && cd ..
```

---

## ۶. اتصال Firebase (بسیار مهم)
این پروژه به پروژه Firebase زیر متصل شده است:
- **Project ID:** `gen-lang-client-0273493785`
- **Firestore Database ID:** `ai-studio-a99245a3-0d19-4be8-b88c-d2bd02f38e0e`
- **Android Package Name:** `com.keyhan.messenger`
- **iOS Bundle ID:** `com.keyhan.messenger`

برای دریافت فایل‌های بومی Firebase و قرار دادن آن‌ها در پروژه:
1. وارد [Firebase Console](https://console.firebase.google.com/) شوید و پروژه `gen-lang-client-0273493785` را باز کنید.
2. روی آیکون **Add app -> Android** کلیک کنید و Package Name را دقیقاً `com.keyhan.messenger` وارد کنید.
3. فایل **`google-services.json`** را دانلود کرده و دقیقاً در مسیر زیر قرار دهید:
   ```
   android/app/google-services.json
   ```
4. (اختیاری برای iOS): یک اپلیکیشن iOS با Bundle ID برابر `com.keyhan.messenger` بسازید و فایل `GoogleService-Info.plist` را در مسیر `ios/Runner/GoogleService-Info.plist` قرار دهید.
5. قوانین امنیتی و ایندکس‌ها و Cloud Functions را با Firebase CLI مستقر کنید:
   ```bash
   npm install -g firebase-tools
   firebase login
   firebase use gen-lang-client-0273493785
   firebase deploy --only firestore:rules,firestore:indexes,storage,functions
   ```

---

## ۷. تنظیم احراز هویت شماره تلفن (Phone OTP)
برای اینکه ثبت‌نام و ورود واقعی با پیامک (OTP) روی گوشی کار کند:
1. در Firebase Console وارد بخش **Authentication -> Sign-in method** شوید.
2. گزینه **Phone** را فعال (Enable) کنید.
3. کلیدهای **SHA-1** و **SHA-256** سیستم خود را با دستور زیر بگیرید و در **Project Settings -> Your apps -> Android** ثبت کنید:
   ```bash
   cd android
   ./gradlew signingReport
   ```
4. برای تست سریع بدون مصرف سهمیه پیامک، می‌توانید شماره‌های تست را در بخش *Phone numbers for testing* در Firebase Console تعریف کنید.

---

## ۸. تنظیم تماس صوتی و تصویری (WebRTC + STUN/TURN)
تماس‌های صوتی و تصویری کیهان از `flutter_webrtc` و Signaling روی Firestore استفاده می‌کنند.
- سرورهای STUN گوگل به‌صورت پیش‌فرض در `lib/core/config/webrtc_config.dart` تنظیم شده‌اند.
- برای برقراری تماس پایدار پشت اینترنت همراه (NAT سخت‌گیرانه)، یک سرور TURN (مانند Coturn یا Metered) تهیه کرده و هنگام اجرا یا بیلد به‌صورت امن با `--dart-define` ارسال کنید:
  ```bash
  flutter run \
    --dart-define=KEYHAN_TURN_URL=turn:your-turn-domain.com:3478 \
    --dart-define=KEYHAN_TURN_USER=your_user \
    --dart-define=KEYHAN_TURN_PASS=your_password
  ```

---

## ۹. اجرای برنامه
1. یک گوشی اندروید را با کابل USB و فعال‌سازی **USB Debugging** متصل کنید (یا یک Android Emulator بسازید).
2. دستور اجرا را بزنید:
   ```bash
   flutter run
   ```

---

## ۱۰. ساخت APK نهایی
برای تولید فایل نصبی اندروید (APK):
```bash
flutter build apk --release
```
یا برای دریافت نسخه سبک‌تر تفکیک‌شده بر اساس پردازنده:
```bash
flutter build apk --split-per-abi
```
فایل نهایی APK در مسیر زیر ساخته می‌شود:
`build/app/outputs/flutter-apk/app-release.apk`
