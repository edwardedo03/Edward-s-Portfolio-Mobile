# Flutter Admin App

Aplikasi Flutter internal untuk melihat dan nantinya mengelola konten portfolio Edward. Aplikasi memakai NestJS REST API sebagai perantara ke PostgreSQL melalui Prisma dan ke Supabase Storage untuk file gambar. Website portfolio Next.js memakai backend yang sama untuk menampilkan konten.

> **Status berdasarkan source saat ini:** aplikasi memiliki login, penyimpanan access token beserta waktu kedaluwarsa, validasi sesi, session expiration guard, global HTTP 401 handling, logout manual, serta CRUD data Projects. Upload gambar, Certificates, dan Personal Data belum terintegrasi penuh. Pengujian runtime belum diklaim berhasil; lihat checklist testing.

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
10. [Authentication Architecture](#10-authentication-architecture)
11. [Features](#11-features)
12. [Android Device Configuration](#12-android-device-configuration)
13. [Running the Application](#13-running-the-application)
14. [Troubleshooting](#14-troubleshooting)
15. [Development Status](#15-development-status)
16. [Current Implementation Guide](#16-current-implementation-guide)
    - [Architecture dan Riverpod](#161-architecture-dan-riverpod)
    - [Authentication dan Session Expiration](#162-authentication-dan-session-expiration)
    - [Global 401 Handling](#163-global-401-handling)
    - [Projects CRUD](#164-projects-crud)
    - [API Reference dan Testing](#165-api-reference-dan-testing)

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
| Riverpod (flutter_riverpod) | Dependency injection dan state async untuk Projects serta Authentication | Digunakan |
| Dio | HTTP client untuk login dan request Projects | Digunakan |
| Cached Network Image | Menampilkan thumbnail project dari URL dengan cache | Digunakan |
| GoRouter | Routing deklaratif | Dependency tercantum, belum dipakai; navigasi sekarang memakai `NavigationBar` dan `IndexedStack` |
| Flutter Secure Storage | Penyimpanan access token dan expiry | Dipakai oleh `TokenStorage` |
| Image Picker | Memilih gambar dari perangkat | Dependency tercantum, belum dipakai; upload gambar belum tersedia |
| Intl | Format tanggal | Dipakai oleh form Projects untuk menampilkan dan mengirim tanggal |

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

Project saat ini juga mencantumkan `cupertino_icons` dan `flutter_lints`. `flutter_lints` dipakai sebagai konfigurasi lint development. `go_router` dan `image_picker` ada di manifest tetapi belum dipakai oleh source Flutter; navigasi memakai `NavigationBar`/`IndexedStack`, sementara pemilihan dan upload gambar belum dibuat.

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
│   │       └── providers/projects_provider.dart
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
  home: const AuthGate(),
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

Timeout membatasi waktu menunggu koneksi, response, dan pengiriman request. Interceptor `onRequest` mengecualikan endpoint login dari Bearer token dan menambahkan token ke request lain bila tersedia. `onError` menangani 401 bertoken secara global, dengan pengecualian login; rincian ada di bagian Authentication dan Global 401 Handling.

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

`ProjectsRepository` menjalankan GET, POST, PATCH, dan DELETE lewat Dio, lalu memetakan JSON daftar project menjadi `Project`. Repository menjadi tempat operasi data sehingga UI tidak perlu mengurus path endpoint dan konversi JSON.

Operasi detail dan upload gambar belum tersedia pada repository Flutter. Create, update, dan delete sudah digunakan dari form/kartu Projects.

### 8.5 Provider (Riverpod)

Dalam aplikasi ini, Flutter Admin membutuhkan daftar **Projects** dari backend NestJS. Agar data itu bisa tampil, beberapa bagian bekerja bersama: `AppConfig` memberi alamat backend, Dio mengirim HTTP request, `ProjectsRepository` mengambil dan mengubah response menjadi model, Riverpod menyediakan dependency serta state asynchronous, lalu `ProjectsPage` menampilkan hasilnya.

Bayangkan Provider sebagai tempat yang mencatat **cara menyediakan sesuatu** bagi bagian lain aplikasi. Seperti loket yang tahu ke mana harus mengambil barang dan menyerahkan barangnya, Provider tahu cara membuat atau menyediakan nilai yang diminta. Nilai yang keluar—misalnya object Dio atau object `ProjectsRepository`—itulah yang dipakai kode berikutnya.

Jadi, Provider **bukan** object Repository, **bukan** Dio, dan **bukan** function yang menjalankan GET. Provider adalah mekanisme Riverpod untuk menyediakan dependency atau state. `ref.watch()` meminta nilai yang disediakan Provider sekaligus mendaftarkan ketergantungan: bila nilai dependency berubah atau Provider di-refresh, consumer terkait dapat diperbarui.

`main.dart` membungkus aplikasi dengan `ProviderScope`, sehingga widget seperti `ProjectsPage` dapat mengakses Provider Riverpod.

~~~mermaid
flowchart TD
    A[AppConfig.apiBaseUrl] -->|base URL| B[dioProvider]
    B -->|menghasilkan object Dio| C[projectsRepositoryProvider]
    C -->|menghasilkan object ProjectsRepository| D[ProjectsRepository.getProjects]
    D -->|Dio mengirim GET /api/projects| E[NestJS Backend]
    E -->|mengirim JSON response| D
    D -->|Project.fromJson| F[List<Project>]
    F --> G[projectsProvider: Future dan AsyncValue]
    G -->|ref.watch| H[ProjectsPage]
    H --> I[Daftar Projects di UI]
~~~

Panah dari repository ke backend menunjukkan operasi network yang dilakukan oleh Dio milik Repository. `projectsProvider` tidak menjalankan HTTP GET sendiri: ia memanggil `repository.getProjects()` dan mengelola Future yang dikembalikan.

#### A. `dioProvider`: menyediakan Dio

Implementasi aktual di `lib/core/network/api_client.dart`:

~~~dart
final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );
});
~~~

- `Provider<Dio>` menyatakan bahwa Provider ini menyediakan nilai bertipe `Dio`.
- Callback menerima `ref`, alat Riverpod untuk membaca Provider lain bila diperlukan.
- `Dio(BaseOptions(...))` membuat object Dio dengan pengaturan default.
- `baseUrl` mengambil alamat dari `AppConfig.apiBaseUrl`, agar client tahu host backend untuk menggabungkan path endpoint seperti `/api/projects`.
- Timeout dan header disetel satu kali di sini. Repository yang memakai `dioProvider` memperoleh client dengan konfigurasi yang sama, tanpa menyalin pengaturan HTTP ke setiap fitur.

Kalau fitur lain kelak memakai Dio, Provider ini bisa menjadi sumber client bersama. Saat ini integrasi aktif yang dibahas di sini adalah daftar Projects.

#### B. `projectsRepositoryProvider`: menyediakan Repository

Kode aktual dari `lib/features/projects/presentation/providers/projects_provider.dart`:

~~~dart
final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  final dio = ref.watch(dioProvider);

  return ProjectsRepository(dio);
});
~~~

Baris demi baris:

1. `Provider<ProjectsRepository>` menyatakan nilai yang akan disediakan bertipe `ProjectsRepository`.
2. `ref.watch(dioProvider)` meminta nilai yang disediakan `dioProvider`. Variabel `dio` berisi **object Dio**, bukan kode Provider.
3. `ProjectsRepository(dio)` membuat object Repository dengan Dio tersebut.
4. `return` menyerahkan object `ProjectsRepository` itu sebagai nilai dari Provider.

Dengan kata lain, `projectsRepositoryProvider` adalah definisi cara membuat Repository, sedangkan `ProjectsRepository(dio)` adalah object hasilnya. Provider itu sendiri bukan Repository.

Repository Flutter menyediakan `getProjects()`, `createProject()`, `updateProject()`, dan `deleteProject()`. Endpoint detail dan image backend belum dipakai oleh aplikasi.

#### C. `projectsProvider`: mengelola pengambilan data async

Kode aktual:

~~~dart
final projectsProvider = FutureProvider<List<Project>>((ref) async {
  final repository = ref.watch(projectsRepositoryProvider);

  return repository.getProjects();
});
~~~

1. `FutureProvider<List<Project>>` menyatakan Provider ini mengelola operasi asynchronous yang hasil akhirnya berupa `List<Project>`.
2. `async` mengizinkan callback menangani operasi asynchronous dan mengembalikan Future.
3. `ref.watch(projectsRepositoryProvider)` meminta **object `ProjectsRepository` yang dihasilkan Provider pertama**, bukan kode `projectsRepositoryProvider` itu sendiri.
4. Variabel `repository` sekarang berisi object Repository. Karena itu kita dapat memanggil method miliknya.
5. `repository.getProjects()` adalah function Repository yang diminta. Repository menggunakan Dio untuk melakukan HTTP GET dan mengembalikan `Future<List<Project>>`.

Urutan tanggung jawabnya: `projectsRepositoryProvider` menyediakan Repository, `ref.watch()` mengambil object Repository, `repository` menyimpan object itu, kemudian `getProjects()` menjalankan pekerjaan pengambilan data. `projectsProvider` mengatur lifecycle Future dan state-nya; Repository yang menjalankan operasi data melalui Dio.

#### Dependency injection secara sederhana

`ProjectsRepository` membutuhkan Dio supaya dapat mengirim HTTP request. Bentuk constructor aktualnya adalah:

~~~dart
class ProjectsRepository {
  final Dio _dio;

  ProjectsRepository(this._dio);
}
~~~

Dio diberikan dari luar melalui constructor. Repository tidak wajib membuat client sendiri. Baris `return ProjectsRepository(dio);` adalah dependency injection: kode penyedia memberikan kebutuhan Repository kepadanya.

Dengan cara ini Repository tidak mengatur konfigurasi Dio sendiri, dependency bisa diganti dengan Dio berkonfigurasi lain saat testing, dan pengaturan HTTP tetap konsisten. Saat ini source memakai satu konfigurasi Dio bersama dari `dioProvider`.

#### Kenapa Repository dan FutureProvider dipisah?

Keduanya tidak wajib dipisah. Bentuk berikut juga dapat bekerja untuk satu operasi:

~~~dart
final projectsProvider = FutureProvider<List<Project>>((ref) async {
  final dio = ref.watch(dioProvider);
  final repository = ProjectsRepository(dio);

  return repository.getProjects();
});
~~~

Namun pemisahan membuat `projectsRepositoryProvider` menjadi satu tempat untuk memperoleh Repository, sementara `projectsProvider` fokus pada state asynchronous dari daftar Projects. Jika kelak Repository memiliki beberapa operasi, lebih dari satu Provider dapat memakai object Repository yang sama. Contoh ini hanya menggambarkan pola, bukan Provider operasi yang sudah tersedia sekarang:

~~~dart
final projectDetailsProvider = FutureProvider.family<Project, String>((ref, id) {
  final repository = ref.watch(projectsRepositoryProvider);
  return repository.getProject(id); // ilustrasi; method ini belum ada di source saat ini
});
~~~

Pemisahan membantu saat fitur bertambah karena aturan akses data tidak perlu dibuat ulang di setiap Provider. Namun, jangan membaca contoh `getProject()` sebagai fitur aktif: Repository Flutter saat ini hanya menyediakan `getProjects()`.

#### Aplikasi bisa berjalan tanpa Provider?

Bisa. Provider bukan syarat mutlak agar Flutter dapat berkomunikasi dengan backend. Halaman dapat membuat Dio dan Repository sendiri lalu mengelola loading, error, dan data dengan `setState`. Contoh berikut hanya ilustrasi konsep, bukan implementasi aktual halaman ini:

~~~dart
class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  late final ProjectsRepository repository;
  List<Project> projects = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    final dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
    repository = ProjectsRepository(dio);
    loadProjects();
  }

  Future<void> loadProjects() async {
    try {
      final result = await repository.getProjects();
      if (!mounted) return;
      setState(() {
        projects = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
~~~

| Pendekatan | Yang dilakukan |
|---|---|
| Tanpa Provider | Halaman membuat Dio dan Repository, memanggil request, lalu mengelola loading/error/data manual dengan `setState`. Ini sah dan dapat berjalan, tetapi halaman memegang lebih banyak tanggung jawab. |
| Dengan Provider | Provider menyediakan dependency; `FutureProvider` mempublikasikan state async; halaman mengamati hasilnya. Dependency dan UI menjadi lebih mudah dipakai serta dirawat bersama ketika aplikasi berkembang. |

Provider menambah pola dan konsep yang perlu dipahami. Untuk contoh kecil, pengelolaan manual mungkin cukup. Di aplikasi ini, pemisahan sudah dipakai agar konfigurasi client, akses data, state request, dan tampilan tidak menumpuk di satu halaman.

### 8.6 Future dan state asynchronous

| Bentuk | Arti |
|---|---|
| `List<Project>` | Kumpulan object `Project` yang sudah tersedia sekarang. |
| `Future<List<Project>>` | Operasi yang belum selesai; hasil akhirnya nanti berupa `List<Project>` atau error. |
| `FutureProvider<List<Project>>` | Provider Riverpod yang menjalankan/mengamati Future dan menyajikan statusnya kepada consumer. |

Pada Repository, `getProjects()` ditulis `async` karena request jaringan membutuhkan waktu. `await _dio.get(...)` menunggu response tanpa membekukan UI. Sesudah itu repository memetakan setiap item JSON dengan `Project.fromJson(...)`, lalu menghasilkan daftar object. `Project.fromJson()` juga mengubah setiap JSON gambar menjadi `ProjectImage`.

Selama Future belum selesai, Riverpod menampilkan `AsyncLoading`. Jika sukses, state menjadi `AsyncData<List<Project>>`; jika gagal, menjadi `AsyncError` yang membawa error dan stack trace. Tipe umum ketiganya adalah `AsyncValue<List<Project>>`. `ProjectsPage` tidak perlu mengelola tiga variabel state terpisah.

### 8.7 Bagaimana data sampai ke UI

`ProjectsPage` aktual adalah `ConsumerWidget`, sehingga menerima `WidgetRef`. Di dalam `build`, baris ini mengamati Provider:

~~~dart
final projectsAsync = ref.watch(projectsProvider);
~~~

`projectsAsync` adalah nilai state asynchronous (`AsyncValue<List<Project>>`), bukan Provider itu sendiri dan belum tentu langsung berisi daftar. UI memilih tampilan untuk masing-masing status melalui `when`:

~~~dart
projectsAsync.when(
  loading: () => const Center(
    child: CircularProgressIndicator(color: AppColors.primary),
  ),
  error: (error, stackTrace) => /* UI error dan tombol coba lagi */,
  data: (projects) => /* UI daftar atau keadaan kosong */,
)
~~~

`loading` membangun indikator saat request berjalan. `error` menerima error dan stack trace; pada halaman aktual, pengguna melihat pesan gagal dan tombol **Coba lagi**, yang memanggil `ref.invalidate(projectsProvider)`. `data` menerima `List<Project>` setelah request berhasil. Pull-to-refresh pada halaman aktual memakai `ref.refresh(projectsProvider.future)` untuk memicu dan menunggu pemuatan ulang.

Alur data lengkapnya:

1. UI menjalankan `ref.watch(projectsProvider)`.
2. Riverpod menghitung `projectsProvider`; Provider itu meminta object Repository dari `projectsRepositoryProvider`.
3. `projectsProvider` memanggil `repository.getProjects()`.
4. Method Repository meminta Dio menjalankan `GET /api/projects` ke NestJS.
5. Backend mengirim JSON. Repository memetakan setiap item dengan `Project.fromJson()` menjadi `List<Project>`.
6. Future selesai dan `FutureProvider` menyajikan `AsyncData` berisi daftar tersebut.
7. Callback `data` pada `when` menerima daftar. `ProjectsPage` aktual menampilkan item melalui `ListView.separated`; `_ProjectCard` membaca nama, kategori, deskripsi, tanggal, dan thumbnail dari setiap `Project`.

| Komponen | Tanggung jawab |
|---|---|
| `AppConfig` | Menyediakan alamat backend. |
| Dio | Melakukan HTTP request. |
| `dioProvider` | Menyediakan object Dio yang sudah dikonfigurasi. |
| `ProjectsRepository` | Mengelola operasi data Projects; saat ini `getProjects()`. |
| `projectsRepositoryProvider` | Menyediakan object `ProjectsRepository`. |
| `projectsProvider` | Mengelola pengambilan daftar Projects secara asynchronous. |
| `ProjectsPage` | Menampilkan loading, error, atau data kepada pengguna. |

Perbedaan Provider biasa dan `FutureProvider`:

| Jenis | Nilai/state yang dikelola | Contoh pada aplikasi |
|---|---|---|
| `Provider<T>` | Nilai sinkron atau dependency, misalnya object yang dibuat saat diminta. Tidak mengelola status loading dari Future. | `Provider<Dio>` dan `Provider<ProjectsRepository>`. |
| `FutureProvider<T>` | Operasi asynchronous dan status loading, sukses, atau gagal dari Future. | `FutureProvider<List<Project>>`. |

#### Hal yang Sering Membingungkan

1. **Provider bukan object yang dihasilkannya.** `projectsRepositoryProvider` menjelaskan cara menyediakan Repository; nilai hasilnya adalah object `ProjectsRepository`.
2. **`ref.watch()` memberikan nilai Provider.** Pada `ref.watch(projectsRepositoryProvider)`, hasilnya adalah object Repository, bukan kode Provider.
3. **Repository yang memanggil `getProjects()`, bukan Provider.** `projectsProvider` memanggil method Repository dan mengelola Future hasil panggilan itu.
4. **Provider bukan syarat agar API berjalan.** Kode Flutter bisa membuat Dio/Repository langsung dan mengelola state sendiri, walau tanggung jawab halaman bertambah.
5. **Provider biasa berbeda dari `FutureProvider`.** Provider biasa memasok dependency sinkron; FutureProvider menangani Future beserta state loading/data/error.
6. **Dio tidak sama dengan Repository.** Dio adalah HTTP client. Repository memakai Dio untuk mengakses endpoint dan mengubah response menjadi model yang dipakai fitur.

## 9. API Integration

NestJS memasang global prefix `api` dan mendengarkan port 3000 secara default. API memakai HTTP method sesuai operasi: GET untuk membaca, POST untuk membuat/mengirim, PATCH untuk mengubah sebagian, dan DELETE untuk menghapus. Data resource biasa dikirim sebagai JSON. Upload gambar backend memakai `multipart/form-data` dengan field file bernama `file` (batas ukuran 5 MB di controller). Status HTTP menandakan hasil seperti sukses, data tidak valid, tidak terautentikasi, atau resource tidak ditemukan.

### Route backend yang ditemukan

Route berikut diperiksa pada controller NestJS. Kolom Flutter menjelaskan integrasi aktual, bukan sekadar ketersediaan endpoint di backend.

| Method | Endpoint | Akses backend | Pemakaian Flutter saat ini |
|---|---|---|---|
| POST | `/api/auth/login` | Publik, rate limit 5 request/menit | Dipanggil oleh `AuthRepository` (belum diverifikasi end-to-end di sini) |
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

Route write yang memakai JWT memerlukan header `Authorization: Bearer <access_token>`. Backend memvalidasi DTO dan mengembalikan status error melalui mekanisme exception NestJS. Pada login, `LoginScreen` memetakan beberapa jenis error Dio menjadi pesan untuk pengguna; interceptor juga menangani 401 bertoken secara global, kecuali request login.

## 10. Authentication Architecture

> Alur dan contoh kode pada beberapa subbagian berikut berasal dari versi dokumentasi sebelumnya. Source kini menggunakan expiry timestamp, `SessionExpirationGuard`, `SessionEvents`, dan global 401 handling. Untuk implementasi saat ini, rujuk [Current Implementation Guide](#16-current-implementation-guide).

### 1. Overview

Dashboard admin berisi tindakan yang mengubah data portfolio. Login dipakai untuk memastikan siapa admin yang meminta perubahan. NestJS menerima kredensial melalui `POST /api/auth/login`, mencari admin berdasarkan email, memeriksa password terhadap hash Argon2, lalu mengembalikan JWT access token jika cocok. Flutter menyimpan token melalui `flutter_secure_storage`; Dio membaca token itu dan menambahkannya pada request yang memerlukan autentikasi.

Kode login dan session handling Flutter sudah tersedia. Status ketersediaan kode bukan bukti bahwa seluruh alurnya telah diuji end-to-end; checklist manual di bagian terkini belum dicentang sebagai hasil test.

~~~mermaid
flowchart TD
    A[Admin] --> B[LoginPage: form]
    B -->|callback onLogin| C[LoginScreen]
    C -->|login(email, password)| D[AuthController]
    D -->|memanggil login| E[AuthRepository]
    E -->|POST /api/auth/login| F[Dio]
    F --> G[NestJS AuthController]
    G --> H[AuthService: validasi credentials]
    H -->|accessToken| E
    E -->|menyimpan token| I[TokenStorage]
    I --> J[(Flutter Secure Storage)]
    D -->|hasil dan state| C
    C -->|invalidate authSessionProvider| L[AuthGate]
    L[AuthGate saat startup atau login sukses] --> M[authSessionProvider]
    M -->|TokenStorage.isSessionValid| I
    M -->|valid| K[SessionExpirationGuard + DashboardPage]
    M -->|token tidak ada| C
~~~

Pada startup, `AuthGate` membaca session tersimpan untuk memilih dashboard atau login. Setelah login baru sukses, `LoginScreen` menginvalidasi `authSessionProvider`; `AuthGate` membaca ulang status dan memilih halaman. Dashboard dibungkus `SessionExpirationGuard`.

| Komponen | Tanggung jawab |
|---|---|
| `LoginPage` | Menampilkan form dan menerima input email/password. |
| `LoginScreen` | Menghubungkan tampilan login ke state dan tindakan `AuthController`. |
| `AuthRepository` | Mengirim request login, membaca token dari response, dan menyimpannya. |
| `AuthController` | Mengatur proses login/logout beserta state asynchronous-nya. |
| `AuthGate` | Memilih halaman awal berdasarkan keberadaan token saat sesi diperiksa. |
| `TokenStorage` | Menyimpan, membaca, memeriksa keberadaan, dan menghapus access token. |
| Provider | Menyediakan dependency dan state agar bagian aplikasi dapat mengaksesnya. |

Setiap komponen menjawab pertanyaan berbeda: tampilan meminta input, screen menghubungkan UI dan controller, controller mengatur urutan, repository melakukan pekerjaan data, storage menyimpan token, dan AuthGate memilih halaman awal.

### 2. Authentication Components

#### LoginPage: tampilan form

`LoginPage` adalah widget UI `StatefulWidget`. Ia menyimpan keadaan lokal form dan password visibility, tetapi tidak tahu URL API atau cara mengirim HTTP. Pemisahan ini membuat tampilan dapat fokus pada input dan feedback.

- `_emailController` dan `_passwordController` membaca teks dari masing-masing `TextFormField`. Controller ini milik form UI, bukan `AuthController` Riverpod.
- `_formKey` adalah `GlobalKey<FormState>` yang dipasang pada `Form`. `_handleLogin()` memanggil `validate()` sebelum meneruskan kredensial.
- Validator email memeriksa apakah input kosong dan cocok dengan pola email sederhana. Validator password hanya memastikan tidak kosong. Validasi backend tetap menjadi batas validasi sebenarnya.
- Field email menggunakan keyboard email dan menghapus spasi tepi dengan `.trim()` sebelum dikirim. Password tidak di-trim agar karakter yang memang dimasukkan tetap terjaga.
- Field password memakai `obscureText: _obscurePassword`. Ikon suffix mengubah boolean itu melalui `setState`, sehingga teks dapat ditampilkan/disembunyikan.
- Saat `isLoading` true, field dan tombol dinonaktifkan; tombol mengganti label dengan `CircularProgressIndicator`.
- Bila `errorMessage` tersedia dan tidak kosong, halaman menampilkan kotak pesan error.
- `dispose()` menutup kedua `TextEditingController` ketika widget dibuang agar resource controller tidak tertinggal.

Bagian akhir `_handleLogin()`:

~~~dart
await widget.onLogin(
  _emailController.text.trim(),
  _passwordController.text,
);
~~~

`onLogin` adalah function yang diterima LoginPage melalui constructor. LoginPage hanya menjalankannya setelah form lolos validasi; LoginPage tidak perlu mengetahui apakah implementasinya memakai Controller, Repository, atau layanan lain.

#### LoginScreen: penghubung tampilan dan Riverpod

`LoginScreen` bukan halaman login kedua. Ia adalah `ConsumerWidget` yang menyusun satu `LoginPage` sambil menghubungkannya ke Riverpod. Pembagian ini menjaga LoginPage tetap berfokus pada tampilan dan LoginScreen berfokus pada integrasi state serta tindakan.

Implementasi aktual secara ringkas:

~~~dart
return LoginPage(
  isLoading: authState.isLoading,
  errorMessage: errorMessage,
  onLogin: (email, password) async {
    final success = await ref
        .read(authControllerProvider.notifier)
        .login(email, password);

    if (!success || !context.mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const DashboardPage()),
    );
  },
);
~~~

Loading dan error mengalir dari state Controller menuju props `LoginPage`. Callback mengalir ke arah sebaliknya: ketika pengguna menekan Sign In, LoginPage menjalankan callback yang diberikan LoginScreen.

### 3. AuthRepository

`AuthRepository` menjadi tempat kerja komunikasi data authentication. Ia menerima `Dio` dan `TokenStorage` melalui constructor. Ini berarti client HTTP dan penyimpanan tidak perlu dibuat di dalam method login.

Potongan implementasi aktual:

~~~dart
final response = await _dio.post(
  '/api/auth/login',
  data: {'email': email, 'password': password},
);

final data = Map<String, dynamic>.from(response.data as Map);
final token = data['accessToken'] as String?;

if (token == null || token.isEmpty) {
  throw const FormatException(
    'Access token tidak ditemukan dalam response.',
  );
}

await _tokenStorage.saveAccessToken(token);
~~~

`POST` digunakan karena login mengirim data kredensial ke server untuk diproses, bukan meminta resource dengan query GET. Body JSON berisi `email` dan `password`. Backend mengembalikan object berisi `accessToken`, `tokenType`, dan `expiresIn`; Flutter mengambil `accessToken`, memeriksa bahwa nilainya tidak kosong, lalu menyimpannya.

Repository tidak mengatur indikator loading dan tidak memilih halaman. Jika request atau parsing gagal, error diteruskan ke Controller lewat mekanisme exception. Controller mengubah state dan LoginScreen menyiapkan pesan UI. `logout()` pada Repository saat ini hanya menghapus token lokal; tidak ada endpoint logout server atau refresh token yang dipakai.

### 4. AuthController

Controller dapat dipahami sebagai **pengatur proses atau tindakan aplikasi**. Pada login, ia menandai proses sedang berjalan, meminta Repository melakukan login, lalu menandai hasil berhasil atau gagal. Ia tidak membuat HTTP request sendiri.

Contoh implementasi aktual:

~~~dart
Future<bool> login(String email, String password) async {
  state = const AsyncLoading<void>();

  try {
    final repository = ref.read(authRepositoryProvider);
    await repository.login(email, password);
    state = const AsyncData<void>(null);
    return true;
  } catch (error, stackTrace) {
    state = AsyncError<void>(error, stackTrace);
    return false;
  }
}
~~~

Baris demi baris:

1. `Future<bool>` berarti function berjalan asynchronous dan kelak memberi hasil boolean.
2. `state = const AsyncLoading<void>()` memberi tahu consumer bahwa login sedang berlangsung.
3. `try` memulai bagian yang mungkin gagal.
4. `ref.read(authRepositoryProvider)` meminta object Repository tanpa berlangganan perubahan nilainya. Controller hanya memerlukan Repository untuk tindakan login ini.
5. `await repository.login(...)` menunggu request dan penyimpanan token selesai.
6. Jika berhasil, state berubah menjadi `AsyncData<void>(null)` dan method mengembalikan `true`.
7. Jika ada error, `catch` menangkap error beserta stack trace, state menjadi `AsyncError<void>`, dan method mengembalikan `false`.

Ada dua cara hasil disampaikan: state `AsyncValue<void>` memberi tahu UI tentang loading/error; nilai return `true` atau `false` memberi tahu callback LoginScreen apakah boleh meneruskan tindakan setelah `await`. `void` berarti state sukses tidak membawa data login tambahan.

Controller tidak wajib ada di setiap aplikasi. UI dapat langsung memanggil Repository dan mengelola state sendiri, tetapi Controller membantu ketika ada beberapa tindakan, beberapa tampilan yang perlu state sama, atau urutan proses menjadi lebih rumit.

| `AuthController` | `AuthRepository` |
|---|---|
| Mengatur urutan login/logout. | Mengirim HTTP POST login. |
| Mengatur state loading/data/error. | Membaca access token dari response. |
| Menangani sukses/gagal untuk alur UI. | Menyimpan atau menghapus token. |
| Menyediakan method tindakan. | Menjalankan operasi data melalui Dio dan TokenStorage. |

### 5. Riverpod Authentication Providers

Provider bisa dianalogikan seperti loket yang tahu cara menyediakan sesuatu. Provider bukan object yang disediakannya. `ref.watch(provider)` meminta nilai sekaligus mengawasi dependency; `ref.read(provider)` meminta nilai tanpa berlangganan perubahan.

#### `authRepositoryProvider`

~~~dart
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);

  return AuthRepository(
    dio: dio,
    tokenStorage: tokenStorage,
  );
});
~~~

`Provider<AuthRepository>` berarti nilai yang disediakan adalah dependency sinkron bertipe `AuthRepository`. Repository membutuhkan Dio untuk mengirim request dan TokenStorage untuk menyimpan token. Masing-masing `ref.watch()` mengambil object hasil Provider terkait; kemudian `AuthRepository(...)` membuat object Repository dan mengembalikannya.

Jadi, `authRepositoryProvider` adalah definisi cara menyediakan Repository. `AuthRepository(dio: ..., tokenStorage: ...)` adalah object yang dihasilkan.

#### `authControllerProvider`

~~~dart
final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);
~~~

- `AsyncNotifierProvider<NotifierT, StateT>` menghubungkan class notifier dengan tipe state asynchronous yang dipublikasikan.
- `AuthController` adalah class buatan aplikasi yang berisi method `login()` dan `logout()`.
- `AuthController extends AsyncNotifier<void>` berarti class itu mewarisi kemampuan `AsyncNotifier` dan state data suksesnya bertipe `void`.
- `AsyncNotifier` adalah class dasar Riverpod untuk state async yang dapat berubah lewat beberapa tindakan. Ia memberi `state` dan `ref`.
- `AuthController.new` adalah constructor tear-off: referensi ke constructor yang Provider gunakan untuk membuat Controller.
- `build()` wajib di-override untuk menginisialisasi state notifier. Di implementasi ini ia `Future<void>` dan tidak melakukan pemuatan awal.
- UI mengamati state dengan `ref.watch(authControllerProvider)` dan mengakses object Controller untuk tindakan dengan `ref.read(authControllerProvider.notifier)`.

Tiga istilahnya jangan disatukan: `AsyncNotifier` adalah class dasar, `AuthController` adalah class aplikasi yang mewarisinya, dan `AsyncNotifierProvider` adalah Provider yang membuat/menyediakan Controller serta state-nya.

#### `authSessionProvider`

~~~dart
final authSessionProvider = FutureProvider<bool>((ref) async {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return tokenStorage.hasAccessToken();
});
~~~

Pemeriksaan secure storage asynchronous, sehingga Provider ini berupa `FutureProvider<bool>`. Hasil `bool` hanya menjawab apakah string token tersedia dan tidak kosong. Ia **tidak** memeriksa signature atau masa berlaku JWT dan tidak meminta backend memvalidasi token. Token lama yang kedaluwarsa tetap dapat menghasilkan `true` di sini.

| Provider | Untuk apa? | Hasil yang diakses consumer |
|---|---|---|
| `authRepositoryProvider` | Menyediakan Repository dengan dependency Dio dan TokenStorage. | Object `AuthRepository`. |
| `authControllerProvider` | Menyediakan Controller dan state proses authentication. | `AsyncValue<void>` serta notifier. |
| `authSessionProvider` | Memeriksa keberadaan token lokal. | `AsyncValue<bool>`. |

Ketiganya tidak berarti ada tiga HTTP request. Dua Provider pertama menyuplai object dan state tindakan; pemeriksaan session hanya membaca secure storage. HTTP request login terjadi ketika `AuthRepository.login()` dipanggil.

~~~mermaid
flowchart LR
    A[authRepositoryProvider] -->|Dio + TokenStorage| B[AuthRepository]
    C[authControllerProvider] -->|membuat| D[AuthController]
    D -->|ref.read| A
    E[authSessionProvider] -->|ref.watch| F[tokenStorageProvider]
    F --> G[TokenStorage.hasAccessToken]
    D --> H[AsyncValue<void>]
    E --> I[AsyncValue<bool>]
~~~

### 6. AsyncNotifier and AsyncValue

`AsyncNotifier` cocok ketika state asynchronous perlu diubah oleh beberapa tindakan, misalnya login dan logout. `FutureProvider` lebih langsung untuk menjalankan satu Future dan mengekspos hasilnya.

Analogi sederhana: `AsyncNotifier` seperti petugas loket yang punya beberapa tombol tindakan dan papan status. `AuthController` adalah aturan kerja petugas khusus authentication. `AsyncNotifierProvider` adalah loket yang membuat petugas dan menunjukkan papan statusnya ke UI.

~~~mermaid
flowchart TD
    A[AsyncNotifierProvider<AuthController, void>] -->|membuat| B[AuthController]
    B -->|extends| C[AsyncNotifier<void>]
    B -->|mengubah| D[state: AsyncValue<void>]
    E[LoginScreen] -->|watch state| A
    E -->|read .notifier lalu panggil login| B
~~~

`AsyncValue<T>` adalah pembungkus nilai async bertipe `T`: nilainya belum siap, gagal, atau selesai. `FutureProvider<bool>` menghasilkan `AsyncValue<bool>` karena saat pemeriksaan token berlangsung, belum ada nilai boolean final untuk diberikan. Dengan cara ini UI bisa menggambar loading dan error, bukan hanya nilai akhir.

### 7. AsyncLoading, AsyncData, AsyncError dan `.when()`

Ketiganya adalah kondisi dari `AsyncValue`, seperti status pesanan: sedang diproses, selesai, atau gagal.

| Status | Makna | Contoh login |
|---|---|---|
| `AsyncLoading` | Proses sedang berlangsung. | Request login sedang diproses. |
| `AsyncData` | Proses selesai dan memiliki nilai. | Login selesai; state `void` memakai `null`. |
| `AsyncError` | Proses gagal dan menyimpan error. | Kredensial salah atau server tidak dapat dijangkau. |

Di Controller, `state` adalah nilai yang dikelola `AsyncNotifier`:

~~~dart
state = const AsyncLoading<void>();
state = const AsyncData<void>(null);
state = AsyncError<void>(error, stackTrace);
~~~

`void` berarti tidak ada payload data yang perlu disimpan pada state sukses. Karena `AsyncData<T>` tetap menerima nilai bertipe `T`, untuk `T = void` digunakan `null`. Nilai return `true`/`false` dari `login()` tetap terpisah dari state tersebut.

AuthGate memakai `.when()` pada state session:

~~~dart
final sessionAsync = ref.watch(authSessionProvider);

return sessionAsync.when(
  loading: () => const CircularProgressIndicator(),
  error: (error, stackTrace) => const Text('Gagal memeriksa sesi'),
  data: (hasToken) {
    if (hasToken) return const DashboardPage();
    return const LoginScreen();
  },
);
~~~

`sessionAsync` punya `.when()` karena nilainya `AsyncValue<bool>`, bukan `bool` langsung. `.when()` menerima callback untuk tiga kemungkinan, tetapi callback itu bukan dijalankan bersamaan. Riverpod memilih callback yang cocok dengan kondisi saat ini. `hasToken` hanya ada di callback `data` dan berisi boolean hasil `hasAccessToken()`; true memilih Dashboard, false memilih LoginScreen.

| Penulisan | Makna |
|---|---|
| `bool` | Nilai true/false yang sudah tersedia. |
| `Future<bool>` | Nilai true/false yang akan tersedia secara asynchronous. |
| `AsyncValue<bool>` | Pembungkus kondisi loading/error/data beserta nilai boolean saat sukses. |
| `.when()` | Memilih UI/tindakan sesuai kondisi asynchronous. |

### 8. LoginPage and LoginScreen

Berikut potongan LoginScreen aktual, dengan mapping error disingkat:

~~~dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final authState = ref.watch(authControllerProvider);

  final errorMessage = authState.hasError
      ? _getErrorMessage(authState.error!)
      : null;

  return LoginPage(
    isLoading: authState.isLoading,
    errorMessage: errorMessage,
    onLogin: (email, password) async {
      final success = await ref
          .read(authControllerProvider.notifier)
          .login(email, password);

      if (!success || !context.mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    },
  );
}
~~~

1. `ref.watch(authControllerProvider)` meminta state dari Provider dan membuat LoginScreen dibangun ulang ketika state berubah. Hasilnya adalah state async Controller, bukan object Provider.
2. `authState.hasError` memeriksa apakah state saat ini memiliki error.
3. `authState.error!` memakai null assertion `!`: setelah `hasError` true, kode menyatakan error tidak null agar dapat diberikan ke `_getErrorMessage`. Operator ini bisa melempar jika asumsi null tersebut salah.
4. `condition ? valueIfTrue : valueIfFalse` adalah ternary. Contoh biasa: `isAdult ? 'Dewasa' : 'Anak'`. Di sini pesan error dipetakan jika ada error, jika tidak `null`.
5. LoginPage menerima `isLoading`, `errorMessage`, dan `onLogin`. Props itu memindahkan keadaan dan tindakan dari integrasi ke widget UI.
6. Callback adalah function yang diberikan untuk dijalankan kemudian. Seperti memberikan tombol bel yang saat ditekan memanggil petugas, LoginScreen memberikan callback; LoginPage memanggilnya saat Sign In dan tidak mengetahui isi proses login.
7. `ref.read(authControllerProvider.notifier).login(...)` dibaca dari kiri ke kanan: `ref.read()` mengambil nilai tanpa watch; `authControllerProvider` adalah Provider; `.notifier` memberi akses ke object `AuthController`; `.login()` menjalankan method-nya. `await` menunggu boolean dari Future tersebut; `success` menyimpan boolean itu.
8. `!success || !context.mounted` berarti “login gagal ATAU widget sudah tidak terpasang”. `!` di sini negasi boolean, `||` adalah OR, dan `return` menghentikan callback. `context.mounted` memastikan `BuildContext` masih aman dipakai setelah menunggu proses async.
9. Setelah sukses, kode aktual memakai `Navigator.pushReplacement()` untuk mengganti route LoginScreen dengan DashboardPage. Tombol kembali tidak kembali ke route login sebelumnya. Ini navigasi langsung, terpisah dari keputusan startup AuthGate.

`_getErrorMessage()` menerjemahkan error teknis menjadi pesan UI: HTTP 401 menjadi pesan email/password salah, 429 menjadi pesan terlalu banyak percobaan, koneksi timeout/error menjadi pesan koneksi, dan `FormatException` menampilkan pesannya. Error lain memakai pesan umum.

### 9. AuthGate and Session Management

`PortfolioAdminApp` memasang `AuthGate` sebagai `home`. `AuthGate` mengamati `authSessionProvider` karena saat aplikasi mulai ia perlu menunggu pembacaan token yang asynchronous sebelum memilih halaman.

~~~dart
final sessionAsync = ref.watch(authSessionProvider);

return sessionAsync.when(
  loading: () {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: const Center(child: CircularProgressIndicator()),
    );
  },
  error: (error, stackTrace) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: TextButton(
          onPressed: () => ref.invalidate(authSessionProvider),
          child: const Text('Coba lagi'),
        ),
      ),
    );
  },
  data: (hasToken) {
    if (hasToken) return const DashboardPage();
    return const LoginScreen();
  },
);
~~~

Cuplikan menunjukkan struktur aktual dengan isi UI error yang diringkas; file sebenarnya juga menampilkan teks `Gagal memeriksa sesi login.`. Bila pembacaan storage gagal, tombol memanggil `ref.invalidate(authSessionProvider)` untuk membuang state lama dan meminta hitung ulang. Karena AuthGate sedang mengawasi Provider itu, Riverpod menghitung ulang pemeriksaannya.

`LoginScreen` dan `AuthGate` sama-sama dapat menampilkan Dashboard karena merespons dua kejadian berbeda:

- **AuthGate** memilih halaman awal dari token yang sudah tersimpan saat sesi diperiksa (misalnya startup).
- **LoginScreen** merespons kredensial yang baru saja berhasil dikirim dan saat ini langsung menavigasi ke Dashboard.

Pada implementasi saat ini, login sukses menginvalidasi `authSessionProvider`, lalu AuthGate memilih halaman. Logout manual tersedia melalui `LogoutButton`; setelah session dihapus, provider diinvalidasi sehingga AuthGate kembali ke Login.

Pola aktif memusatkan pemilihan halaman di AuthGate: setelah login/logout atau invalidasi session, provider diperiksa kembali. Guard menangani expiry berbasis waktu, sedangkan event session menangani token yang ditolak backend.

### 10. Complete Login Flow

#### Saat aplikasi pertama kali dibuka

~~~mermaid
flowchart TD
    A[main.dart] --> B[ProviderScope]
    B --> C[PortfolioAdminApp]
    C --> D[AuthGate]
    D --> E[authSessionProvider]
    E --> F[TokenStorage.hasAccessToken]
    F --> G{Token tersedia dan tidak kosong?}
    G -->|Ya| H[DashboardPage]
    G -->|Tidak| I[LoginScreen]
    I --> J[LoginPage]
~~~

1. `main()` membungkus root app dengan `ProviderScope` agar Provider dapat dipakai di widget tree.
2. `PortfolioAdminApp` menetapkan `AuthGate` sebagai halaman awal MaterialApp.
3. AuthGate mengamati `authSessionProvider`; FutureProvider meminta TokenStorage membaca token.
4. Selama storage dibaca, AuthGate menampilkan indikator. Jika gagal, AuthGate menampilkan pesan dan tombol coba lagi.
5. Bila token tersedia dan tidak kosong, AuthGate membuat `DashboardPage`; bila tidak, ia membuat `LoginScreen`, yang membuat `LoginPage`.

Pengecekan ini hanya keberadaan token. Ia tidak menjamin token diterima backend atau belum kedaluwarsa.

#### Saat admin menekan Sign In

~~~mermaid
sequenceDiagram
    actor Admin
    participant Page as LoginPage
    participant Screen as LoginScreen
    participant Controller as AuthController
    participant Repository as AuthRepository
    participant Backend as NestJS
    participant Storage as TokenStorage

    Admin->>Page: Mengisi email dan password
    Admin->>Page: Menekan Sign In
    Page->>Page: Validasi form lokal
    Page->>Screen: Menjalankan callback onLogin
    Screen->>Controller: login(email, password)
    Controller->>Controller: State menjadi AsyncLoading
    Controller->>Repository: Memanggil login()
    Repository->>Backend: POST /api/auth/login via Dio
    Backend->>Backend: Validasi email dan password
    Backend-->>Repository: accessToken, tokenType, expiresIn
    Repository->>Storage: Menyimpan accessToken
    Storage-->>Repository: Penyimpanan selesai
    Repository-->>Controller: Future login selesai
    Controller->>Controller: State menjadi AsyncData<void>(null)
    Controller-->>Screen: Mengembalikan true
    Screen->>Page: isLoading berubah menjadi false
    Screen->>Screen: pushReplacement ke DashboardPage
~~~

Jika gagal, Dio atau parsing melempar error; Repository meneruskannya; Controller menangkapnya dan mengisi `AsyncError`; LoginScreen melihat `hasError` lalu memetakan error; LoginPage menampilkan pesan. LoginScreen tidak menavigasi saat hasilnya `false`.

### 11. JWT and Secure Token Storage

JWT adalah token bertanda tangan yang backend keluarkan setelah kredensial benar. Access token dipakai sebagai bukti autentikasi pada request berikutnya. Token bukan password: ia merupakan kredensial sementara yang tetap harus dijaga.

`TokenStorage` menggunakan package `flutter_secure_storage` dan key `access_token`. Method yang ada:

| Method | Tindakan |
|---|---|
| `saveAccessToken(token)` | Menulis token ke secure storage. |
| `readAccessToken()` | Membaca token atau `null` bila tidak ada. |
| `hasAccessToken()` | Memeriksa token ada dan tidak kosong. |
| `deleteAccessToken()` | Menghapus token lokal saat logout. |

Secure storage dipakai agar token tidak disimpan sebagai teks biasa di preferensi umum atau kode. Password tidak disimpan. Jangan hardcode token ke source. Namun, keberadaan token di storage tidak menjamin JWT masih berlaku; backend tetap otoritas validasi.

Backend mengembalikan `tokenType: Bearer`, dan Dio interceptor menyiapkan header:

~~~http
Authorization: Bearer <access_token>
~~~

Backend memasang `JwtAuthGuard` pada operasi Projects seperti POST, PATCH, DELETE, serta upload/hapus gambar. Endpoint GET daftar Projects saat ini publik menurut controller backend yang diperiksa. Tidak ada refresh token yang digunakan pada alur ini. Backend login dibatasi lima request per 60 detik.

### 12. Dio Interceptor

`dioProvider` membuat Dio dan menambahkan `InterceptorsWrapper.onRequest`. Interceptor adalah titik pemeriksaan yang berjalan sebelum request dikirim, sehingga setiap Repository tidak perlu menulis header token berulang.

Potongan aktual:

~~~dart
onRequest: (options, handler) async {
  final token = await tokenStorage.readAccessToken();

  if (token != null && token.isNotEmpty) {
    options.headers['Authorization'] = 'Bearer $token';
  }
  handler.next(options);
}
~~~

Untuk setiap request, interceptor membaca token secara asynchronous. Jika ada dan tidak kosong, ia memasang header Authorization, lalu `handler.next(options)` meneruskan request. Jika tidak ada token, request tetap diteruskan tanpa header; login tetap bisa dikirim.

Saat backend menjawab HTTP 401, source belum punya interceptor `onError` yang menghapus token atau mengarahkan pengguna kembali ke login. Karena itu token kadaluwarsa dapat terus tersimpan sampai ada penanganan lebih lanjut. Error dapat muncul pada request yang menggunakannya, tetapi sesi tidak otomatis dibersihkan.

Catatan keamanan: gunakan HTTPS untuk API produksi, jangan menyimpan password, jangan mencetak token ke log, dan tangani 401 agar sesi tidak valid tidak terus dipakai. Secure storage mengurangi paparan token pada penyimpanan umum, tetapi tidak membuat token kebal dari semua risiko perangkat.

### 13. Dart and Riverpod Syntax Explained

Tabel ini merangkum sintaks yang muncul dalam alur Authentication; detail behavior tetap mengikuti source project.

| Sintaks | Arti dan contoh dari alur |
|---|---|
| `class` | Membuat cetak biru object, misalnya `class AuthRepository`. |
| `extends` | Mewarisi class lain: `AuthController extends AsyncNotifier<void>`. |
| `@override` | Menandai implementasi ulang method induk, misalnya `build()`. |
| `Future<T>` | Hasil asynchronous bertipe `T`, misalnya `Future<bool> login(...)`. |
| `Future<void>` | Operasi asynchronous tanpa nilai data, misalnya `Future<void> logout()`. |
| `Future<bool>` | Operasi asynchronous yang akhirnya menghasilkan true/false. |
| `async` | Menandai function asynchronous: `Future<void> login(...) async`. |
| `await` | Menunggu operasi async: `await repository.login(...)`. |
| `void` | Tidak membawa nilai hasil; state controller memakai `void`. |
| `<T>` | Generic type. Contoh `Provider<AuthRepository>` menyatakan jenis nilai yang disediakan. |
| `ref.watch()` | Membaca dan berlangganan dependency/state: `ref.watch(authControllerProvider)`. |
| `ref.read()` | Membaca tanpa watch untuk aksi: `ref.read(authControllerProvider.notifier)`. |
| `.notifier` | Mengakses object notifier/controller di balik Provider. |
| `state` | Nilai async yang dikelola `AuthController`, seperti `AsyncLoading<void>()`. |
| `.when()` | Memilih callback untuk loading/error/data dari `AsyncValue`. |
| `hasError` | Boolean apakah state membawa error: `authState.hasError`. |
| `error!` | Null assertion: menyatakan `authState.error` tidak null setelah cek `hasError`. |
| `? :` | Ternary: `condition ? hasilJikaBenar : hasilJikaSalah`. |
| `||` | Logical OR; true bila minimal satu sisi true: `!success || !context.mounted`. |
| `!` | Bergantung konteks: `!success` menegasikan boolean, `error!` menyatakan nilai nullable tidak null. |
| `return` | Mengembalikan nilai atau menghentikan function: `return false` / `return`. |
| `try/catch` | Menjalankan kode yang bisa gagal dan menangani exception. |
| `context.mounted` | Memastikan widget masih terpasang sebelum memakai context setelah `await`. |
| `Navigator` | API Flutter untuk berpindah route/halaman. |
| `pushReplacement()` | Mendorong route baru sambil mengganti route sekarang; dipakai menuju Dashboard. |
| `ref.invalidate()` | Membuang state Provider dan meminta hitung ulang; jika Provider sedang di-watch, Riverpod menghitung ulang. |

### 14. Common Confusions

1. **Controller dan Repository berbeda.** Controller mengatur proses/state; Repository mengirim request, mengambil token, dan menyimpannya.
2. **Tiga Provider tidak berarti tiga request.** Repository Provider menyediakan object, Controller Provider menyediakan controller/state, session Provider membaca storage. Login HTTP hanya saat method Repository dipanggil.
3. **Provider bukan object hasilnya.** `authRepositoryProvider` adalah resep penyediaan; `ref.watch(...)` mengembalikan object `AuthRepository`.
4. **`AsyncNotifier` bukan `AsyncNotifierProvider`.** Yang pertama class dasar, yang kedua mekanisme penyedia; `AuthController` adalah class spesifik project.
5. **Loading/data/error adalah status, bukan tiga hasil bersamaan.** `AsyncValue` hanya berada pada kondisi yang sesuai saat itu.
6. **FutureProvider membungkus Future sebagai AsyncValue.** Karena Future bisa masih berjalan atau gagal, consumer perlu status selain nilai akhir.
7. **`.when()` tersedia pada AsyncValue.** Riverpod menjalankan callback yang sesuai, bukan semuanya sekaligus.
8. **LoginPage dan LoginScreen bukan dua form.** LoginPage menggambar form; LoginScreen membungkusnya dengan integrasi Riverpod.
9. **AuthGate dan LoginScreen punya pemicu berbeda.** AuthGate memilih halaman berdasarkan sesi diperiksa; LoginScreen menangani kredensial yang baru dikirim.
10. **Keduanya bisa menuju Dashboard.** Startup memakai keputusan AuthGate; login saat ini memakai `Navigator.pushReplacement` langsung.
11. **`watch` dan `read` bukan sinonim.** `watch` ikut bereaksi pada perubahan; `read` mengambil nilai untuk aksi tanpa berlangganan.
12. **`.notifier` memberi akses ke Controller.** State didapat dari Provider; method `login()` dipanggil pada notifier.
13. **`onLogin` adalah callback.** LoginPage menerima function dari LoginScreen lalu memanggilnya saat form valid dan tombol ditekan.
14. **`context.mounted` melindungi pemakaian context setelah menunggu.** Jika widget sudah dilepas, callback berhenti sebelum navigasi.
15. **`ref.invalidate()` meminta hitung ulang.** Pada AuthGate tombol coba lagi menginvalidasi session Provider yang sedang di-watch; source belum memakainya setelah login/logout.
16. **Token tersedia tidak sama dengan token valid.** `hasAccessToken()` hanya melihat ada string; backend memutuskan validitas JWT saat request terlindungi.

### 15. Implementation Status

Status di bawah menyatakan apa yang ditemukan dalam source. “Implemented” berarti kode tersedia; bukan klaim bahwa alur sudah diverifikasi end-to-end pada perangkat dan backend.

| Bagian | Status | Kondisi yang ditemukan |
|---|---|---|
| Login UI | Implemented | Form email/password, validasi lokal, show/hide password, loading, dan error message ada. |
| Login API integration | Implemented | Repository mengirim POST `/api/auth/login`; eksekusi nyata tidak diuji dalam perubahan dokumentasi ini. |
| JWT storage | Implemented | Access token disimpan/dibaca/dihapus melalui Flutter Secure Storage. |
| Dio interceptor | Implemented | `onRequest` menambahkan Bearer token kecuali login; `onError` menangani 401 bertoken dan mengecualikan login. |
| AuthController | Implemented | `build`, `login`, dan `logout` mengelola state async. |
| AuthGate | Implemented | Memilih Dashboard/Login berdasarkan token dan expiry, mendengar invalidasi session. |
| Logout action di UI | Implemented | LogoutButton meminta konfirmasi lalu menjalankan controller/repository logout. |
| Session persistence check | Implemented | Token dan timestamp expiry diperiksa; data tidak lengkap atau expired dibersihkan. |
| Token expiration handling | Implemented | Expiry disimpan sebagai Unix timestamp; guard memakai timer dan pemeriksaan lifecycle. Tidak ada refresh token. |
| HTTP 401 session handling | Implemented | Interceptor menginvalidasi sesi bertoken yang ditolak; 401 endpoint login dikecualikan. |
| Login-success navigation | Implemented | LoginScreen menginvalidasi `authSessionProvider`; AuthGate memilih Dashboard setelah session tervalidasi. |
| AuthGate sebagai pengarah halaman | Implemented | AuthGate menangani startup, login sukses, logout, expiry, dan event invalidasi 401. |
| Backend login endpoint | Implemented | NestJS memvalidasi email/password; rate limit 5 request per 60 detik; response memuat `accessToken`, `tokenType`, `expiresIn`. |
| Refresh token | Not implemented | Tidak ditemukan pada response/login flow yang diperiksa. |

Alternatif tanpa Riverpod tetap mungkin: widget dapat memiliki `bool isLoading`, `String? error`, memanggil Repository dari callback, lalu memakai `setState`. Repository tetap melakukan POST; yang berpindah ke UI adalah pengelolaan state dan wiring dependency.

Contoh pendekatan langsung berikut hanya ilustrasi, bukan kode aktual:

~~~dart
Future<void> submit() async {
  setState(() => isLoading = true);
  try {
    await repository.login(email, password);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const DashboardPage()),
    );
  } catch (e) {
    if (!mounted) return;
    setState(() => errorMessage = 'Login gagal.');
  } finally {
    if (mounted) setState(() => isLoading = false);
  }
}
~~~

