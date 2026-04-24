# Sakin Kal

Sarya Buse CAN

Anksiyete ve panik atak aninda, ekrana bakmadan haptic ritim ile nefes egzersizi sunan mobil kriz yardimcisi.

![Flutter](https://img.shields.io/badge/Flutter-3.24-blue)
![a11y](https://img.shields.io/badge/a11y-WCAG_AA-green)
![License](https://img.shields.io/badge/license-MIT-yellow)

## Demo
- Demo GIF: docs/demo.gif (eklenecek)

## Neden Bu Uygulama?
Panik atak ani hizli ve yogun oldugu icin kullanici uzun menulerde gezinemiyor. Sakin Kal, telefonun sensor ve haptic yeteneklerini kullanarak minimum UI ile anlik destek sunar. Hedef, kriz aninda ilk 30 saniyede kullanicinin nefes ritmini yeniden duzenlemesine yardim etmektir.

## Ozellikler
- Shake algilama ile panik ekranina hizli gecis
- 4-7-8 haptic nefes ritmi (ekrana bakmadan takip)
- Yuksek kontrastli panik ekrani
- Erisilebilir dokunma alanlari ve semantics etiketleri
- Guvenli alan tanimlama ve konuma gore dinamik hassasiyet
- Gunluk 3 zamanli mood check-in bildirimi
- Cevapsiz check-in icin acil takip bildirimi
- Kriz gecmisi + titreme trend grafigi
- Biometrik kilit (Face ID / Parmak izi)
- Offline sync kuyrugu

## Hafta Icerikleri Kanit Tablosu
| Hafta | Konu | Projedeki Yeri | Dosya |
|------|------|----------------|-------|
| 2 | Widget / StatefulWidget | Ana ekran ve panik akisi | lib/screens/home_screen.dart |
| 3 | Layout / Erisilebilirlik | Semantics + 48dp butonlar | lib/screens/home_screen.dart |
| 4 | Navigasyon | Ana ekran -> panik ekrani | lib/main.dart |
| 8 | Offline-first | Senkron kuyrugu aktif | lib/services/sync_queue.dart |
| 9 | sensors_plus | Shake detection | lib/screens/home_screen.dart |
| 9 | HapticFeedback | 4-7-8 titreim dongusu | lib/screens/panic_screen.dart |
| 9 | geolocator | Guvenli alan hassasiyeti | lib/providers/location_provider.dart |
| 9 | local notifications + workmanager | Mood check-in zamanlama | lib/services/notification_service.dart |
| 9 | local_auth | Biometrik giris | lib/main.dart |

## Kurulum
1. flutter pub get
2. flutter run
3. `.env.example` dosyasini `.env` olarak kopyala ve `EMERGENCY_PUSH_ENDPOINT` degerini doldur

## Notlar
- Cevapsiz check-in acil akisi uygulama ici yerel bildirim ile tamamlandi.
- Gercek cihazlar arasi kisiye push (FCM) Cloud Functions backend ile tamamlandi.
- Kurulum adimlari: [docs/backend-fcm-setup.md](docs/backend-fcm-setup.md)
- Erişilebilirlik test raporu: [docs/a11y-test-report.md](docs/a11y-test-report.md)

## Test Edilen Cihazlar
- Ilk surum emulatore gore gelistirildi
- Gercek cihaz testleri eklenecek (Android + iOS)

## Kullanici Testi Notlari
Kisa ozetler icin: [docs/user-research.md](docs/user-research.md)

## PRD
Tam urun belgesi: [PRD.md](PRD.md)

## Proje Yapisı
- lib/main.dart: Uygulama giris noktasi ve route tanimi
- lib/screens/home_screen.dart: Shake dinleme ve manuel panik tetikleme
- lib/screens/panic_screen.dart: Haptic destekli 4-7-8 ritmi
- lib/screens/settings_screen.dart: Guvenli alan, acil kisi, biometrik ayarlar
- lib/screens/history_screen.dart: Kriz/mood gecmisi ve trend grafik
- lib/services/: Shake, geofence, bildirim, sync, biometrik servisleri

## Lisans
MIT
