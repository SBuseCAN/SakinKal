# Sakin Kal - Product Requirements Document

## 1. Problem Tanimi
- Hedef Kullanici: Anksiyete bozuklugu ve panik atak yasayan bireyler (ozellikle 18-35 yas arasi akilli telefon kullanicilari)
- Problem:
  - Panik atak ani cok hizli ve yogun oldugu icin kullanici klasik uygulama akisini takip edemiyor.
  - Mevcut meditasyon uygulamalari panik anina degil, sakin ortam kullanimina odakli.
  - Cihaz sensorlerini kullanip ekrana bakmadan yonlendiren uygulama sayisi cok az.
- Kanit:
  - 3 gorusme ozeti [docs/user-research.md](docs/user-research.md)
  - Rakip uygulama incelemesi (Calm, Breathwrk, Rootd)

## 2. Cozum Onerisi
- Mobilin rolu neden kritik:
  - Ivmeolcer ile panik modunu otomatik tetikleme
  - Haptic feedback ile 4-7-8 nefes ritmi rehberligi
  - Bildirim ile mood check-in ve takip
  - Geofence ile hassasiyet ayarinin konuma gore degismesi
- Deger onermesi:
  - Panik aninda ekrana bakman gerekmeden, telefonun titresimi ile nefes ritmini takip et.
- Benzersizlik:
  - Sensor + haptic + geofence + offline kombinasyonu
  - UI'yi minimuma indirerek kriz anina uygun akis

## 3. Rakip Analizi
| Rakip | Eksigi | Bizim farkimiz |
|-------|--------|----------------|
| Calm / Headspace | Panik anina uygun hizli kriz modu yok | Otomatik tetik + sifir-UI yaklasim |
| Breathwrk | Yalnizca nefes odakli, sensor/geofence yok | Sensor temelli panik modu |
| Rootd | Turkce odagi sinirli, akis karmasik | Turkce ve sade kriz akisi |

## 4. Kullanici Hikayeleri (User Stories)
- US-01: Kullanici olarak telefonu sert sekilde hareket ettirdigimde panik modu otomatik acilsin.
- US-02: Panik aninda ekrana bakmadan haptic ritimle nefes egzersizi yapmak istiyorum.
- US-03: Guvenli alan disinda oldugumda uygulama daha hassas calissin.
- US-04: Gunde 3 kez mood check-in bildirimi alarak duzenli takip yapmak istiyorum.
- US-05: Internet olmasa da temel panik modu ve nefes ritmi calissin.

## 5. MVP Kapsami (Bu Hafta)
- [x] Flutter proje kurulumu
- [x] Ana ekran + panik ekrani
- [x] Ivmeolcer ile shake algilama (servis tabanli)
- [x] 4-7-8 haptic nefes ritmi
- [x] Geofence benzeri dinamik hassasiyet (safe zone + geolocator)
- [x] Zamanlanmis mood check-in bildirimi (gunluk 3 slot + WorkManager)
- [x] Yerel veri kaydi ve gecmis listesi + trend grafik
- [x] Offline sync kuyrugu
- [x] Biometrik giris (local_auth)
- [x] Guvenli depolama (trusted contact + ayarlar)
- [x] Cevapsiz check-in acil alarmi (FCM backend endpoint + istemci entegrasyonu)

## 6. Teknik Mimari
- Framework: Flutter 3.24+
- State: Riverpod (panic, location, mood provider)
- Navigasyon: GoRouter (/ /panic /breathing /history /settings)
- Sensor: sensors_plus
- Haptic: Flutter HapticFeedback API
- Bildirim: flutter_local_notifications + timezone + workmanager
- Konum/Geofence: geolocator + safe-zone radius kontrolu
- Veri: shared_preferences (history/mood/queue), flutter_secure_storage (hassas veri)
- Grafik: fl_chart

## 7. Erisilebilirlik (a11y) Beyani
- [x] Butonlarda semantics label
- [x] Minimum 48x48 dokunma alani
- [x] Yuksek kontrastli ekran durumlari
- [x] TalkBack/VoiceOver cihaz testi (rapor: docs/a11y-test-report.md)
- [x] Buyuk tipografi odakli panik ekrani (display boyutlari)

## 8. Gizlilik ve Guvenlik
- Sensor verisi cihazda islenir
- Konum verisi varsayilan olarak sunucuya gonderilmez
- Trusted contact ve biometrik ayarlari sifreli depolamada tutulur
- Mood/kayit verileri cihazda yerel olarak tutulur
- Ilk acilista KVKK/acik riza ekrani tamamlandi

## 9. Gelecek Asamalar
- Geofence plugin tabanli background enter/exit tetikleme
- Push backend izleme ve rate-limit iyilestirmeleri
- KVKK metni ve izin yonetimi ekrani
- Isar veri katmanina gecis ve migration
- TR + EN + KUR dil destegi

## 10. Bonus Plani
- Gercek kullanici test videosu
- Uzman geri bildirimi
- Akademik kaynak ile destekli arastirma
- TR + EN dil destegi