Tanpa Controller/Riverpod, alurnya dapat lebih mudah dipahami untuk satu form kecil, tetapi UI menanggung pemanggilan Repository, state, error, dan navigasi. Dengan Controller dan Provider, state/tindakan terpisah dan bisa dipakai consumer lain, dengan biaya konsep serta wiring tambahan. Provider bukan syarat HTTP; ia adalah cara mengatur dependency dan state.

## 11. Features

### 11.1 Dashboard dan navigation

`DashboardPage` menampilkan empat tab melalui Material `NavigationBar`: Home, Projects, Certificates, dan Profile. Tab dipilih dengan `setState()`, sedangkan `IndexedStack` menjaga subtree halaman lain tetap terpasang ketika berpindah tab sehingga state lokalnya dapat dipertahankan.

`DashboardHomePage` adalah ringkasan visual dengan sapaan, kartu hitungan statis `0`, dan quick action yang berpindah ke tab. Angka belum berasal dari API. Projects, Certificates, dan Profile adalah halaman konten masing-masing; dua halaman terakhir sekarang menampilkan placeholder. Walaupun `go_router` tercantum di dependency, routing sekarang bukan GoRouter.

### 11.2 Projects

Projects terhubung ke API di Flutter untuk membaca dan mengelola data:

1. `ProjectsPage` mengamati `projectsProvider`.
2. Provider meminta `ProjectsRepository.getProjects()`.
3. Repository memanggil `GET /api/projects` melalui Dio; operasi form juga memakai POST, PATCH, dan DELETE.
4. Daftar JSON dipetakan menjadi `Project` dan `ProjectImage`.
5. UI menampilkan loading, error dengan aksi coba lagi, empty state, atau kartu project.

