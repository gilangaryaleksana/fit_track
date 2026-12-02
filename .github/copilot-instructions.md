## Gambaran proyek
- FitTrack: aplikasi tracking kesehatan/olahraga untuk tugas kuliah Mobile Programming.
- Frontend: Flutter (project `fit_track`) dengan SQLite lewat package `sqflite`.
- Backend: Laravel 12 + Sanctum, database MySQL (Laragon), folder `fittrack-backend`.
- Backend lokal diakses dari HP lewat ngrok (bukan WiFi/IP yang sama). URL ngrok jangan di-hardcode di banyak tempat, simpan di satu konstanta/konfigurasi.

## Fitur Flutter yang sudah ada
- Navigasi 3 tab dengan footer tetap: Home, Riwayat, Target. Pengaturan lewat ikon gear di Home (bukan tab).
- Aktivitas Langsung 2 langkah: pilih jenis aktivitas dulu, baru layar tracking.
  - Lari/Jalan Kaki/Bersepeda: pakai peta OpenStreetMap + GPS (timer, pace, kalori).
  - Renang/Yoga/Gym: tanpa peta, timer besar di tengah, kalori dari durasi.
- Kalori live tracking berbasis gerakan (berhenti bertambah saat diam), bukan berbasis waktu.
- Tracking tetap jalan di background + notifikasi; banner sesi berlangsung di Home.
- Home: sapaan sesuai jam, avatar inisial dari profil lokal, kartu dua bar progres (kalori & durasi, hijau saat tercapai), daftar aktivitas hari ini, tautan "Lihat semua".
- Riwayat: ringkasan 7 hari, chip filter jenis aktivitas, daftar per tanggal (total kalori harian), penanda rute GPS dan status sinkron. Jarak per item sengaja TIDAK ditampilkan di list (hanya di detail).
- Target: ring progres kalori & durasi, strip 7 hari dengan streak, preset Ringan/Sedang/Intens dengan tombol +/-, hari baru otomatis memakai target terakhir. Hari tercapai jika kalori DAN durasi sama-sama terpenuhi.
- Tema terang/gelap otomatis lewat sensor cahaya (peta ikut gaya gelap), plus opsi manual di Pengaturan.
- Pengaturan: profil + foto, satuan, tema, notifikasi, tracking, sinkronisasi, ekspor CSV, izin, akun, tentang.

## Backend (Laravel 12 + Sanctum)
- Scope mengikuti PDF "Spesifikasi File Strava", 15 tabel: users, activity_types, activities, activity_streams, follows, kudos, comments, photos, segments, segment_efforts, clubs, club_members, gears, achievements, user_achievements.
- Endpoint akun yang sudah ada: PUT /api/profile, POST /api/change-password, DELETE /api/account (7 tes lolos).
- Kolom tambahan di users: height_cm, weight_kg, birth_date, gender.

## Status & TODO
- Sudah lolos: flutter analyze, flutter test, build APK debug.
- Berikutnya: integrasi Flutter ke PUT /api/profile, change-password, dan delete account (profil saat ini hanya tersimpan lokal).
- Belum ada: layar profil (lihat/edit), tujuan bantuan/kontak di Pengaturan.

## Aturan kerja
- Jawab dan beri komentar kode dalam bahasa Indonesia.
- Ikuti struktur folder dan pola state management yang sudah dipakai, jangan menambah package baru tanpa alasan jelas.
- Setelah mengubah kode Flutter, jalankan `flutter analyze` dan `flutter test`; untuk backend, jalankan `php artisan test`.
- Jangan menghapus atau menulis ulang fitur yang sudah jalan kecuali diminta.
- Kalau ada keputusan desain baru, tambahkan ke file ini di bagian yang sesuai.
