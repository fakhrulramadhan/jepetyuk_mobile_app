# JepretYuk

JepretYuk adalah aplikasi photo booth lokal untuk Android dan iOS. Aplikasi
mendukung sesi pengambilan foto, pemilihan template, komposisi hasil, dan
ekspor serta berbagi foto.

## Status implementasi

- Design system awal: warna, tipografi, spacing, radius, tema Material 3, dan
  tombol utama bersama.
- Home dengan aksi `Mulai Jepret` dan akses ke template.
- Navigasi dasar Beranda dan Template.
- Galeri berisi 12 template yang dapat dipilih untuk hasil foto.
- Kamera menggunakan package `camera`, menampilkan preview, mendukung pergantian
  lensa depan/belakang jika tersedia, dan menangani lifecycle kamera.
- Sesi 1–4 foto dengan countdown 3 detik, indikator progres, ringkasan hasil,
  dan pengulangan sesi.
- Hasil sesi disalin ke direktori sementara aplikasi; akses galeri tidak diminta.
- Izin kamera dideklarasikan untuk Android dan iOS.
- Editor menyusun foto ke dalam strip vertikal, menampilkan pratinjau template,
  lalu membuka pratinjau akhir.
- Pratinjau akhir dapat menyimpan PNG ke album JepretYuk di galeri perangkat
  dan membagikannya melalui lembar berbagi sistem.
- Akses galeri diminta saat pengguna pertama kali menyimpan hasil; izin kamera
  dan galeri dideklarasikan untuk platform masing-masing.

## Menjalankan dan memverifikasi

Pastikan Flutter SDK tersedia, lalu jalankan dari direktori proyek:

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

Test mencakup logika countdown dan state sesi tanpa perangkat kamera, Home,
navigasi dasar, layar kamera dengan fake gateway, alur Editor/Pratinjau akhir,
serta aksi ekspor dan berbagi dengan layanan fake. Validasi kamera dan izin
galeri pada perangkat fisik tetap diperlukan.

## Struktur saat ini

```text
lib/
  core/
    theme/app_theme.dart
    widgets/primary_button.dart
  features/
    camera/camera_gateway.dart
    camera/camera_screen.dart
    camera/photo_session.dart
    camera/photo_storage.dart
    editor/composition_service.dart
    editor/composition_preview.dart
    editor/editor_screen.dart
    editor/final_preview_screen.dart
    editor/photo_export_service.dart
    home/home_screen.dart
    templates/template_gallery_screen.dart
  main.dart
test/
  photo_session_test.dart
  widget_test.dart
PRD.md
UI_UX_SPEC.md
```

Tidak ada backend, login, filter, atau stiker pada tahap ini.