Kartu menampilkan kategori, nama, deskripsi, tanggal mulai, dan thumbnail pertama yang memiliki URL. Thumbnail menggunakan `CachedNetworkImage`, placeholder loading, serta fallback bila image gagal. Tarik untuk refresh memanggil `ref.refresh(projectsProvider.future)`.

Flutter mendukung daftar dan CRUD metadata project melalui `ProjectFormPage` dan aksi pada kartu. Detail endpoint tersendiri serta pemilihan, upload, dan penghapusan gambar belum diintegrasikan; bagian upload pada form masih placeholder.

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

Untuk memformat dan menganalisis source:

~~~powershell
dart format lib
flutter analyze
~~~

Backend perlu berjalan untuk request API. PostgreSQL dan konfigurasi layanan yang dibutuhkan backend juga harus siap agar operasi data server berhasil. Saat startup, `AuthGate` memeriksa session tersimpan: session valid membuka Dashboard, selain itu Login. Daftar Projects dimuat ketika tab Projects dibuka.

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
| API client/config | Ada | Dio memakai compile-time base URL, menambahkan Bearer token, mengecualikan login, dan menangani 401 bertoken secara global. |
| API integration - Projects list | Ada | GET daftar, parsing model, loading/error/empty state, refresh, thumbnail. |
| Projects CRUD | Ada untuk metadata | Daftar, create, edit, dan delete terhubung; project images belum diintegrasikan. |
| Certificates | Placeholder di Flutter | Backend menyediakan route CRUD dan gambar, belum dikonsumsi Flutter. |
| Personal Data | Placeholder di Flutter | Backend menyediakan route CRUD, belum dikonsumsi Flutter. |
| Authentication dan session | Diimplementasikan pada source | Login, expiry timestamp, AuthGate, expiration guard, logout, dan global 401 handling tersedia; belum dinyatakan lulus runtime testing. |
| Upload/penghapusan gambar | Belum diimplementasikan di Flutter | Backend memiliki route multipart dan delete; package image picker ada di manifest tetapi belum dipakai. |
| Logout | Diimplementasikan pada source | Logout manual memakai konfirmasi; auto logout tidak meminta konfirmasi. Keduanya menghapus seluruh session. |
| Routing GoRouter | Belum digunakan | Dependency tercantum; navigation aktif memakai `NavigationBar`. |

