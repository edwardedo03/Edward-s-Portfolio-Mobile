# Flutter Admin App

Aplikasi Flutter internal untuk melihat dan nantinya mengelola konten portfolio Edward. Aplikasi memakai NestJS REST API sebagai perantara ke PostgreSQL melalui Prisma dan ke Supabase Storage untuk file gambar. Website portfolio Next.js memakai backend yang sama untuk menampilkan konten.

> **Status berdasarkan source saat ini:** aplikasi masih berupa dashboard awal. Integrasi Flutter yang aktif hanya mengambil dan menampilkan daftar Projects. Halaman Login, CRUD, upload gambar, logout, serta pengambilan data Certificates dan Personal Data belum terhubung dari Flutter.

## Daftar Isi

1. [Project Overview](#1-project-overview)
2. [Technology Stack](#2-technology-stack)
3. [Development Environment](#3-development-environment)
4. [Initial Setup](#4-initial-setup)
5. [Dependencies](#5-dependencies)
6. [Project Structure](#6-project-structure)
7. [UI Theme](#7-ui-theme)
8. [Application Architecture](#8-application-architecture)
9. [API Integration](#9-api-integration)
10. [Authentication](#10-authentication)
11. [Features](#11-features)
12. [Android Device Configuration](#12-android-device-configuration)
13. [Running the Application](#13-running-the-application)
14. [Troubleshooting](#14-troubleshooting)
15. [Development Status](#15-development-status)

## 1. Project Overview

Repository ini adalah bagian mobile dari ekosistem portfolio:

~~~text
Edward's-Portfolio/
├── portfolio-frontend/   # Next.js: website portfolio publik
├── portfolio-backend/    # NestJS: REST API dan akses data/storage
└── portfolio_mobile/     # Flutter: aplikasi admin internal
~~~

Flutter Admin App ditujukan untuk admin yang mengelola data portfolio melalui API. Backend NestJS menjadi satu-satunya perantara aplikasi dengan PostgreSQL dan Supabase Storage. Flutter tidak mengakses database atau storage secara langsung. Website Next.js juga berkomunikasi dengan backend untuk membaca konten publik.

~~~mermaid
flowchart TD
    A[Flutter Admin App] -->|REST API melalui Dio| B[NestJS Backend]
    B -->|Prisma| C[(PostgreSQL)]
    B -->|operasi file| D[(Supabase Storage)]
    E[Next.js Portfolio Website] -->|REST API| B
~~~

Fitur yang direncanakan mencakup login admin, dashboard, pengelolaan Projects, Certificates, Personal Data, gambar, dan logout. Status implementasi Flutter yang ditemukan dirangkum pada [Development Status](#15-development-status); daftar route backend tidak berarti semua route telah dipakai oleh Flutter.

## 2. Technology Stack

| Technology | Fungsi | Kondisi pada source Flutter |
|---|---|---|
| Flutter | Framework untuk UI aplikasi mobile | Digunakan |
| Dart | Bahasa pemrograman Flutter | Digunakan |
| Material 3 | Komponen dan sistem tema UI | Digunakan |
| Riverpod (flutter_riverpod) | Dependency injection dan state async untuk Projects | Digunakan |
| Dio | HTTP client; saat ini untuk `GET /api/projects` | Digunakan |
| Cached Network Image | Menampilkan thumbnail project dari URL dengan cache | Digunakan |
| GoRouter | Routing deklaratif | Dependency tercantum, belum dipakai; navigasi sekarang memakai `NavigationBar` dan `IndexedStack` |
| Flutter Secure Storage | Penyimpanan token secara aman | Dependency tercantum, belum dipakai |
| Image Picker | Memilih gambar dari perangkat | Dependency tercantum, belum dipakai |
| Intl | Format tanggal/angka | Dependency tercantum, belum dipakai; tanggal project diformat manual |

Daftar package dan versinya didefinisikan di `pubspec.yaml`. Tabel ini membedakan package yang sudah ada di konfigurasi dari package yang sudah benar-benar dipanggil oleh kode aplikasi.

## 3. Development Environment

Environment development yang digunakan/dicatat untuk project ini:

| Komponen | Versi/perangkat |
|---|---|
| Operating System | Windows |
| Flutter SDK | 3.47.6 stable |
| Dart SDK | 3.13.5 |
| Android SDK | 36.0.0 |
| Android Studio JBR | OpenJDK 25 |
| Code editor | Visual Studio Code |
| Perangkat Android fisik | TECNO LH8n |

> Versi di atas adalah catatan environment development, bukan hasil pemeriksaan ulang pada komputer developer yang menjalankan README ini.

## 4. Initial Setup

### 4.1 Menyiapkan Flutter dan Android

1. Unduh dan ekstrak Flutter SDK stable untuk Windows ke lokasi yang tetap, misalnya `D:\Sistem-Informasi-Tools\flutter`.
2. Tambahkan folder `flutter\bin` ke `PATH` User atau System. Buka terminal baru agar perubahan PATH terbaca. Perintah `flutter` menjalankan tool untuk membuat, mengambil dependency, menganalisis, dan menjalankan aplikasi Flutter.
3. Instal Android Studio, lalu melalui SDK Manager instal Android SDK Platform/Build Tools yang diperlukan (environment project ini menggunakan SDK 36) dan **Android SDK Platform-Tools** yang menyediakan `adb`.
4. Jika Flutter tidak menemukan Android SDK, set lokasi SDK melalui Android Studio > SDK Manager atau `flutter config --android-sdk <path-ke-Android-SDK>`. Terima lisensi dengan `flutter doctor --android-licenses` bila diminta.
5. Jalankan pemeriksaan:

   ~~~powershell
   flutter doctor -v
   ~~~

   `flutter doctor` memeriksa Flutter, toolchain Android, perangkat, dan integrasi editor. Opsi `-v` menampilkan rincian untuk membantu menemukan komponen yang belum siap.

### 4.2 Membuat atau membuka project

Project ini sudah tersedia di repository. Untuk memahami proses inisialisasi dari nol, command yang digunakan adalah:

~~~powershell
flutter create portfolio_mobile
cd portfolio_mobile
~~~

`flutter create` membuat kerangka aplikasi beserta konfigurasi platform; `cd` berpindah ke folder project agar command Flutter berikutnya berjalan pada project yang benar. Saat melanjutkan repository yang sudah ada, cukup masuk ke folder tersebut dan jangan membuat ulang project.

Sambungkan perangkat Android dengan USB, aktifkan **Developer options > USB debugging**, lalu periksa:

~~~powershell
flutter devices
~~~

Command ini menampilkan emulator dan perangkat yang dikenali Flutter. Jika perangkat belum muncul, lihat [Troubleshooting](#14-troubleshooting).

## 5. Dependencies

### 5.1 Peran `pubspec.yaml`

`pubspec.yaml` adalah manifest project Dart/Flutter. File ini menyimpan nama dan batas versi SDK, dependency aplikasi, dependency development, serta konfigurasi asset. `pubspec.lock` merekam versi dependency yang ter-resolve agar instalasi project lebih konsisten.

Pada proses setup awal, dependency yang diminta dapat ditambahkan dengan:

~~~powershell
flutter pub add flutter_riverpod go_router dio flutter_secure_storage image_picker cached_network_image intl
flutter pub get
~~~

`flutter pub add` menambahkan package ke `pubspec.yaml` dan melakukan resolusi dependency. `flutter pub get` mengambil/memulihkan dependency yang sudah tercantum dalam manifest; command ini tidak dengan sendirinya menghubungkan package ke fitur UI.

Project saat ini juga mencantumkan `cupertino_icons` dan `flutter_lints`. `flutter_lints` dipakai sebagai konfigurasi lint development. `go_router`, `flutter_secure_storage`, `image_picker`, dan `intl` ada di manifest tetapi belum dipakai oleh source Flutter saat ini; integrasi yang belum ada dijelaskan sebagai pekerjaan lanjutan, bukan fitur aktif.

## 6. Project Structure

Struktur `lib/` aktual:

~~~text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── theme/
│       ├── app_colors.dart
│       └── app_theme.dart
├── core/
│   ├── config/
│   │   └── app_config.dart
│   └── network/
│       └── api_client.dart
├── features/
│   ├── dashboard/presentation/pages/
│   │   ├── dashboard_page.dart
│   │   └── dashboard_home_page.dart
│   ├── projects/
│   │   ├── data/models/project.dart
│   │   ├── data/repositories/projects_repository.dart
│   │   └── presentation/
│   │       ├── pages/projects_page.dart
│   │       └── provider/projects_provider.dart
│   ├── certificates/presentation/pages/certificates_page.dart
│   └── personal_data/presentation/pages/personal_data_page.dart
└── shared/widgets/feature_placeholder_page.dart
~~~

| Folder | Tanggung jawab |
|---|---|
| `app/` | Root `MaterialApp` dan konfigurasi tema aplikasi. |
| `core/` | Kemampuan dasar lintas fitur, seperti konfigurasi API dan instance Dio. |
| `features/` | Kode yang dikelompokkan berdasarkan fitur produk. |
| `data/` | Representasi model dan akses data ke API, bukan widget UI. |
| `presentation/` | Halaman, widget, dan provider/state yang dipakai untuk menampilkan fitur. |
| `shared/` | UI yang dapat digunakan lintas fitur; saat ini halaman placeholder bersama. |

Pendekatan feature-based menempatkan kode yang berubah untuk satu kemampuan di area fitur yang sama. Ini memudahkan pengembangan Projects, Certificates, dan Personal Data secara terpisah tanpa membuat semua halaman bercampur dalam satu folder global. Struktur ini masih bertumbuh: folder feature yang belum memiliki lapisan `data` berarti integrasi datanya memang belum dibuat.

## 7. UI Theme

`PortfolioAdminApp` memasang `AppTheme.light` pada `MaterialApp`. Tema memakai Material 3 dan light mode. `AppColors` menyimpan warna brand olive dan warna netral (foreground, muted, background, surface, border, error, success); `AppTheme` membentuk `ColorScheme` dan style komponen dari palet itu.

Tema saat ini menetapkan gaya AppBar, card, input, elevated button, dan divider. Warna di halaman, termasuk NavigationBar dan kartu Projects, juga merujuk `AppColors`. Pemisahan file membuat perubahan warna terpusat di `app_colors.dart`, sementara aturan komponen berada di `app_theme.dart`.

~~~dart
MaterialApp(
  theme: AppTheme.light,
  home: const DashboardPage(),
)
~~~

Tidak ada konfigurasi dark theme dalam source saat ini. Beberapa typography dan dekorasi halaman ditentukan langsung pada widget, sehingga belum seluruhnya menggunakan `TextTheme` atau theme component.

## 8. Application Architecture

Alur mengambil daftar Projects dibagi menjadi konfigurasi, network client, model, repository, dan provider. Pemisahan ini membuat halaman meminta data melalui provider/repository, alih-alih membangun request Dio dan parsing JSON langsung di widget.

### 8.1 Config

`AppConfig.apiBaseUrl` menyimpan alamat dasar backend:

~~~dart
static const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:3000',
);
~~~

`baseUrl` adalah awalan host dan port yang dipakai Dio untuk membentuk URL request. Repository menambahkan path, misalnya `/api/projects`. Menyimpan base URL di satu tempat menghindari pengulangan alamat backend di banyak repository.

`String.fromEnvironment` membaca nilai compile-time yang diberikan dengan `--dart-define`; `defaultValue` dipakai jika nilai itu tidak diberikan. Untuk mengganti alamat:

~~~powershell
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000
~~~

Pada perangkat fisik, alamat tersebut bisa bekerja untuk development jika ADB Reverse aktif. Untuk production, gunakan URL backend yang dapat diakses melalui jaringan perangkat.

### 8.2 Network

`api_client.dart` menyediakan satu instance Dio melalui `dioProvider`. Konfigurasinya memakai `AppConfig.apiBaseUrl`, timeout connect 10 detik, receive 15 detik, send 15 detik, dan header default `Accept: application/json`.

Timeout membatasi waktu menunggu koneksi, response, dan pengiriman request. Saat ini tidak ada interceptor, header Authorization, atau pemetaan error terpusat. Pemisahan client dari UI membuat konfigurasi HTTP digunakan bersama; halaman tidak perlu tahu cara membuat Dio. Jika autentikasi diimplementasikan, token perlu ditambahkan ke request sesuai kebutuhan backend.

### 8.3 Model

Model Dart menggambarkan bentuk data yang dipakai aplikasi. `Project.fromJson()` memetakan JSON API menjadi object `Project`; field yang dapat tidak ada atau bernilai null ditulis nullable (`String?`). `images` dipetakan ke daftar `ProjectImage`, dan getter `thumbnailUrl` mencari URL gambar pertama yang valid.

Contoh bentuk response yang sesuai dengan field yang dibaca model:

~~~json
{
  "id": "42",
  "projectName": "Portfolio",
  "category": "Web",
  "description": "Portfolio website",
  "githubRepositoryUrl": "https://github.com/example/project",
  "startDate": "2026-01-10T00:00:00.000Z",
  "finishedDate": null,
  "images": [{ "id": "7", "imageUrl": "https://example.com/project.png", "imageName": "project.png" }]
}
~~~

`fromJson` mengubah map JSON ke object bertipe. ID disimpan sebagai `String`, termasuk saat backend memiliki ID PostgreSQL `BigInt`: backend menserialisasi nilai BigInt menjadi string JSON agar tidak hilang presisi, dan model juga memanggil `.toString()` untuk ID. Tipe yang jelas membantu UI menangani nilai kosong dan mengurangi asumsi tipe saat memakai data.

### 8.4 Repository

`ProjectsRepository.getProjects()` menjalankan `GET /api/projects` lewat Dio, menganggap body response berupa list JSON, lalu mengubah setiap item menjadi `Project`. Repository menjadi tempat operasi data sehingga UI tidak perlu mengurus path endpoint dan konversi JSON.

Saat ini repository hanya memiliki operasi baca daftar. Operasi detail, create, update, delete, dan upload gambar belum tersedia di Flutter. Jika ditambahkan, operasi tersebut dapat mengikuti repository yang sama dan mengembalikan model atau hasil yang sesuai.

### 8.5 Provider (Riverpod)

`projectsRepositoryProvider` adalah `Provider<ProjectsRepository>` yang mengambil Dio dari `dioProvider`. `projectsProvider` adalah `FutureProvider<List<Project>>` yang memanggil repository. Dengan demikian provider menghubungkan dependency HTTP/repository ke UI sekaligus menyediakan state asynchronous.

| Istilah | Makna di project |
|---|---|
| `Provider` | Menyediakan dependency sinkron, seperti Dio dan repository. |
| `FutureProvider` | Menjalankan operasi async dan mempublikasikan hasil `Future`. |
| `AsyncValue` | State hasil `FutureProvider`: loading, error, atau data. |
| `ref.watch()` | Berlangganan dependency/state; perubahan dapat membangun ulang consumer. Dipakai halaman untuk melihat Projects dan provider untuk mengambil dependency. |
| `ref.read()` | Membaca provider tanpa berlangganan; cocok untuk aksi sesaat. Source halaman saat ini memakai `ref.invalidate()`/`ref.refresh()` untuk retry dan refresh. |
| Dependency injection | Provider membangun dan menyuplai Dio/repository tanpa halaman membuatnya sendiri. |
| State management | `FutureProvider` mengelola state request; halaman memilih UI loading, error, atau data. |

### 8.6 Hubungan layer dan alur data

| Layer | Pertanyaan yang dijawab |
|---|---|
| Config | Backend berada di mana? |
| Network | Bagaimana aplikasi berkomunikasi dengan backend? |
| Model | Seperti apa struktur data yang diterima? |
| Repository | Bagaimana data diambil atau dikirim? |
| Provider | Bagaimana dependency dan state tersedia untuk UI? |

~~~mermaid
flowchart TD
    A[ProjectsPage] -->|ref.watch| B[projectsProvider]
    B -->|ref.watch| C[projectsRepositoryProvider]
    C --> D[ProjectsRepository]
    D --> E[Dio / API Client]
    E -->|GET /api/projects| F[NestJS Backend]
    F --> G[(PostgreSQL melalui Prisma)]
~~~

Response JSON kembali dari backend, repository memetakan item ke `Project`, lalu `FutureProvider` mengekspos hasil sebagai `AsyncValue`. `ProjectsPage` menampilkan indikator saat loading, pesan dan tombol coba lagi saat error, atau daftar/empty state ketika data berhasil diterima.

## 9. API Integration

NestJS memasang global prefix `api` dan mendengarkan port 3000 secara default. API memakai HTTP method sesuai operasi: GET untuk membaca, POST untuk membuat/mengirim, PATCH untuk mengubah sebagian, dan DELETE untuk menghapus. Data resource biasa dikirim sebagai JSON. Upload gambar backend memakai `multipart/form-data` dengan field file bernama `file` (batas ukuran 5 MB di controller). Status HTTP menandakan hasil seperti sukses, data tidak valid, tidak terautentikasi, atau resource tidak ditemukan.

### Route backend yang ditemukan

Route berikut diperiksa pada controller NestJS. Kolom Flutter menjelaskan integrasi aktual, bukan sekadar ketersediaan endpoint di backend.

| Method | Endpoint | Akses backend | Pemakaian Flutter saat ini |
|---|---|---|---|
| POST | `/api/auth/login` | Publik, rate limit 5 request/menit | Belum dipanggil |
| GET | `/api/projects` | Publik | Dipakai untuk daftar Projects |
| GET | `/api/projects/:id` | Publik | Belum dipanggil |
| POST | `/api/projects` | JWT | Belum dipanggil |
| PATCH | `/api/projects/:id` | JWT | Belum dipanggil |
| DELETE | `/api/projects/:id` | JWT | Belum dipanggil |
| GET | `/api/projects/:id/images` | Publik | Belum dipanggil |
| POST | `/api/projects/:id/images/upload` | JWT, multipart field `file` | Belum dipanggil |
| DELETE | `/api/projects/:id/images/:imageId` | JWT | Belum dipanggil |
| GET | `/api/certificates` | Publik | Belum dipanggil |
| GET | `/api/certificates/:id` | Publik | Belum dipanggil |
| POST | `/api/certificates` | JWT | Belum dipanggil |
| PATCH | `/api/certificates/:id` | JWT | Belum dipanggil |
| DELETE | `/api/certificates/:id` | JWT | Belum dipanggil |
| GET | `/api/certificates/:id/images` | Publik | Belum dipanggil |
| POST | `/api/certificates/:id/images/upload` | JWT, multipart field `file` | Belum dipanggil |
| DELETE | `/api/certificates/:id/images/:imageId` | JWT | Belum dipanggil |
| GET | `/api/personal-data` | Publik | Belum dipanggil |
| GET | `/api/personal-data/:id` | Publik | Belum dipanggil |
| POST | `/api/personal-data` | JWT | Belum dipanggil |
| PATCH | `/api/personal-data/:id` | JWT | Belum dipanggil |
| DELETE | `/api/personal-data/:id` | JWT | Belum dipanggil |
| GET | `/api/health` | Publik | Belum dipanggil aplikasi |

Backend mengembalikan access token login dengan bentuk utama berikut:

~~~json
{
  "accessToken": "<jwt>",
  "tokenType": "Bearer",
  "expiresIn": "<nilai konfigurasi backend>"
}
~~~

Contoh body login yang diterima backend:

~~~json
{ "email": "admin@example.com", "password": "password" }
~~~

Route write yang memakai JWT memerlukan header `Authorization: Bearer <access_token>`. Backend memvalidasi DTO dan mengembalikan status error melalui mekanisme exception NestJS. Dio saat ini meneruskan error request; halaman Projects menampilkan pesan umum dan tombol coba lagi, belum mengurai status/error API secara rinci.

## 10. Authentication

Backend sudah menyediakan `POST /api/auth/login`. Ia mencari admin berdasarkan email, memverifikasi password hash Argon2, lalu mengembalikan JWT dengan `accessToken`, `tokenType`, dan `expiresIn`. Endpoint login dibatasi 5 request per 60 detik. Endpoint mutasi Projects, Certificates, Personal Data, dan gambar dilindungi `JwtAuthGuard`; route GET yang tercantum bersifat publik pada controller saat ini.

Alur login yang dituju adalah: admin mengisi email/password di Login Page, aplikasi memanggil endpoint login, backend memvalidasi kredensial, lalu token disimpan dengan secure storage dan dilampirkan Dio sebagai `Authorization: Bearer ...`. **Alur tersebut belum diimplementasikan di Flutter.** Saat ini tidak ada `LoginPage`, `AuthRepository`, `TokenStorage`, `authProvider`, `AuthGate`, interceptor token, atau logout. Aplikasi langsung membuka `DashboardPage` dari `MaterialApp`.

Secure storage dirancang menyimpan token pada penyimpanan terlindungi platform agar nilainya tidak hanya hidup selama proses aplikasi. Variabel biasa hilang saat aplikasi ditutup dan bukan penyimpanan persisten yang sesuai untuk kredensial. Karena package `flutter_secure_storage` belum dipakai, README ini tidak mengklaim token sudah disimpan aman atau diperiksa ulang saat aplikasi dibuka. Refresh token juga tidak ditemukan pada kontrak login yang diperiksa.

## 11. Features

### 11.1 Dashboard dan navigation

`DashboardPage` menampilkan empat tab melalui Material `NavigationBar`: Home, Projects, Certificates, dan Profile. Tab dipilih dengan `setState()`, sedangkan `IndexedStack` menjaga subtree halaman lain tetap terpasang ketika berpindah tab sehingga state lokalnya dapat dipertahankan.

`DashboardHomePage` adalah ringkasan visual dengan sapaan, kartu hitungan statis `0`, dan quick action yang berpindah ke tab. Angka belum berasal dari API. Projects, Certificates, dan Profile adalah halaman konten masing-masing; dua halaman terakhir sekarang menampilkan placeholder. Walaupun `go_router` tercantum di dependency, routing sekarang bukan GoRouter.

### 11.2 Projects

Projects adalah satu-satunya fitur yang terhubung ke API di Flutter:

1. `ProjectsPage` mengamati `projectsProvider`.
2. Provider meminta `ProjectsRepository.getProjects()`.
3. Repository memanggil `GET /api/projects` melalui Dio.
4. Daftar JSON dipetakan menjadi `Project` dan `ProjectImage`.
5. UI menampilkan loading, error dengan aksi coba lagi, empty state, atau kartu project.

Kartu menampilkan kategori, nama, deskripsi, tanggal mulai, dan thumbnail pertama yang memiliki URL. Thumbnail menggunakan `CachedNetworkImage`, placeholder loading, serta fallback bila image gagal. Tarik untuk refresh memanggil `ref.refresh(projectsProvider.future)`.

Fitur Flutter ini hanya membaca daftar. Form/detail project, create/update/delete, pemilihan gambar, upload dan penghapusan gambar belum ada. Backend memiliki endpoint tersebut, tetapi belum dikonsumsi aplikasi.

### 11.3 Certificates dan Personal Data

`CertificatesPage` dan `PersonalDataPage` memakai `FeaturePlaceholderPage`. Keduanya hanya menampilkan judul, subtitle, ikon, dan pesan bahwa fitur siap dikembangkan. Belum ada model, repository, provider, atau request API Flutter untuk kedua fitur ini, walaupun endpoint backend sudah tersedia.

## 12. Android Device Configuration

Pada Android fisik, `127.0.0.1`/`localhost` biasanya menunjuk ke perangkat itu sendiri. Jika backend berjalan di laptop pada port 3000, gunakan ADB Reverse agar koneksi dari perangkat ke port 3000 diteruskan ke laptop.

Pastikan backend berjalan, perangkat tersambung USB, USB debugging aktif, dan `adb devices` melihat perangkat. Kemudian jalankan:

~~~powershell
adb reverse tcp:3000 tcp:3000
adb reverse --list
~~~

Command pertama membuat pemetaan port 3000 perangkat ke port 3000 komputer development; command kedua memeriksa daftar reverse mapping. Dengan pemetaan aktif, request aplikasi ke `http://127.0.0.1:3000` diteruskan ke backend lokal.

Untuk pemeriksaan dari browser perangkat, buka:

~~~text
http://127.0.0.1:3000/api/health
~~~

Response health menandakan API dapat dijangkau; endpoint itu sendiri tidak membuktikan bahwa koneksi database berfungsi. ADB Reverse hanya untuk development lokal. Production harus memakai base URL backend yang dapat diakses perangkat.

## 13. Running the Application

Dari root `portfolio_mobile`, siapkan dependency, periksa lint/analyzer, lihat perangkat, buat reverse port bila memakai perangkat fisik, lalu jalankan:

~~~powershell
flutter pub get
flutter analyze
flutter devices
adb reverse tcp:3000 tcp:3000
flutter run
~~~

| Command | Fungsi |
|---|---|
| `flutter pub get` | Mengambil versi dependency dari `pubspec.yaml`/lockfile. |
| `flutter analyze` | Menjalankan analisis statis Dart dan melaporkan masalah kode. |
| `flutter devices` | Menampilkan target Android, emulator, atau platform lain. |
| `adb reverse ...` | Menghubungkan port backend laptop ke loopback perangkat fisik. Lewati untuk emulator/target yang tidak memerlukannya. |
| `flutter run` | Build debug lalu menjalankan aplikasi pada perangkat yang dipilih. |

Base URL dapat diberikan eksplisit, sesuai `AppConfig`:

~~~powershell
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000
~~~

Backend perlu berjalan untuk request API. PostgreSQL dan konfigurasi layanan yang dibutuhkan backend juga harus siap agar operasi data server berhasil. Secara default aplikasi langsung menampilkan dashboard; request Projects berjalan ketika tab Projects dibuka.

## 14. Troubleshooting

| Gejala | Pemeriksaan / penyebab | Solusi |
|---|---|---|
| `flutter` tidak dikenali | Periksa `where.exe flutter` dan `PATH`; terminal mungkin belum memuat perubahan. | Tambahkan `<Flutter SDK>\bin` ke PATH, lalu buka terminal baru dan jalankan `flutter doctor -v`. |
| `flutter doctor` melaporkan Android SDK | Pastikan SDK Platform dan command-line/platform tools terpasang dan lokasi SDK benar. | Pilih SDK melalui Android Studio SDK Manager atau `flutter config --android-sdk <path>`, lalu jalankan `flutter doctor --android-licenses` bila diminta. |
| Kotlin incremental compilation melaporkan `this and base files have different roots`, termasuk saat plugin Android seperti `image_picker_android` dikompilasi | Pada environment development yang dicatat, project ada di drive D: sedangkan Pub Cache berada di C:, sehingga cache/build path berada pada root drive berbeda. Ini adalah masalah yang ditemukan pada environment tersebut, bukan jaminan semua setup lintas drive akan gagal. | Pindahkan Pub Cache ke drive D: untuk menyamakan root menggunakan command di bawah. Sinkronkan terminal saat ini, lalu jalankan `flutter clean` dan `flutter pub get`. Tutup/buka terminal baru bila perlu. |
| `adb` tidak dikenali | `where.exe adb` tidak menemukan executable; Platform-Tools belum terpasang/di PATH. | Instal Android SDK Platform-Tools dan tambahkan folder `platform-tools` dalam Android SDK ke PATH, kemudian buka terminal baru. |
| Perangkat Android tidak terdeteksi | Periksa kabel/data mode, `adb devices`, prompt otorisasi debugging, dan `flutter devices`. | Aktifkan USB debugging, setujui otorisasi pada perangkat, coba kabel/port data lain, lalu jalankan ulang `adb devices`. |
| Perangkat gagal mengakses backend localhost | Pada perangkat fisik localhost menunjuk perangkat; reverse mapping mungkin belum aktif atau backend tidak listening pada port yang sama. | Jalankan backend, sambungkan USB, jalankan `adb reverse tcp:3000 tcp:3000`, verifikasi dengan `adb reverse --list`, lalu buka `/api/health` di browser perangkat. |
| Projects gagal dimuat | Periksa apakah backend dan PostgreSQL hidup, dan apakah endpoint merespons dari mesin/perangkat. | Periksa `/api/health`, log backend, koneksi database, dan coba lagi pada halaman Projects. Health API hanya memeriksa API, bukan selalu database. |
| API memberi 404 atau koneksi gagal | `baseUrl` atau path mungkin salah; backend memakai prefix `/api`. | Pastikan base URL berisi host dan port saja (mis. `http://127.0.0.1:3000`), sementara repository menambah `/api/projects`. Jalankan ulang dengan `--dart-define=API_BASE_URL=...` dan pastikan reverse/akses jaringan benar. |

Command Pub Cache yang bisa disalin satu per satu:

~~~powershell
[Environment]::SetEnvironmentVariable(
    "PUB_CACHE",
    "D:\Sistem-Informasi-Tools\PubCache",
    "User"
)
$env:PUB_CACHE = [Environment]::GetEnvironmentVariable("PUB_CACHE", "User")
flutter clean
flutter pub get
~~~

Memindahkan Pub Cache menyimpan package cache/build di drive yang sama dengan project pada setup tersebut dan dapat menghindari error root path yang diamati ketika Kotlin incremental compilation menghitung lokasi file. Ini catatan troubleshooting khusus environment, bukan aturan umum Flutter/Kotlin.

## 15. Development Status

Status di bawah merujuk pada implementasi yang ditemukan di source Flutter. “Backend tersedia” tidak berarti UI Flutter telah mengintegrasikannya.

| Feature | Status | Catatan |
|---|---|---|
| Struktur Flutter dan app entry point | Ada | `main.dart` memasang `ProviderScope`; `PortfolioAdminApp` membuka Dashboard. |
| UI theme | Ada | Material 3 light theme, palet olive/netral, serta style komponen dasar. |
| Dashboard dan tab navigation | Ada, sebagian statis | Empat tab memakai `NavigationBar`/`IndexedStack`; angka ringkasan masih `0` statis. |
| API client/config | Ada, dasar | Dio dan compile-time base URL tersedia; belum ada interceptor atau auth header. |
| API integration - Projects list | Ada | GET daftar, parsing model, loading/error/empty state, refresh, thumbnail. |
| Projects CRUD | Belum diimplementasikan di Flutter | Endpoint backend tersedia; UI/repository untuk create/update/delete belum ada. |
| Certificates | Placeholder di Flutter | Backend menyediakan route CRUD dan gambar, belum dikonsumsi Flutter. |
| Personal Data | Placeholder di Flutter | Backend menyediakan route CRUD, belum dikonsumsi Flutter. |
| Authentication dan token | Belum diimplementasikan di Flutter | Backend login/JWT tersedia; tidak ada halaman login, token storage, gate, atau interceptor. |
| Upload/penghapusan gambar | Belum diimplementasikan di Flutter | Backend memiliki route multipart dan delete; package image picker ada di manifest tetapi belum dipakai. |
| Logout | Belum diimplementasikan | Belum ada sesi/token Flutter yang dapat diakhiri. |
| Routing GoRouter | Belum digunakan | Dependency tercantum; navigation aktif memakai `NavigationBar`. |

Urutan lanjutan yang mengikuti fondasi yang ada: implementasikan alur login dan penyimpanan token/interceptor; tambahkan repository/provider serta form CRUD Projects; sambungkan upload/hapus gambar; lalu bangun integrasi Certificates dan Personal Data. Setelah request mutasi tersedia, tambahkan validasi input, konfirmasi tindakan destruktif, feedback error/status, dan refresh state yang sesuai.
