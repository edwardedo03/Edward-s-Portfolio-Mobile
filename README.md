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

Kode aktual dari `lib/features/projects/presentation/provider/projects_provider.dart`:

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

Source saat ini hanya mengimplementasikan `getProjects()`. Operasi `createProject()`, `updateProject()`, dan `deleteProject()` belum tersedia di Repository Flutter, meskipun endpoint backend terkait sudah ada.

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