Pekerjaan lanjutan yang belum tersedia di Flutter adalah integrasi upload/hapus gambar, Certificates, dan Personal Data. GoRouter juga masih dependency yang belum dipakai. CRUD metadata Projects dan session handling sudah ada pada source.

> Catatan: beberapa uraian arsitektur di bagian sebelumnya menjelaskan tahap awal. Untuk status autentikasi dan Projects CRUD saat ini, gunakan panduan terkini berikut. Bagian tentang upload gambar, Certificates, Personal Data, dan GoRouter yang belum dipakai tetap berlaku.

## 16. Current Implementation Guide

Bagian ini merangkum alur yang cocok dengan source saat ini. Struktur utama tetap feature-based: tiap fitur memiliki presentation dan data layer, sedangkan `core/` menyediakan dependency lintas fitur.

### 16.1 Architecture dan Riverpod

Alur request standar adalah:

~~~mermaid
flowchart LR
  UI[UI / Page] --> Controller
  Controller --> Repository
  Repository --> Dio
  Dio --> API[Backend API]
  Repository --> Model
  Provider[Riverpod Providers] -. menyediakan dependency dan state .-> UI
  Provider -.-> Controller
~~~

- **UI / Presentation** (`features/*/presentation/pages`) menerima input dan menampilkan loading, error, atau hasil. Halaman tidak menyusun HTTP request secara langsung.
- **Controller** mengatur alur mutasi dan state. `ProjectsController` memanggil repository untuk create/update/delete. `AuthController` mengatur login/logout.
- **Repository** (`features/*/data/repositories`) memanggil Dio, memilih endpoint/method, serta mengubah response JSON menjadi model bila perlu.
- **Provider** menghubungkan dependency dan state. `projectsRepositoryProvider` menyediakan repository; `projectsProvider` mengambil daftar sebagai Future; `projectControllerProvider` menyediakan controller mutasi. Untuk auth, `authRepositoryProvider` menyediakan repository, `authControllerProvider` menyediakan notifier/controller, dan `authSessionProvider` memeriksa session.
- **Model** (`Project`, `ProjectImage`) merepresentasikan data Dart. `fromJson()` membaca key JSON lalu membentuk object bertipe. Misalnya `Project.fromJson(Map<String, dynamic>)` memetakan properti project dan mengonversi elemen `images` menjadi `ProjectImage`.
- **Core** berisi komponen lintas fitur: `AppConfig`, `dioProvider`, `TokenStorage`, dan `SessionEvents`.

