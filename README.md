# UPI QR Scanner

A Flutter application to scan UPI QR codes offline. Works on Android and Windows.

## 🚀 Features
- 📷 **Offline QR Scanning** - No internet required
- 🔄 **All UPI Formats** - Supports UPI deep links and VPA codes
- 📋 **Copy to Clipboard** - One-tap copy UPI ID
- 🎨 **Clean UI** - Modern, pastel theme
- ⚡ **Fast** - Quickly scans QR codes

## 📱 Platforms
- Android (APK)
- Windows (EXE)

## 🛠️ How to Build

### Automatic (GitHub Actions)
Push to `main` branch → APK automatically built in GitHub Actions

### Manual
```bash
flutter pub get
flutter build apk --release
