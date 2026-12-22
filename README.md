# Randevu Mobil

[RandevuApi](https://github.com/kayayusufsahin/RandevuApi) için Flutter ile yazılmış Android uygulaması. Kullanıcı giriş yapar, hizmet ve personel seçer, boş saatlerden birine randevu alır, isterse iptal eder.

## Çalıştırma

Flutter 3.44 ile yazıldı. Önce API'yi başlat:

```
git clone https://github.com/kayayusufsahin/RandevuApi
cd RandevuApi
dotnet run --project src/Randevu.Api
```

Sonra bu klasörde:

```
flutter pub get
flutter run
```

Uygulama varsayılan olarak `http://10.0.2.2:5080` adresine bağlanır, bu adres Android emülatöründen bilgisayara ulaşır. Gerçek telefonda API'yi ağa açıp adresi ver:

```
flutter run --dart-define=API_URL=http://192.168.1.20:5080
```

## Yapı

```
lib/
  api_client.dart   HTTP çağrıları, oturum, hata mesajları
  models.dart       Hizmet, personel, randevu
  format.dart       Türkçe tarih ve saat
  screens/          Giriş, hizmetler, randevu alma, randevularım
  widgets/          Yükleniyor / hata / boş liste görünümü
```

Durum yönetimi için ek paket kullanmadım. Paylaşılan tek durum oturum, o da `ChangeNotifier` olan `ApiClient` içinde. Oturumun süresi dolarsa uygulama kendiliğinden giriş ekranına döner.

Aynı saati başka biri önce alırsa API 409 döner. Uygulama mesajı gösterip saat listesini yeniler.

## Test

```
flutter analyze
flutter test
```

Testler sahte bir sunucuyla girişten randevu almaya kadar bütün akışı dener.

## Eksikler

- Oturum bellekte tutuluyor, uygulama kapanınca yeniden giriş gerekiyor
- iOS'ta denemedim