`Provider<T>` menyediakan dependency sinkron, seperti Dio atau repository. `FutureProvider<T>` mengelola hasil asynchronous dan status `AsyncValue<T>`. `AsyncNotifierProvider` memasang sebuah `AsyncNotifier`, yang menyimpan state mutasi dan menyediakan method controller.

Contoh konkret: `ProjectsPage` memakai `ref.watch(projectsProvider)` agar tampilan diperbarui saat status daftar berubah. `_handleSave()` memakai `ref.read(projectControllerProvider.notifier)` untuk memanggil create/update tanpa berlangganan state di callback. `ref.invalidate(projectsProvider)` meminta daftar dihitung ulang sesudah mutasi. Saat login berhasil, `LoginScreen` menginvalidasi `authSessionProvider`, sehingga `AuthGate` mengecek kembali session.

`AsyncValue` memiliki status loading, data, dan error. Di controller, source menetapkan `AsyncLoading`, `AsyncData<void>(null)`, atau `AsyncError`. Di UI, `projectsAsync.when(...)` memilih tampilan untuk status FutureProvider. `Future` merepresentasikan hasil yang datang kemudian; `async` memungkinkan function asynchronous, dan `await` menunggu operasi seperti Dio atau secure storage tanpa memblokir UI.

`ref.watch(provider)` membaca nilai dan berlangganan perubahan. `ref.read(provider)` membaca sekali, biasanya di callback atau saat menjalankan operasi. `ref.read(provider.notifier)` mengambil controller dari notifier provider. `ref.invalidate(provider)` membuang state/provider agar mekanisme Riverpod menghitungnya kembali saat diperlukan.

