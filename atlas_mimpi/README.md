# Atlas Mimpi

Jurnal destinasi impian: jelajahi negara dunia dari **REST Countries API**, simpan
ke daftar "Impianku", tulis catatan pribadi, dan tandai yang sudah dikunjungi
(disimpan lokal dengan **SharedPreferences**). Opsi Data: **Opsi 3 (API + Local Storage)**.

## Cara menjalankan
1. Pastikan Flutter >= 3.27 terpasang.
2. `flutter create atlas_mimpi` lalu ganti folder `lib/` dan `pubspec.yaml` dengan milik repo ini
   (atau jalankan `flutter create .` di dalam folder repo ini untuk membuat folder android/ios).
3. Hapus `test/widget_test.dart` bawaan (merujuk ke `MyApp` yang sudah tidak ada).
4. `flutter pub get` lalu `flutter run`.
5. Untuk build release Android, pastikan `android/app/src/main/AndroidManifest.xml` memuat
   `<uses-permission android:name="android.permission.INTERNET"/>` di atas tag `<application>`.

## Struktur
```
lib/
  main.dart                  entry point + tema
  models/country.dart        model negara (API + lokal)
  models/wish.dart           model destinasi impian
  services/country_api.dart  REST Countries (http)
  services/wishlist_store.dart  SharedPreferences + ChangeNotifier
  pages/home_shell.dart      bottom navigation
  pages/explore_page.dart    daftar negara, cari, filter
  pages/detail_page.dart     detail negara
  pages/wishlist_page.dart   daftar impian
  pages/note_editor_page.dart catatan pribadi
```
