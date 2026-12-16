# anyglass: Progress

Terakhir diperbarui: 10 Desember 2026. Rencana lengkap ada di [anyglass-summary.md](anyglass-summary.md).

## Status

- Versi di `pubspec.yaml`: **0.1.0**, belum dipublikasikan.
- `flutter analyze` bersih; **39 tes lulus** (`flutter test`).
- `dart pub publish --dry-run`: satu peringatan, `homepage`/`repository` belum diisi.
- Diuji di: lingkungan tes Flutter (renderer Skia) dan **Pixel 7** (Impeller, Vulkan). Belum diuji di iPhone.

## Yang sudah selesai

| Bagian | Isi | File |
|---|---|---|
| Inti | `AnyGlass`, ekstensi `.glass()`, tingkat `solid` / `frosted` / `liquid` | [lib/src/core/anyglass.dart](lib/src/core/anyglass.dart) |
| Penurunan otomatis | High contrast → `solid`; di list vertikal → `solid` (kecuali `quality` diisi); glass di dalam glass → tint saja; `liquid` → `frosted` tanpa Impeller **atau di dalam scroll view** | sama |
| Card dan tombol | `.glass()` pada `Card` memindahkan margin ke luar dan mengikuti bentuk Card. Pada tombol Material, kaca membungkus bentuk 40 dp dan area sentuh 48 dp tetap ada. `OutlinedButton` tanpa rim kaca. | sama |
| Bar | `AnyGlassBar`: `.glass()` pada `AppBar` / `CupertinoNavigationBar` tetap sah sebagai app bar | [lib/src/extensions/glass_extension.dart](lib/src/extensions/glass_extension.dart) |
| Tema | `AnyGlassTheme`, `AnyGlassThemeData` (`light()`, `dark()`, `copyWith`, `lerp`) | [lib/src/theme/](lib/src/theme/) |
| Helper Material | `AnyGlass.materialTheme`, `buttonStyle`, `inputDecoration` | [lib/src/theme/material_helpers.dart](lib/src/theme/material_helpers.dart) |
| Performa | `AnyGlassScope` (satu pembacaan backdrop untuk glass bersaudara), blur dibatasi `maxBlur` 30 | [lib/src/core/anyglass.dart](lib/src/core/anyglass.dart) |
| Scroll | `AnyGlassScrollBehavior`: ganti stretch Android dengan glow atau bounce, plus peringatan di mode debug | [lib/src/core/scroll_behavior.dart](lib/src/core/scroll_behavior.dart) |
| Kontrol | `AnyGlassSwitch`, `AnyGlassSlider`, `AnyGlassSegmented`, `AnyGlassPlaceholder` | [lib/src/widgets/](lib/src/widgets/) |
| Tab bar | `AnyGlassNavigationBar`: pil melayang, lensa kaca yang bisa digeser, bayangan di luar pil | [lib/src/widgets/anyglass_navigation_bar.dart](lib/src/widgets/anyglass_navigation_bar.dart) |
| Overlay | `showAnyGlassDialog`, `AnyGlassDialog`, `AnyGlassAlertDialog`, `showAnyGlassBottomSheet`, `anyGlassSnackBar` | [lib/src/overlays/overlays.dart](lib/src/overlays/overlays.dart) |
| Shader | Refraksi tepi untuk `liquid` (eksperimental) | [shaders/anyglass_refraction.frag](shaders/anyglass_refraction.frag) |
| Contoh | Demo Android/iOS dengan latar gradient | [example/lib/main.dart](example/lib/main.dart) |
| Dokumen | README (Inggris, untuk pub.dev), CHANGELOG, LICENSE (MIT), `.pubignore` | root |

## Temuan dari pengujian di Pixel 7

Ini perlu diingat saat mengubah cara blur dibuat.

1. **Jangan pakai `TileMode.mirror`** untuk blur backdrop: membuat blur berkedip saat scroll.
2. **Jangan pakai blur *bounded*** (`ImageFilterConfig.blur(bounded: true)`): di Impeller, batasnya tertinggal di posisi paling atas list, sehingga blur terpotong setelah scroll.
3. **Yang dipakai sekarang:** `ImageFilter.blur(sigmaX, sigmaY)` biasa dengan tile mode bawaan engine, sama seperti `CupertinoNavigationBar`.
4. **`liquid` tidak boleh di dalam scroll view.** Shader butuh posisi kaca yang dihitung saat digambar, sedangkan saat scroll Flutter memakai ulang gambar lama tanpa menggambar ulang. Ini penyebab kedipan di aplikasi contoh (thumb slider).
5. **Stretch overscroll Android mematikan blur** di dalam list, termasuk `BackdropFilter` bawaan Flutter. Di Impeller, Flutter menggambar isi list ke lapisan filter terpisah selama stretch. Ini perilaku engine; solusinya `AnyGlassScrollBehavior`.
6. Halaman uji [flicker_test.dart](example/lib/flicker_test.dart) membandingkan blur plain Flutter dengan `anyglass` bagian demi bagian. Mode **9 side by side** menunjukkan keduanya identik.

## Belum diverifikasi

- [ ] Shader `liquid` di HP asli: tombol edit di tab Photo dan lensa `AnyGlassNavigationBar` saat ditekan.
- [ ] Aplikasi contoh setelah `AnyGlassScrollBehavior`: ujung atas dan bawah list tidak berkedip lagi.
- [ ] `AnyGlassNavigationBar` di HP: geser lensa, ketuk tab, mode gelap.
- [ ] iPhone (butuh Mac atau CI macOS).
- [ ] fps dengan `flutter run --profile` di Android kelas menengah.

## Langkah berikutnya

- [ ] Hapus [example/lib/flicker_test.dart](example/lib/flicker_test.dart) setelah semua kedipan dipastikan beres. File ini mengimpor file internal paket. Sudah dikecualikan dari paket lewat `.pubignore`, jadi tidak ikut dipublikasi.
- [ ] Opsional: stretch versi `anyglass` (skala dengan `Transform`) supaya list tetap meregang tanpa mematikan blur.
- [ ] Opsional: opsi agar glass di dalam glass tetap ber-blur.
- [ ] Belum dibuat jadi glass: popup menu, dropdown menu, tooltip.
- [ ] Golden test dan GIF sebelum/sesudah untuk README. (Screenshot statis sudah ada di `screenshots/`.)
- [x] Sebelum publish: `homepage`/`repository` diisi (github.com/rajuwahyudii/anyglass), `LICENSE` atas nama rajuwahyudii.