### 16.2 Authentication dan Session Expiration

#### Login dan penyimpanan token

1. `LoginPage` mengumpulkan email/password. `LoginScreen` meneruskan nilai ke `AuthController.login()`.
2. Controller memanggil `AuthRepository.login()`.
3. Repository mengirim `POST /api/auth/login` melalui Dio.
4. Repository membaca `accessToken` dan `expiresIn`. Parser menerima integer/angka bulat serta string angka atau durasi bersuffix `s`, `m`, `h`, `d` (contoh `900`, `"900"`, `"15m"`). Nilai tidak valid, nol, negatif, atau terlalu besar ditolak dengan `FormatException`.
5. Expiry dihitung sebagai waktu login ditambah `expiresIn` detik (setelah suffix dikonversi), lalu `TokenStorage.saveSession()` menyimpan token dan expiry.
6. `LoginScreen` menginvalidasi `authSessionProvider`. `AuthGate` mengarahkan ke Dashboard jika pemeriksaan session mengembalikan `true`.

Flutter Secure Storage dipakai agar token tidak disimpan sebagai preferensi teks biasa. Key `access_token` berisi token; `access_token_expires_at` berisi Unix timestamp milliseconds. Unix timestamp adalah jumlah milliseconds dari epoch UTC; `DateTime.millisecondsSinceEpoch` dan `DateTime.fromMillisecondsSinceEpoch` menyimpan/membacanya secara konsisten. `deleteSession()` menghapus kedua key.

