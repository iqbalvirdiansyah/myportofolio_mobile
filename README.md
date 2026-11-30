# myportofolio_mobile

[![CI](https://github.com/iqbalvirdiansyah/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/iqbalvirdiansyah/myportofolio_mobile/actions/workflows/main.yaml)

Aplikasi mobile Flutter untuk portofolio pribadi **Iqbal Virdiansyah** (NPM 2506656816, PBP C). Proyek ini merupakan perluasan ekosistem portofolio ke ranah mobile dan dikembangkan bertahap setiap minggu mengikuti Tutorial & Individual Assignment PBP.

## Setup

Backend Django REST Framework: [github.com/iqbalvirdiansyah/myportofolio](https://github.com/iqbalvirdiansyah/myportofolio), di-deploy di `https://iqbal-virdiansyah-myportofolio.pws.cs.ui.ac.id` (endpoint `/api/v1/projects/` dan `/api/v1/experiences/`).

```bash
flutter pub get
# Wajib setiap kali model di lib/models/ berubah (*.g.dart tidak di-commit)
dart run build_runner build --delete-conflicting-outputs

# Android emulator + Django lokal (default API_BASE_URL = http://10.0.2.2:8000)
flutter run
# Chrome + Django lokal
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
# Terhadap backend yang sudah di-deploy
flutter run --dart-define=API_BASE_URL=https://iqbal-virdiansyah-myportofolio.pws.cs.ui.ac.id

# Pemeriksaan yang sama dengan CI
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Operasi baca (daftar dan detail) bersifat publik. Menambah atau menghapus Experience butuh login dengan akun pemilik portofolio (superuser Django), karena backend memakai permission `IsPortfolioOwnerOrEditorOrReadOnly`. CI (`.github/workflows/main.yaml`) membaca `API_BASE_URL` dari *repository variable* GitHub saat membangun APK release.

## Progres Mingguan

- **Tugas 7**: halaman menu utama (`lib/menu.dart`) dengan 3 `InfoCard` (NPM, Name, Class) dan 3 `ItemCard` berwarna unik (Lihat Proyek - biru, Tambah Proyek - hijau, Logout - merah) yang menampilkan `SnackBar` saat ditekan. Warna ditentukan lewat atribut `color` pada model `ItemHomepage`, sehingga tidak perlu percabangan `if-else`.
- **Tutorial 09**: struktur `lib/screens/` dan `lib/widgets/`, `LeftDrawer` (Home, Add Project), serta formulir Tambah Proyek.
- **Tugas 8**: formulir Tambah Edukasi (`lib/screens/education_form.dart`) dengan input Institusi, Jenjang (dropdown), Bidang Studi, Tanggal Mulai, dan Tanggal Selesai (`showDatePicker()`). Setiap input divalidasi (wajib diisi, tidak boleh hanya spasi, maksimal 100 karakter, tanggal selesai tidak boleh sebelum tanggal mulai), lalu ringkasan isian ditampilkan dalam `AlertDialog`. Formulir dapat dibuka dari kartu **Tambah Edukasi** di halaman utama (`Navigator.push()`) dan dari opsi **Add Education** di drawer.
- **Tutorial 10**: integrasi Project dengan DRF (`ApiClient`, `AuthState`, `TokenAuthentication`, `ensureLoggedIn`), model `@JsonSerializable`, dan workflow CI/CD.
- **Tugas 9**: integrasi bagian **Experience** dengan endpoint DRF `/api/v1/experiences/` dari Tugas 6:
  - Model `lib/models/experience.dart` (`@JsonSerializable(fieldRename: FieldRename.snake)`; `id`, `started_at`, dan `is_ongoing` memakai `includeToJson: false` karena ditetapkan server).
  - `ApiClient.getExperiences()` (publik), `createExperience()` dan `deleteExperience()` (header `Authorization: Token <key>`).
  - `ExperienceListScreen` (`FutureBuilder` dengan `Future` dari `initState()`, `RefreshIndicator`, kondisi loading/error + Retry/empty) dan `ExperienceDetailScreen` yang menampilkan semua field.
  - Formulir Edukasi Tugas 8 di-refactor menjadi `ExperienceFormPage`, karena backend tidak punya model Edukasi. Pembukaan dan pengirimannya melewati `ensureLoggedIn(context)`. Setelah berhasil, formulir kembali ke daftar dan daftar dimuat ulang.
  - Fitur ekstra: hapus Experience (DELETE terautentikasi + dialog konfirmasi) dari layar detail.
  - `handleAuthenticatedApiError()` di `lib/widgets/auth_guard.dart` menangani `ApiException`: status `401` menghapus sesi lalu meminta login ulang, status lain menampilkan `SnackBar`.
  - Pengujian: unit test `MockClient` untuk `ApiClient`, test model, dan widget test kondisi daftar (`test/`).
  - Navigasi: kartu **Lihat Pengalaman** dan **Tambah Pengalaman** di halaman utama, serta opsi **Experiences** dan **Add Experience** di `LeftDrawer`.

## AI Disclosure

- **Tools**: Claude Code (model Claude Sonnet).
- **Strategi prompting**: saya memberikan teks lengkap instruksi tugas, lalu meminta AI mengeksplorasi kode yang ada, menyusun rencana, dan menerapkannya dalam commit bertahap.
- **Bagian yang dibantu AI**: penambahan atribut `color` pada `ItemHomepage`, pewarnaan `ItemCard`, serta penyusunan draf jawaban pertanyaan reflektif dan README ini.
- **Keterbatasan & perbaikan manual**: AI tidak mengetahui identitas saya, sehingga NPM, nama, dan kelas saya berikan sendiri. Hasil akhir diverifikasi dengan `flutter analyze` (No issues found) dan saya meninjau jawaban reflektif agar sesuai pemahaman saya.
- **Tugas 8**: dengan Claude Code (model Claude Opus), saya meminta AI membaca kode Tutorial 09 terlebih dahulu dan menyusun rencana yang tidak berlebihan sebelum menulis kode, serta tidak melakukan commit sebelum saya meninjau hasilnya. AI membantu membuat `education_form.dart`, menambahkan kartu dan opsi drawer, menguji alur di Chrome pada lebar layar ponsel, dan menyusun draf jawaban reflektif. Keterbatasan: AI tidak mengetahui model Edukasi pada proyek web saya, sehingga saya yang memilih bagian Edukasi dan field serta batas validasinya perlu saya sesuaikan dengan model tersebut. Saya meninjau kode dan jawaban sebelum commit.
- **Tugas 9**: dengan Claude Code (model Claude Opus), saya memberikan teks lengkap tugas dan meminta rencana yang tidak berlebihan, lalu bertanya apa yang perlu ditambah untuk nilai 4. Saya meminta AI membaca repo Django terlebih dahulu dan tidak melakukan commit sebelum saya meninjau. AI membantu menulis model Experience, metode `ApiClient`, layar daftar/detail, refactor formulir, test, dan draf README beserta jawaban reflektif.

#### Keterbatasan AI & perbaikan manual (Tugas 9)

- **Asumsi bagian yang salah.** Rencana awal AI memakai Education karena formulir Tugas 8 berupa Edukasi. Setelah repo Django dibaca, ternyata backend hanya punya Project dan Experience. Saya memutuskan memakai Experience agar sesuai endpoint Tugas 6, sehingga formulir Edukasi di-refactor menjadi formulir Experience.
- **Token diabaikan oleh backend.** View `experience_list` dan `experience_detail` menimpa autentikasi dengan `@authentication_classes([SessionAuthentication])`, sehingga header `Authorization: Token` diabaikan dan POST dari Flutter akan selalu `403` walaupun token valid. Override itu dihapus agar memakai default (`TokenAuthentication` lalu `SessionAuthentication`), dan test backend untuk guest disesuaikan dari `403` menjadi `401`, sama seperti test Project.
- **Izin tulis hanya untuk pemilik.** Permission backend hanya mengizinkan superuser membuat/menghapus. Pesan `403` di aplikasi dibuat jelas ("akun ini tidak punya izin") supaya tidak membingungkan saat login dengan akun biasa.
- **Ruang lingkup.** AI menyarankan tidak memakai `very_good_analysis` karena diperkirakan memunculkan banyak lint pada kode lama, dan PATCH juga tidak dikerjakan. Sebagai gantinya ditambahkan unit/widget test.
- **Verifikasi.** `dart format`, `flutter analyze` (No issues found), `flutter test`, dan test Django lulus. Di Chrome terhadap Django lokal, AI menguji daftar, detail, dan pengalihan ke login; POST dengan token tidak valid diuji lewat `curl` dan dibalas `401`. AI tidak menguji login, tambah, hapus, dan alur `401` di aplikasi karena membutuhkan akun pemilik portofolio.

### Tugas 7

1. **Widget tree** adalah struktur hierarki seluruh widget yang membentuk UI Flutter. Setiap widget (parent) dapat memiliki satu atau banyak widget anak (child) yang ditentukan lewat properti seperti `child`/`children`. Parent memberikan constraint (ukuran) dan konteks (mis. tema) ke child, sedangkan child menentukan ukurannya dalam batas constraint tersebut dan melaporkannya ke parent. Perubahan pada suatu node menyebabkan subtree-nya dibangun ulang.

2. Widget yang digunakan:
   - `MaterialApp`: root aplikasi yang menyediakan tema, navigasi, dan konfigurasi Material.
   - `Scaffold`: kerangka dasar halaman (AppBar, body, SnackBar).
   - `AppBar`: bar judul di bagian atas halaman.
   - `Text`: menampilkan teks.
   - `Padding`: memberi jarak di sekeliling child.
   - `Column`: menyusun widget secara vertikal.
   - `Row`: menyusun widget secara horizontal (3 `InfoCard`).
   - `Center`: memusatkan child.
   - `SizedBox`: pemberi jarak/ukuran tetap.
   - `GridView.count`: menampilkan tombol menu dalam kisi 3 kolom.
   - `Card`: kartu dengan bayangan untuk `InfoCard`.
   - `Container`: pembungkus dengan lebar, padding, dan dekorasi.
   - `Material`: permukaan Material berwarna dan berborder radius untuk `ItemCard`.
   - `InkWell`: area yang dapat ditekan dengan efek ripple.
   - `Icon`: menampilkan ikon.
   - `SnackBar` dan `ScaffoldMessenger`: menampilkan pesan singkat di bagian bawah layar saat tombol ditekan.
   - `InfoCard` dan `ItemCard` (custom) serta `MyApp` dan `MyHomePage` (`StatelessWidget`).

3. `MaterialApp` membungkus aplikasi dengan fitur Material Design: tema (`ThemeData`), `home`/routes untuk navigasi, `Navigator`, lokalisasi, dan `ScaffoldMessenger`. Widget ini dijadikan root karena hampir semua widget Material (Scaffold, AppBar, SnackBar, `Theme.of(context)`) membutuhkan ancestor tersebut agar berfungsi dan tampil konsisten.

4. `StatelessWidget` tidak memiliki state yang berubah; tampilannya hanya bergantung pada konfigurasi/properti yang diberikan. `StatefulWidget` memiliki objek `State` yang dapat berubah dan memanggil `setState()` untuk membangun ulang UI. Gunakan `StatelessWidget` untuk UI statis (seperti halaman menu ini), dan `StatefulWidget` bila UI perlu berubah terhadap interaksi atau waktu (input form, counter, animasi, data async).

5. `BuildContext` adalah handle yang merepresentasikan lokasi sebuah widget di widget tree. Dengan context, widget dapat mencari ancestor/data di atasnya, misalnya `Theme.of(context)`, `MediaQuery.of(context)`, dan `ScaffoldMessenger.of(context)`. Di metode `build(BuildContext context)`, context diberikan oleh framework dan dipakai untuk mengakses tema, ukuran layar, atau menampilkan SnackBar sesuai posisi widget tersebut.

6. **Hot reload** menyuntikkan kode yang berubah ke Dart VM yang sedang berjalan dan membangun ulang widget tree tanpa menghilangkan state aplikasi. **Hot restart** memuat ulang seluruh kode dan mengatur ulang state ke awal, namun tidak perlu build ulang dari nol. Hot reload tidak cukup untuk perubahan `main()`, nilai variabel global/`static` dan initializer state, perubahan enum/jenis class, atau perubahan struktur generik; gunakan hot restart. Untuk perubahan native (`pubspec.yaml` dependensi/asset baru, konfigurasi Android/iOS, plugin, permission), perlu full restart (stop lalu `flutter run` ulang).

### Tugas 8

1. `Navigator.push()` menambahkan halaman baru di atas tumpukan (*stack*) rute, sehingga halaman sebelumnya tetap ada dan pengguna bisa kembali. `Navigator.pushReplacement()` mengganti halaman yang sedang tampil dengan halaman baru, sehingga halaman lama dihapus dari stack dan tombol kembali tidak membawa pengguna ke sana. `Navigator.pop()` menghapus halaman teratas dari stack dan kembali ke halaman di bawahnya; di formulir ini `pop()` juga dipakai untuk menutup `AlertDialog`. Kartu aksi **Tambah Edukasi** memakai `Navigator.push()`, sehingga setelah formulir terbuka pengguna dapat kembali ke halaman utama dengan tombol kembali bawaan perangkat (atau tombol back browser saat dijalankan di Chrome). Opsi **Home** di drawer memakai `Navigator.pushReplacement()` dengan `MyHomePage()`, sehingga halaman formulir diganti oleh halaman utama dan stack tidak terus bertambah setiap kali pengguna berpindah lewat drawer.

2. `Scaffold` memberi kerangka yang sama untuk setiap halaman: `appBar` di atas, `drawer` di samping, dan `body` di tengah. `AppBar` menampilkan judul halaman di posisi yang sama, sedangkan `Drawer` dibuat sekali sebagai widget `LeftDrawer` lalu dipasang di halaman utama, formulir proyek, dan formulir edukasi. Dengan begitu menu navigasi selalu sama dan perubahan cukup dilakukan di satu berkas. Contoh warna tema: `ColorScheme.fromSeed(seedColor: Colors.indigo)` di `main.dart` diambil lewat `Theme.of(context).colorScheme.primary` sebagai warna latar `AppBar` di halaman utama, lalu dipakai lagi untuk `AppBar` dan tombol **Simpan** di halaman formulir edukasi, sehingga keduanya tampil dengan warna indigo yang sama.

3. Formulir disusun sebagai satu kolom vertikal (`Column` dengan `CrossAxisAlignment.stretch`) agar setiap input memakai lebar penuh, mudah dibaca dari atas ke bawah, dan tetap rapi di layar ponsel yang sempit. `Padding` di sekitar setiap input memberi jarak yang konsisten sehingga kolom dan pesan kesalahannya tidak saling menempel. `SingleChildScrollView` membungkus seluruh kolom sehingga ketika ruang vertikal berkurang, misalnya saat papan ketik tampil atau ketika beberapa pesan kesalahan muncul sekaligus, isi formulir dapat digulir dan tidak terjadi *overflow*. Dengan begitu semua input dan tombol **Simpan** tetap dapat dijangkau.

4. `GlobalKey<FormState>` adalah kunci yang menghubungkan tombol **Simpan** dengan state widget `Form`, sehingga `_formKey.currentState` dapat diakses dari luar kolom input. Setiap `TextFormField` memiliki `validator` yang mengembalikan pesan kesalahan jika nilainya tidak valid atau `null` jika valid. Saat **Simpan** ditekan, `validate()` menjalankan semua validator, menampilkan pesan kesalahan di bawah kolom yang bermasalah, dan mengembalikan `true` hanya jika semuanya valid; dialog ringkasan hanya ditampilkan jika hasilnya `true`. Contoh nilai yang ditolak adalah Institusi yang hanya berisi spasi (`"   "`), karena validator memeriksa `value.trim().isEmpty`. Jenis input atau papan ketik tidak cukup karena hanya mengatur cara pengguna mengetik, bukan isi yang dikirim: keyboard teks tetap bisa menerima spasi saja atau teks yang terlalu panjang, dan `showDatePicker()` memastikan formatnya tanggal tetapi tidak mencegah Tanggal Selesai yang lebih awal daripada Tanggal Mulai. Aturan tersebut harus dicek oleh validator.

### Assignment 9

1. Dengan `@JsonSerializable(fieldRename: FieldRename.snake)`, konversi JSON ditulis sekali di model dan dihasilkan otomatis oleh `build_runner`, sehingga widget cukup bekerja dengan objek `Experience` yang bertipe kuat (misalnya `endedAt` bertipe `DateTime?`, bukan `dynamic`). `fieldRename.snake` memetakan `endedAt` ke `ended_at` secara konsisten, sehingga tidak ada kunci yang ditulis manual dan rawan salah ketik. Kalau memakai `Map<String, dynamic>` mentah, typo seperti `'endedAt'` atau `'end_at'` tetap lolos kompilasi; DRF akan mengabaikan kunci yang tidak dikenal dan menyimpan `ended_at = null`, sehingga pengalaman yang sudah selesai diam-diam tercatat "masih berlangsung". `@JsonKey(includeToJson: false)` pada `id`, `started_at`, dan `is_ongoing` mencegah field yang ditetapkan server ikut dikirim saat POST. Ini dicek di `test/models/experience_test.dart`, yang memastikan `toJson()` hanya berisi field yang boleh ditulis. `defaultValue` (misalnya `thumbnail` → `''`) mencegah error `null is not a subtype of String` ketika server mengirim `null` untuk field opsional.

2. `build()` bisa dipanggil berkali-kali: saat `setState`, saat tema/ukuran layar berubah, atau saat keyboard muncul. Jika `getExperiences()` dipanggil di dalam `build()`, setiap rebuild akan membuat `Future` baru. Akibatnya request HTTP terkirim berulang, `FutureBuilder` kembali ke status loading, dan bisa terjadi loop rebuild. Dengan membuat `Future` di `initState()` (yang hanya berjalan sekali), request dikirim sekali, lalu diganti secara eksplisit lewat `setState` hanya saat pengguna menarik `RefreshIndicator` atau menekan Retry. `ApiClient` melempar `ApiException` alih-alih mengembalikan `null` karena `null` tidak membawa informasi apa pun: pemanggil tidak bisa membedakan "data kosong" dari "server error" dari "token kedaluwarsa". Exception membawa `statusCode`, sehingga `handleAuthenticatedApiError()` bisa menghapus sesi khusus untuk `401` dan menampilkan pesan lain untuk `403`/`400`. Exception juga otomatis diteruskan ke `FutureBuilder` sebagai `snapshot.hasError`, sehingga kondisi error tidak bisa terlupa ditangani seperti halnya pengecekan `null` yang mudah terlewat.

3. `SessionAuthentication` menyimpan sesi di server dan mengirim *cookie* `sessionid` yang dikelola browser secara otomatis. Karena cookie selalu ikut terkirim, request yang mengubah data wajib membawa token CSRF. `TokenAuthentication` memakai token statis yang disimpan klien dan dikirim secara eksplisit lewat header `Authorization: Token <key>`. Karena tidak bergantung pada cookie, tidak ada risiko CSRF dan tidak perlu mengurus *cookie jar* atau CSRF token di aplikasi mobile. Itu sebabnya `myportfolio_mobile` memakai token: aplikasi Flutter (terutama di Android) tidak punya cookie browser, sehingga token yang disimpan di `AuthState` jauh lebih sederhana. `SessionAuthentication` tetap diaktifkan karena situs web Django (halaman HTML, AJAX, modal edit Experience dari Tugas 6, dan *browsable API*) masih memakai login berbasis sesi. Kedua kelas didaftarkan di `DEFAULT_AUTHENTICATION_CLASSES`, dan DRF mencobanya berurutan, sehingga satu endpoint melayani web dan mobile sekaligus. Pelajaran dari tugas ini: endpoint Experience sempat menimpa autentikasi dengan `SessionAuthentication` saja, sehingga token dari Flutter diabaikan dan POST selalu ditolak. Setelah override dihapus, endpoint menerima kedua metode: token yang tidak valid kini dibalas `401`, dan test sesi Django tetap lulus.

4. Job `build` memanggil reusable workflow `very_good_workflows/flutter_package.yml`. Di balik layar, workflow ini melakukan *checkout*, memasang Flutter, menjalankan `flutter pub get`, lalu menjalankan perintah `setup` kita (`dart run build_runner build --delete-conflicting-outputs`). Setelah itu ia memeriksa format (`dart format --set-exit-if-changed`), menjalankan `flutter analyze`, menjalankan `flutter test --coverage`, dan mengecek batas *coverage* (`min_coverage`, dengan `*.g.dart` dikecualikan). Job `build_apk` baru berjalan jika `build` lulus (`needs: build`). Ia memasang Flutter, menjalankan `build_runner` lagi, membangun `flutter build apk --release` dengan `--dart-define=API_BASE_URL` dari *repository variable*, lalu mengunggah APK sebagai artefak `app-release-apk` yang bisa diunduh dari halaman run GitHub Actions. Jadi APK hanya dihasilkan dari kode yang sudah lolos format, analisis, dan test. `*.g.dart` dimasukkan ke `.gitignore` karena merupakan hasil turunan dari model: sumber kebenarannya adalah `experience.dart`. Jika ikut di-commit, berkas itu bisa *out of sync* ketika model diubah tanpa menjalankan ulang `build_runner`, membuat diff dan *merge conflict* yang berisik, serta menyulitkan review. Karena CI selalu menjalankan `build_runner` sebelum analisis, test, dan build, berkas tersebut dibuat ulang dari sumber terbaru di setiap run. Hal ini sekaligus membuktikan bahwa kode yang di-commit memang bisa di-generate dengan benar.
