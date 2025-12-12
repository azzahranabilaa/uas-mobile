🌙 MySoul - Aplikasi Islami Mobile
<div align="center">
Tampilkan Gambar
Tampilkan Gambar
Tampilkan Gambar
Tampilkan Gambar
Aplikasi mobile Islami yang membantu Muslim dalam meningkatkan ibadah dan ilmu agama dalam keseharian
Fitur • Instalasi • Dokumentasi • Kontribusi
</div>

📱 Tentang MySoul
MySoul adalah aplikasi mobile berbasis Flutter yang dirancang untuk membantu umat Muslim dalam menjalankan ibadah sehari-hari. Dengan antarmuka yang modern dan fitur-fitur lengkap, MySoul menjadi pendamping spiritual digital yang sempurna.
✨ Fitur Utama
FiturDeskripsi🕌 Jadwal Sholat Real-timeWaktu sholat otomatis berdasarkan lokasi GPS dengan API Aladhan📅 Kalender HijriyahKonversi otomatis tanggal Masehi ke Hijriyah🧭 Arah KiblatKompas digital dengan GPS untuk menemukan arah kiblat📖 Al-Qur'an DigitalBaca Al-Qur'an dengan fitur pencarian dan bookmark🤲 Doa & DzikirKumpulan doa harian dengan teks Arab, Latin, dan artinya📿 Tasbih DigitalCounter dzikir interaktif dengan fitur reset📰 Artikel IslamiArtikel edukasi dengan kategori Ibadah, Akhlak, Fiqih, Muamalah👤 Profil & StatistikTracking aktivitas ibadah harian🌓 Dark/Light ModeTema gelap dan terang untuk kenyamanan mata🔔 NotifikasiPengingat waktu sholat (coming soon)

📁 Struktur Folder Project
mysoul_app/
│
├── android/                          # Konfigurasi Android
│   ├── app/
│   │   └── src/
│   │       └── main/
│   │           └── AndroidManifest.xml   # ⚙️ Setup permissions Android
│   └── build.gradle
│
├── ios/                              # Konfigurasi iOS
│   └── Runner/
│       └── Info.plist                # ⚙️ Setup permissions iOS
│
├── lib/                              # 📂 FOLDER UTAMA APLIKASI
│   │
│   ├── main.dart                     # 🚀 Entry point aplikasi
│   │
│   ├── models/                       # 📊 Data Models
│   │   ├── prayer_time_model.dart    # Model jadwal sholat
│   │   ├── hijri_date_model.dart     # Model kalender Hijriyah
│   │   └── article_model.dart        # Model artikel
│   │
│   ├── services/                     # 🔌 API & Services
│   │   ├── prayer_api_service.dart   # Service API Aladhan (Jadwal Sholat & Kiblat)
│   │   └── article_service.dart      # Service data artikel lokal
│   │
│   ├── screens/                      # 📱 Halaman UI
│   │   ├── home_screen.dart          # Home - Dashboard utama
│   │   ├── quran_screen.dart         # Al-Qur'an - Daftar surah
│   │   ├── doa_screen.dart           # Doa & Dzikir + Tasbih
│   │   ├── kiblat_screen.dart        # Kompas arah kiblat
│   │   ├── article_screen.dart       # Artikel Islami
│   │   └── profile_screen.dart       # Profil & Pengaturan
│   │
│   └── widgets/                      # 🧩 Reusable Components (optional)
│       ├── prayer_card.dart
│       ├── feature_card.dart
│       └── custom_button.dart
│
├── assets/                           # 🖼️ Asset (images, fonts, icons)
│   ├── images/
│   ├── fonts/
│   └── icons/
│
├── test/                             # 🧪 Unit & Widget Tests
│   └── widget_test.dart
│
├── pubspec.yaml                      # 📦 Dependencies & Assets
├── README.md                         # 📖 Dokumentasi ini
├── .gitignore                        # 🚫 Git ignore rules
└── analysis_options.yaml             # 🔍 Dart analyzer rules

🛠️ Teknologi & Dependencies
Framework & Language

Flutter SDK: ^3.24.0
Dart: ^3.5.0

