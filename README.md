# Melodify 🎵

Melodify adalah aplikasi pemutar musik offline modern yang dibangun menggunakan framework **Flutter** dan bahasa pemrograman **Dart**. Aplikasi ini dirancang khusus untuk memberikan pengalaman mendengarkan musik yang mulus dengan membaca file audio langsung dari penyimpanan lokal perangkat secara otomatis.

## ✨ Fitur Utama

- **Pindai Audio Otomatis:** Membaca file `.mp3` dan format audio lainnya dari penyimpanan lokal perangkat secara otomatis tanpa perlu input manual.
- **Kontrol Pemutaran Penuh:** Dilengkapi dengan fitur pemutar musik standar seperti Play, Pause, Skip, Rewind, Shuffle (acak lagu), dan Repeat (mengulang lagu).
- **Manajemen Playlist & Album:** Memungkinkan pengguna untuk mengelompokkan lagu-lagu favorit mereka ke dalam album atau playlist kustom sesuai selera.
- **Desain UI Modern & Intuitif:** Tampilan antarmuka yang bersih, responsif, dan nyaman dipandang (dikembangkan dengan pendekatan *vibe coding*).
- **Performa 100% Offline:** Tidak memerlukan koneksi internet sama sekali untuk memutar lagu yang sudah tersimpan di dalam perangkat.

## 🛠️ Arsitektur & Teknologi

- **Framework:** [Flutter](https://flutter.dev) (Latest Version)
- **Bahasa Pemrograman:** [Dart](https://dart.dev)
- **Target Platform:** Android (Telah diuji dan dioptimalkan pada perangkat fisik Infinix X6886)

## 🚀 Cara Menjalankan Proyek Secara Lokal

Jika Anda ingin mencoba atau mengembangkan proyek ini di komputer lokal Anda, ikuti langkah-langkah berikut:

### Prasyarat
Pastikan laptop/PC Anda sudah terinstal:
- Flutter SDK terbaru
- Android Studio / VS Code
- Android Virtual Device (Emulator) atau HP Android Fisik dengan fitur **USB Debugging** aktif.

### Langkah Instalasi

1. **Clone Repositori Ini:**
   ```bash
   git clone [https://github.com/shoffinzaky/melodify.git](https://github.com/shoffinzaky/melodify.git)
   cd melodify
2. **Unduh Dependensi (Packages):**
   ```bash
   flutter pub get
3. **Pastikan Perangkat Terhubung (ADB):**
   Sambungkan HP Android Anda via kabel data, lalu pastikan koneksi aman dengan perintah:
   ```bash
   adb devices
4. **Jalankan Aplikasi:**
   ```bash
   flutter run
   
Proyek ini diinisialisasi dan dikembangkan menggunakan bantuan Google Antigravity Agent Platform.
