# anyglass: Ringkasan Rencana Package

> **Glass untuk widget apa saja: Material maupun Cupertino, satu baris, ringan di Android.**

Dokumen ini merangkum konsep, posisi pasar, API inti, dan katalog semua widget yang direncanakan untuk package Flutter `anyglass`.

Data pasar dicek di pub.dev pada 9 Desember 2026.

---

## 1. Konsep

`anyglass` membuat widget yang **sudah ada** menjadi glass, tanpa memaksa developer mengganti widget mereka dengan widget baru.

```dart
import 'package:anyglass/anyglass.dart';

Card(child: Text('Hello')).glass();              // widget apa saja
AnyGlass(child: MyExistingAppBar());             // bentuk pembungkus
```

Pola ini terbukti laku di pub.dev:

| Package | Pola | Download / 30 hari |
|---|---|---|
| `flutter_animate` | `.animate()` pada widget apa saja | 1,39 juta |
| `skeletonizer` | Bungkus UI lama, otomatis jadi skeleton | 660 ribu |

## 2. Posisi dibanding package glass lain

| Package | Download / 30 hari | Pendekatan | Kelemahan yang bisa kita isi |
|---|---|---|---|
| `liquid_glass_widgets` | 179 ribu | Lebih dari 60 widget baru bergaya iOS 26/27 | Developer harus mengganti widget; fokus ke iOS |
| `liquid_glass_renderer` | 34 ribu | Renderer shader, masih prerelease | Butuh Flutter ≥ 3.47 dan Flutter GPU (preview) |
| `glassmorphism` | 14 ribu | Container frosted | Hanya container |
| `glass` | 2 ribu | `.asGlass()` | Konsepnya mirip, tapi belum populer |

**Pembeda `anyglass`:**
1. Bekerja dengan widget **Material dan Cupertino** yang sudah dipakai developer.
2. **Ringan di Android** kelas menengah, dengan fallback otomatis.
3. **Satu baris** langsung jalan, dengan default yang sudah bagus.

## 3. API inti

| API | Fungsi |
|---|---|
| `AnyGlass(child: ...)` | Primitif dasar: memburamkan latar belakang, lalu menambah tint, rim, dan highlight |
| `.glass({...})` | Ekstensi untuk semua `Widget`, pintasan dari `AnyGlass` |
| `AnyGlassTheme` / `AnyGlassThemeData` | Tema global: blur, tint, opacity, radius, rim, highlight; ada preset `.light()` dan `.dark()` |
| `AnyGlassScope` | Satu pengambilan backdrop untuk banyak glass bersaudara (penting untuk performa) |
| `AnyGlass.materialTheme(ThemeData)` | Membuat permukaan Material bawaan transparan supaya glass terlihat (lihat §5) |
| `AnyGlass.initialize()` | Opsional: memuat shader sebelum `runApp` (untuk tingkat liquid) |

**Parameter umum `AnyGlass`:** `blur`, `tint`, `tintOpacity`, `borderRadius`, `padding`, `quality`, `enabled`.

### Tingkat kualitas (`AnyGlassQuality`)

| Tingkat | Teknik | Kapan dipakai |
|---|---|---|
| `solid` | Warna opak, tanpa blur | High contrast, perangkat lemah, konten yang di-scroll |
| `frosted` (default) | `BackdropFilter` + `ImageFilter.blur` | Semua platform, Skia maupun Impeller |
| `liquid` | Fragment shader (refraksi dan lighting) | Impeller di iOS/Android, untuk elemen melayang |

Pemilihan otomatis: `liquid` dipakai jika Impeller tersedia. Jika tidak, `frosted`. Jika perangkat meminta high contrast, `solid`.

## 4. Katalog semua widget

Keterangan kolom **Cara**:
- **Bungkus**: cukup `.glass()`.
- **Gaya**: perlu menjadikan latar widget transparan (lewat `AnyGlass.materialTheme` atau style).
- **Khusus**: perlu widget `AnyGlass*` sendiri karena ada interaksi atau animasi.

Kolom **Glass?** mengikuti prinsip: glass untuk elemen melayang, opak untuk konten yang di-scroll.

### 4.1 Permukaan dan layout

| Widget | Cara | Glass? | Catatan |
|---|---|---|---|
| `Container`, `SizedBox`, `Padding` | Bungkus | Ya | Kasus paling dasar |
| `Card` (Material) | Gaya | Opsional | Set `color: transparent`, `elevation: 0` |
| `CupertinoListSection` | Gaya | Opak saat scroll | Default `solid` di dalam list |
| `Banner` / panel info | Bungkus | Ya | |

