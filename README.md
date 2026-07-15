<div align="center">

# ZeFlow

**Atur saldo, budget, cash, dan riwayat pengeluaranmu langsung di smartphone.**

Aplikasi manajemen keuangan pribadi berbasis Flutter dengan antarmuka *liquid glass* dan efek *water fluid* — dirancang untuk pengguna Indonesia (Rupiah, Bahasa Indonesia).

<img src="UI%20DESAIN/1.jpeg" alt="ZeFlow — Selamat datang" width="280" />

</div>

---

## ✨ Fitur

- 💰 **Saldo, Budget & Cash** — pantau saldo, atur budget bulanan, dan kelola uang tunai.
- 🧾 **Riwayat Pengeluaran** — catat dan telusuri transaksi per minggu/bulan.
- 🔔 **Baca Transaksi Bank Otomatis** — membaca notifikasi bank untuk mencatat transaksi.
- 🪟 **Liquid Glass UI** — efek kaca cair iOS-style dengan tingkat & transparansi yang bisa diatur.
- 💧 **Water Fluid Motion** — kartu & popup muncul dengan gerakan cair yang halus.
- ⚡ **Performa Bertingkat** — level Liquid Glass berfungsi sebagai *dial* performa (rendah = ringan, tinggi = penuh efek).

## 📱 Tampilan

| Onboarding | Pengaturan Liquid Glass | Home (Reguler) |
|:---:|:---:|:---:|
| <img src="UI%20DESAIN/1.jpeg" width="230" /> | <img src="UI%20DESAIN/2.Liquid%20Glass%20Setting.jpeg" width="230" /> | <img src="UI%20DESAIN/3.Home%20Reguler.jpeg" width="230" /> |

| Home (Liquid Glass) | Dock Liquid | Riwayat |
|:---:|:---:|:---:|
| <img src="UI%20DESAIN/4.Home%20Liquid.jpeg" width="230" /> | <img src="UI%20DESAIN/5.Dock%20Liquid.jpeg" width="230" /> | <img src="UI%20DESAIN/6.Riwayat.jpeg" width="230" /> |

## 🛠️ Teknologi

- **Flutter** (Dart SDK ^3.10)
- **liquid_glass_renderer** — efek kaca cair iOS 26-style
- **google_fonts** — tipografi
- Native Android: notification listener + home widget (Kotlin)

## 🚀 Menjalankan

```bash
flutter pub get
flutter run
```

Build APK rilis:

```bash
flutter build apk --release
```

## 📂 Struktur

```
lib/
├── core/      # liquid_glass, water_fluid, colors, text_styles
├── models/    # expense, bank_transaction, zeflow_data, ...
├── pages/     # dashboard, history, settings, onboarding, ...
├── widgets/   # dock, cards, sheets, dialogs, ...
├── services/  # store (persistence), notification_bridge
└── utils/     # formatters, date_helpers
```

---

<div align="center">
<sub>ZeFlow · personal finance, fluid by design.</sub>
</div>