#### Validasi session dan guard

`authSessionProvider` meminta `TokenStorage.isSessionValid()`. Sesi hanya valid bila token tidak kosong, expiry dapat dibaca, dan expiry masih setelah `DateTime.now()`. Jadi keberadaan token saja tidak cukup: token lama tanpa timestamp atau token yang waktunya lewat dibersihkan dan tidak membuka Dashboard.

`SessionExpirationGuard` membungkus Dashboard di `AuthGate`. Guard menjadwalkan timer peringatan dan timer expiry. Satu menit sebelum expiry ia menampilkan dialog **Session Almost Expired** dengan pesan agar perubahan disimpan. Saat expiry tercapai, guard menjalankan logout melalui `AuthController`, menghapus sesi, dan menginvalidasi `authSessionProvider`. Logout otomatis tidak meminta konfirmasi.

Timer bukan sumber validasi tunggal karena proses aplikasi bisa ditangguhkan di background. Guard menggunakan `WidgetsBindingObserver`. Ketika aplikasi kembali dengan `AppLifecycleState.resumed`, guard membaca expiry lagi: jika sudah lewat, logout; jika masih valid, hitung ulang sisa waktu dan jadwalkan timer. Timer dan observer dibersihkan pada `dispose()`.

Logout manual menggunakan `LogoutButton`, menampilkan confirmation dialog, lalu memanggil controller/repository logout. Setelah berhasil, tombol menginvalidasi `authSessionProvider`. `AuthGate` membaca ulang hasil provider dan menampilkan Login.