### 4.2 Navigasi

| Widget | Cara | Glass? | Catatan |
|---|---|---|---|
| `AppBar` / `SliverAppBar` | Gaya | Ya | `backgroundColor: transparent`, `extendBodyBehindAppBar: true` |
| `CupertinoNavigationBar` | Gaya | Ya | Sudah semi-transparan; ganti dengan blur `anyglass` |
| `BottomNavigationBar` / `NavigationBar` | Gaya | Ya | `extendBody: true` di `Scaffold` |
| `CupertinoTabBar` | Gaya | Ya | |
| `TabBar` | Bungkus | Ya | Indikator tetap bawaan |
| `NavigationRail` | Gaya | Ya | Untuk tablet |
| `Drawer` / `NavigationDrawer` | Gaya | Ya | |
| `BottomAppBar` | Gaya | Ya | |

### 4.3 Tombol

| Widget | Cara | Glass? | Catatan |
|---|---|---|---|
| `ElevatedButton`, `FilledButton` | Gaya | Ya | Latar dan bayangan dibuat transparan lewat `ButtonStyle` |
| `OutlinedButton`, `TextButton` | Bungkus | Ya | Latar sudah transparan |
| `IconButton` | Bungkus | Ya | Bentuk lingkaran |
| `FloatingActionButton` | Gaya | Ya | Elemen melayang, cocok untuk `liquid` |
| `SegmentedButton` | Gaya | Ya | |
| `CupertinoButton` | Bungkus | Ya | |

### 4.4 Input dan kontrol

| Widget | Cara | Glass? | Catatan |
|---|---|---|---|
| `TextField` / `TextFormField` | Gaya | Ya | `filled: false`, border transparan; fokus menampilkan rim lebih terang |
| `CupertinoTextField` | Gaya | Ya | |
| `SearchBar` / `CupertinoSearchTextField` | Gaya | Ya | |
| `Switch` / `CupertinoSwitch` | Khusus | Ya | `AnyGlassSwitch`: thumb glass yang "terangkat" saat disentuh |
| `Slider` / `CupertinoSlider` | Khusus | Ya | `AnyGlassSlider`: thumb lensa |
| `Checkbox`, `Radio` | Bungkus | Opsional | Biasanya tetap bawaan |
| `Chip` / `FilterChip` / `ChoiceChip` | Gaya | Ya | |
| `DropdownMenu` / `DropdownButton` | Gaya | Ya | Menu dropdown ikut glass (lihat §4.5) |
| `CupertinoSegmentedControl` / `CupertinoSlidingSegmentedControl` | Khusus | Ya | `AnyGlassSegmented` |

### 4.5 Overlay

| Widget | Cara | Glass? | Catatan |
|---|---|---|---|
| `AlertDialog` / `Dialog` / `CupertinoAlertDialog` | Gaya + helper | Ya | `showAnyGlassDialog()` |
| `showModalBottomSheet` / `CupertinoModalPopup` | Gaya + helper | Ya | `showAnyGlassBottomSheet()` |
| `SnackBar` | Gaya | Ya | `behavior: floating` |
| `Tooltip` | Gaya | Ya | |
| `PopupMenuButton` / `MenuAnchor` | Gaya | Ya | |
| `CupertinoActionSheet` / `CupertinoContextMenu` | Gaya | Ya | |

### 4.6 List dan konten

| Widget | Cara | Glass? | Catatan |
|---|---|---|---|
| `ListTile` / `CupertinoListTile` | Bungkus | **Opak** saat di dalam list scroll | Mode default `solid` |
| `ExpansionTile` | Bungkus | Opak | |
| `GridView` item / kartu feed | Bungkus | Opak | Glass di setiap item membebani GPU |

### 4.7 Gambar dan media

| Widget | Cara | Glass? | Catatan |
|---|---|---|---|
| Overlay di atas `Image` / `CachedNetworkImage` | Bungkus | Ya | Teks atau caption glass di atas foto |
| Placeholder saat gambar dimuat | Khusus | Ya | `AnyGlassPlaceholder`: pengganti spinner. **Tidak** mengurus cache gambar. |
| Kontrol pemutar video | Bungkus | Ya | |

## 5. Catatan teknis penting

1. **Latar opak menutupi glass.** `ElevatedButton`, `Card`, `AppBar`, dan sejenisnya menggambar warna latar sendiri. `.glass()` saja tidak cukup; latarnya harus transparan. Solusinya:
   - `AnyGlass.materialTheme(Theme.of(context))` mengembalikan `ThemeData` dengan permukaan transparan dan elevation 0.
   - Helper style per widget, misalnya `AnyGlassButtonStyle`.