Packages Utama
yamldependencies:
  flutter:
    sdk: flutter
  
  # HTTP & Network
  http: ^1.1.0                    # HTTP requests untuk API
  
  # Date & Time
  intl: ^0.18.1                   # Internationalization & Date formatting
  hijri: ^3.0.0                   # Kalender Hijriyah
  
  # Location & GPS
  geolocator: ^10.1.0             # Akses GPS lokasi
  permission_handler: ^11.0.1     # Handle permissions
  
  # Storage
  shared_preferences: ^2.2.2      # Local storage untuk settings

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0           # Linting rules

🚀 Instalasi
Prasyarat
Pastikan sudah terinstal:

Flutter SDK (versi 3.24.0 atau lebih baru)
Dart SDK (versi 3.5.0 atau lebih baru)
Android Studio / Xcode (untuk development)
Git

Langkah Instalasi

Clone Repository

bashgit clone https://github.com/username/mysoul_app.git
cd mysoul_app

Install Dependencies

bashflutter pub get

Setup Permissions Android

Edit file android/app/src/main/AndroidManifest.xml:
xml<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    
    <!-- Tambahkan permissions ini -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    
    <application>
        <!-- ... -->
    </application>
</manifest>

Setup Permissions iOS

Edit file ios/Runner/Info.plist:
xml<dict>
    <!-- ... konfigurasi lain ... -->
    
    <!-- Tambahkan permissions ini -->
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>MySoul membutuhkan lokasi untuk menampilkan jadwal sholat dan arah kiblat yang akurat</string>
    
    <key>NSLocationAlwaysUsageDescription</key>
    <string>MySoul membutuhkan akses lokasi untuk fitur jadwal sholat otomatis</string>
</dict>

Jalankan Aplikasi

bash# Jalankan di emulator/device
flutter run

# Atau pilih device spesifik
flutter run -d android
flutter run -d ios

Build Release

bash# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release

📖 Dokumentasi API
No	Endpoint API	Fungsi Utama
1	https://api.myquran.com/v1/sholat/jadwal > Menampilkan jadwal sholat harian berdasarkan kota dan tanggal
2	https://api.quran.gading.dev/surah > Menampilkan daftar surah lengkap
4	https://muslim-api-three.vercel.app/v1 > Menampilkan doa-doa harian
5	https://api.hadith.gading.dev > Menampilkan daftar semua kitab hadith yang tersedia
6	https://api.aladhan.com/v1/qibla/{latitude}/{longitude} > Menentukan arah Qiblat

> . Aladhan Prayer Times API
Endpoint: https://api.aladhan.com/v1/timings
Parameter:

latitude: Latitude lokasi
longitude: Longitude lokasi
method: Metode kalkulasi (2 = ISNA)

Response:
json{
  "data": {
    "timings": {
      "Fajr": "04:45",
      "Dhuhr": "12:15",
      "Asr": "15:30",
      "Maghrib": "18:10",
      "Isha": "19:25"
    },
    "date": {
      "hijri": {
        "day": "28",
        "month": {
          "number": 4,
          "en": "Rabīʿ al-thānī"
        },
        "year": "1447"
      }
    }
  }
}
>. Aladhan Qibla Direction API
Endpoint: https://api.aladhan.com/v1/qibla/{latitude}/{longitude}
Response:
json{
  "data": {
    "latitude": -7.9666,
    "longitude": 112.6326,
    "direction": 294.0
  }
}

