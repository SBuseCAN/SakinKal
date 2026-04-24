# Sakin Kal - FCM Backend Kurulum

## 1. Firebase Projesi
1. Firebase Console'da proje oluştur.
2. Cloud Messaging'i aktif et.
3. Android için google-services.json, iOS için GoogleService-Info.plist dosyalarını projeye ekle.

## 2. Cloud Functions Kurulumu
1. functions klasörüne gir: `cd functions`
2. Bağımlılıkları yükle: `npm install`
3. Deploy et: `npm run deploy`
4. Deploy sonrası endpoint URL'sini al.

## 3. Flutter Ortam Değişkeni
1. Kök dizinde `.env` oluştur (bkz: `.env.example`).
2. Aşağıdaki değeri ekle:

EMERGENCY_PUSH_ENDPOINT=https://<region>-<project-id>.cloudfunctions.net/emergencyPush

## 4. Acil Kişi Bildirimi
- Ayarlar ekranında Acil kişi FCM token alanına hedef cihaz tokenı girilir.
- Cevapsız check-in oluştuğunda uygulama backend endpoint'ine istek atar.
- Backend, hedef tokena FCM push gönderir.