2. **Glass butuh konten di belakangnya.** Di atas latar putih polos efeknya hampir tidak terlihat. Contoh di README harus memakai gambar atau gradient.
3. **Jangan menumpuk glass di atas glass.** Glass di dalam glass menghasilkan blur ganda; turunkan otomatis ke `solid` atau tint saja.
4. **Shader dari package** dideklarasikan di `pubspec.yaml` package:
   ```yaml
   flutter:
     shaders:
       - shaders/anyglass_refraction.frag
   ```
   Di aplikasi, shader dimuat dengan path `packages/anyglass/shaders/anyglass_refraction.frag`.

## 6. Performa

- Satu `AnyGlassScope` per kelompok glass bersaudara, karena setiap pengambilan backdrop itu mahal.
- Elemen di dalam list yang di-scroll default `solid`.
- Blur dibatasi (misalnya sigma ≤ 30) dan dikurangi otomatis di perangkat lemah.
- Target: 60 fps stabil di Android kelas menengah dan 120 Hz di iPhone ProMotion. Ukur dengan `flutter run --profile` di HP asli.

## 7. Aksesibilitas

- **High contrast** → otomatis `solid`.
- **Reduce motion** → animasi glass (lensa, morph) dimatikan.
- Kontras teks di atas glass minimal 4,5:1; tint dinaikkan otomatis bila perlu.
- Target sentuh minimal 44×44 pt (iOS) / 48×48 dp (Android).
- Semantics untuk VoiceOver dan TalkBack dipertahankan dari widget asli.

## 8. Struktur package

```
anyglass/
├── lib/
│   ├── anyglass.dart              # export publik
│   └── src/
│       ├── core/                  # AnyGlass, AnyGlassScope, quality, fallback
│       ├── theme/                 # AnyGlassTheme, materialTheme, preset
│       ├── extensions/            # .glass()
│       ├── widgets/               # AnyGlassSwitch, AnyGlassSlider, AnyGlassSegmented, ...
│       └── overlays/              # showAnyGlassDialog, showAnyGlassBottomSheet
├── shaders/                       # .frag (tingkat liquid)
├── example/                       # aplikasi demo Android + iOS
├── test/                          # widget test + golden test
├── README.md                      # GIF sebelum/sesudah, contoh satu baris
├── CHANGELOG.md
└── LICENSE
```

## 9. Roadmap

| Versi | Isi |
|---|---|
| **0.1** | `AnyGlass`, `.glass()`, `AnyGlassTheme`, fallback high contrast, contoh dan tes |
| **0.2** | `AnyGlass.materialTheme`, dukungan navigasi (AppBar, NavigationBar, TabBar, Cupertino bars) |
| **0.3** | Tombol dan input (style transparan, TextField, Chip, Dropdown) |
| **0.4** | Overlay (`showAnyGlassDialog`, bottom sheet, menu, SnackBar) |
| **0.5** | `AnyGlassScope` dan optimasi performa Android |
| **0.6** | Kontrol khusus (`AnyGlassSwitch`, `AnyGlassSlider`, `AnyGlassSegmented`) |
| **0.7** | Tingkat `liquid` (shader refraksi) dengan fallback otomatis |
| **1.0** | API stabil, skor pub.dev 160/160, dokumentasi lengkap |

## 10. Perintah

```bash
# Buat package dan aplikasi contoh
flutter create --template=package anyglass
cd anyglass
flutter create --platforms android,ios --project-name anyglass_example example

# Pengembangan
flutter pub get
flutter analyze
flutter test
cd example && flutter run

# Publikasi (nama tidak bisa diganti setelah publish)
dart pub publish --dry-run
dart pub publish
```

Di `example/pubspec.yaml`:

```yaml
dependencies:
  anyglass:
    path: ../
```

> iOS hanya bisa di-build di Mac dengan Xcode, atau lewat CI macOS (GitHub Actions, Codemagic).

## 11. Checklist sebelum publish

- [ ] `flutter analyze` bersih, semua tes lulus
- [ ] README dengan GIF sebelum/sesudah dan contoh satu baris
- [ ] Contoh memakai latar gambar atau gradient
- [ ] Diuji di HP Android kelas menengah dan iPhone asli
- [ ] `CHANGELOG.md`, `LICENSE`, `homepage`/`repository` di `pubspec.yaml`
- [ ] Topik pub.dev: `glass`, `glassmorphism`, `liquid-glass`, `ui`, `widget`
- [ ] `dart pub publish --dry-run` tanpa peringatan
- [ ] Nama `anyglass` masih tersedia (dicek tersedia pada 9 Desember 2026)