📐 Arsitektur Aplikasi
Design Pattern: MVC (Model-View-Controller)
┌─────────────────────────────────────────┐
│           USER INTERFACE                │
│         (screens/*.dart)                │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│          CONTROLLERS                    │
│      (StatefulWidget State)             │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│           SERVICES                      │
│    (API Calls & Business Logic)         │
│      (services/*.dart)                  │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│            MODELS                       │
│       (Data Structures)                 │
│       (models/*.dart)                   │
└─────────────────────────────────────────┘
Flow Data

User Action → Screen (UI)
Screen → Call Service
Service → Fetch dari API/Local
Service → Parse ke Model
Model → Return ke Screen
Screen → Update UI dengan setState()


🎨 Desain UI/UX
Color Palette
dart// Primary Colors
Emerald Green:  #059669  // Main brand color
Teal:           #14B8A6  // Secondary color

// Accent Colors
Purple:         #7C3AED  // Al-Qur'an section
Rose:           #E11D48  // Doa & Dzikir section
Cyan:           #0891B2  // Kiblat section
Orange:         #EA580C  // Article section

// Dark Mode
Dark Gray:      #111827  // Background
Medium Gray:    #1F2937  // Cards
Light Gray:     #374151  // Borders
Typography
dartFont Family: 'Poppins'

// Heading
H1: 24px, Bold
H2: 20px, Bold
H3: 18px, Bold

// Body
Body: 14px, Regular
Small: 12px, Regular
Caption: 11px, Regular

// Arabic Text
Arabic: 20px, Regular (line-height: 2.0)

🧪 Testing
Run Tests
bash# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Coverage report
flutter test --coverage
Manual Testing Checklist

 Home screen menampilkan jadwal sholat dengan benar
 Kalender Hijriyah akurat
 GPS location berfungsi
 Arah kiblat akurat sesuai lokasi
 Al-Qur'an search berfungsi
 Tasbih counter increment/reset
 Dark mode toggle berfungsi
 Navigation antar halaman smooth
 API error handling berfungsi
 Permissions request muncul


🐛 Troubleshooting
Problem: GPS tidak berfungsi
Solution:

Pastikan permissions sudah ditambahkan di AndroidManifest.xml dan Info.plist
Aktifkan location services di device
Run flutter clean dan rebuild

Problem: API timeout/error
Solution:

Check koneksi internet
Coba ganti DNS ke 8.8.8.8
Gunakan VPN jika ada blocking

Problem: Build failed
Solution:
bashflutter clean
flutter pub get
flutter pub upgrade
flutter run
Problem: Package conflict
Solution:
bashflutter pub outdated
flutter pub upgrade --major-versions

📊 Performance
Optimization Tips

Lazy Loading: List surah & artikel dimuat secara lazy
Caching: API response di-cache dengan shared_preferences
Image Optimization: Gunakan emoji/icon bawaan untuk performa lebih baik
State Management: Gunakan setState() efisien, hindari rebuild berlebihan

Metrics Target
MetricTargetStatusApp Size< 20 MB✅Cold Start< 3s✅API Response< 2s✅Frame Rate60 FPS✅Memory Usage< 150 MB✅

🔐 Privacy & Security

✅ Tidak menyimpan data pribadi pengguna di server
✅ Location data hanya digunakan untuk fitur lokal
✅ Tidak ada tracking/analytics pihak ketiga
✅ Open source - kode dapat diaudit


🗺️ Roadmap
Version 1.1.0 (Q2 2025)

 Push notification untuk adzan
 Bookmark ayat favorit
 Widget home screen

Version 1.2.0 (Q3 2025)

 Tafsir Al-Qur'an lengkap
 Hadits Shahih Bukhari & Muslim
 Kalkulator zakat
 Panduan manasik haji/umrah

Version 2.0.0 (Q4 2025)

 Mode Ramadan special
 Social features (berbagi amalan)
 Tracking amalan harian
 Leaderboard ibadah


👥 Kontribusi
Kontribusi sangat diterima! Ikuti langkah berikut:

Fork repository ini
Buat branch fitur (git checkout -b feature/AmazingFeature)
Commit perubahan (git commit -m 'Add some AmazingFeature')
Push ke branch (git push origin feature/AmazingFeature)
Buat Pull Request

Coding Guidelines

Gunakan dart formatter: dart format .
Follow Effective Dart
Tambahkan komentar untuk function kompleks
Write unit tests untuk business logic
Update README jika ada perubahan struktur


📄 License
Project ini menggunakan MIT License - lihat file LICENSE untuk detail.
MIT License

Copyright (c) 2025 MySoul App

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction...

👨‍💻 Developer
Developed with ❤️ by [Your Name]

📧 Email: your.email@example.com
🌐 Website: https://yourwebsite.com
💼 LinkedIn: linkedin.com/in/yourprofile
🐦 Twitter: @yourhandle


🙏 Acknowledgments

Aladhan API - Jadwal sholat & arah kiblat
Flutter Team - Framework yang luar biasa
Hijri Package - Kalender Hijriyah
Semua kontributor open source


📞 Support
Jika ada pertanyaan atau butuh bantuan:

📧 Email: azzahranabila.ara@gmail.com
💬 Discord: azzahranabila_



<div align="center">
Dibuat dengan ❤️ untuk umat Muslim di seluruh dunia
⭐ Star repository ini jika bermanfaat!
</div>#   u a s - m o b i l e  
 