#### Dio interceptor

`onRequest` berjalan sebelum request dikirim. Ia membaca token dari `TokenStorage`, lalu memasang `Authorization: Bearer <token>` bila token ada. `POST /api/auth/login` dikecualikan dan header Authorization dihapus karena endpoint itu digunakan untuk memperoleh token, bukan memakai token lama.

### 16.3 Global 401 Handling

HTTP **401 Unauthorized** berarti backend tidak menerima autentikasi request, misalnya token tidak berlaku/ditolak. Di `api_client.dart`, `onError` memeriksa 401 secara global. Tidak perlu menambah logout handling di setiap repository.

Request login `POST /api/auth/login` dikecualikan agar password salah tetap menjadi error login biasa. Request yang tidak membawa Bearer token juga tidak memicu penghapusan session.

`SessionEvents` (`core/session/session_events.dart`) menjadi penghubung antara interceptor dan UI auth. Interceptor mengirim token yang ditolak ke `invalidateIfCurrent()`. `SessionEvents` hanya menghapus session jika token tersebut masih sama dengan token di storage, lalu mengirim event stream. `AuthGate` mendengarkan `sessionInvalidationProvider`, menginvalidasi `authSessionProvider`, dan menampilkan pemberitahuan melalui root `ScaffoldMessenger` key. Karena interceptor hanya bergantung ke `SessionEvents`/`TokenStorage` dan tidak memanggil `AuthController` atau `AuthRepository`, dependency Dio tidak membentuk circular dependency dengan provider auth.

Pemeriksaan token juga mencegah race condition: jika request lama memakai token A, lalu pengguna login dan menyimpan token B, 401 dari request A dibandingkan dengan token storage. Karena tidak sama, token B tidak dihapus. Pemanggilan invalidasi yang berjalan bersamaan memakai Future yang sama; setelah sesi dihapus, 401 lain tidak lagi menemukan token cocok untuk dihapus. Request 401 tidak di-retry otomatis.

Root `ScaffoldMessenger` dipasang pada `MaterialApp` melalui `rootMessengerKey`. Dengan begitu pemberitahuan **Session Expired** dapat ditampilkan setelah AuthGate mengganti Dashboard dengan Login, tanpa menggunakan `BuildContext` halaman yang sudah dilepas.

### 16.4 Projects CRUD

#### Read

`ProjectsPage` mengamati `projectsProvider`. Provider memakai `ProjectsRepository.getProjects()`, yang mengirim `GET /api/projects`; repository memetakan setiap object JSON menggunakan `Project.fromJson()` dan `ProjectImage.fromJson()`. Halaman menampilkan loading, pesan error dan tombol retry, empty state, atau daftar kartu. Pull-to-refresh memanggil `ref.refresh(projectsProvider.future)`.

#### Create

Tombol Add Project membuka `ProjectFormPage()` tanpa project. `TextEditingController` membaca teks dari field; `_formKey` dan validator memastikan nama project wajib serta URL yang diisi valid. `_handleSave()` menutup keyboard, memvalidasi form/tanggal, merapikan input, lalu memanggil `ProjectsController.createProject()`. Repository mengirim `POST /api/projects` dengan payload project. Jika sukses, controller menginvalidasi `projectsProvider` agar daftar dimuat ulang dan form ditutup; jika gagal, halaman menampilkan error.

#### Update

Form yang sama dipakai untuk edit dengan `ProjectFormPage(project: project)`. `widget.project` adalah nilai project opsional yang dikirim oleh pemanggil. Jika ada, `initState()` mengisi controller, contohnya `project?.projectName ?? ''`: gunakan nama project bila ada, jika tidak gunakan string kosong. Tanggal awal diparse dengan `DateTime.tryParse()` agar input null/format tidak valid menghasilkan null, bukan exception.

Saat simpan, `widget.project == null` memilih create; jika ada object, form memanggil `updateProject()` dengan `widget.project!.id`. Repository mengirim `PATCH /api/projects/:id`; controller menginvalidasi `projectsProvider` setelah berhasil. TextEditingController dilepas di `dispose()` agar resource/listener controller tidak tertinggal setelah form ditutup.

#### Delete

Kartu project memiliki aksi delete. `_confirmDelete()` membuka `showDialog<bool>()`; nilai boolean membedakan pilihan **Delete** (`true`) dari **Cancel** (`false`), termasuk dialog yang ditutup tanpa konfirmasi. Request tidak dilakukan kecuali hasilnya `true`. Konfirmasi mencegah penghapusan destruktif yang tidak disengaja. Setelah konfirmasi, controller menjalankan `deleteProject(id)` dan repository mengirim `DELETE /api/projects/:id`. Controller mengatur loading/error/success dan menginvalidasi daftar setelah sukses. Kartu menampilkan SnackBar untuk hasil sukses atau error.

Upload gambar belum menjadi bagian CRUD Flutter: bagian gambar pada form masih placeholder, meskipun backend memiliki endpoint image.

### 16.5 API Reference dan Testing

Endpoint di bawah diperiksa pada controller backend; status integrasi menunjukkan pemakaian Flutter aktual.

| Method | Endpoint | Fungsi | Authentication backend | Flutter |
|---|---|---|---|---|
| POST | `/api/auth/login` | Login dan memperoleh token | Tidak | Diimplementasikan |
| GET | `/api/projects` | Daftar project | Tidak | Diimplementasikan |
| GET | `/api/projects/:id` | Detail project | Tidak | Belum dipakai |
| POST | `/api/projects` | Membuat project | JWT | Diimplementasikan |
| PATCH | `/api/projects/:id` | Memperbarui project | JWT | Diimplementasikan |
| DELETE | `/api/projects/:id` | Menghapus project | JWT | Diimplementasikan |
| GET | `/api/projects/:id/images` | Daftar gambar project | Tidak | Belum dipakai |
| POST | `/api/projects/:id/images/upload` | Upload gambar (`multipart/form-data`, field `file`) | JWT | Belum dipakai |
| DELETE | `/api/projects/:id/images/:imageId` | Hapus gambar project | JWT | Belum dipakai |

Checklist pengujian manual (belum menandakan hasil lulus):

- [ ] Login dengan kredensial benar dan verifikasi token/expiry tersimpan.
- [ ] Login dengan password salah; pastikan error login tidak menghapus session lain.
- [ ] Logout manual menghapus token dan expiry lalu kembali ke Login.
- [ ] Session valid membuka Dashboard; session tanpa expiry/expired membuka Login.
- [ ] Peringatan muncul satu menit sebelum expiry dan tidak berulang.
- [ ] Expiry saat app aktif, dibuka ulang, dan resume dari background mengeluarkan pengguna.
- [ ] Protected request 401 menghapus session dan menampilkan notifikasi sekali.
- [ ] Request publik tanpa Bearer token tidak menghapus session; login 401 tidak memicu global logout.
- [ ] Request lama dengan token A tidak menghapus token B; beberapa 401 bersamaan tidak menggandakan invalidasi.
- [ ] Create, Read, Update, dan Delete Projects serta CRUD setelah login ulang.

Format dan analisis dapat dijalankan dari root:

~~~powershell
dart format lib
flutter analyze
~~~

Environment project menetapkan Dart `^3.13.5` pada `pubspec.yaml`; Flutter SDK yang dicatat pada bagian Development Environment adalah 3.47.6 stable. Hasil command perlu dicatat terpisah setelah benar-benar berhasil dijalankan di environment developer.
