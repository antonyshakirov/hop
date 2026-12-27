<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Ikon aplikasi Hop – asterisk empat garis">

# Hop

**2.6.3**

- Papan klip: daftar yang dibentangkan selalu bisa diciutkan lagi.
- Monitor: di Apple Silicon suhu prosesor berasal dari sensor inti, sama seperti di jendela pendinginan, dan grafis punya angka sendiri.
- Monitor: baris disk bisa menampilkan ruang kosong, bukan ruang terpakai.

**2.6.2**

- Wizard peluncuran pertama: “Lewati” membuka satu layar ringkasan berisi semua yang aktif, dan langkah pintasan baru punya sakelar utama sehingga tombol panel bisa dimatikan.
- Pengaturan → Otomatisasi menghubungkan agen AI (Claude Code, Codex, Cursor, VS Code, dan program lain): Hop menampilkan perintah atau blok konfigurasi siap pakai, lalu agen bisa memasang timer, menambah tugas, dan menyalakan pelacak. Berjalan lewat hopctl mcp, server MCP.
- Pelacak: ekspor riwayat sebagai CSV atau JSON.
- Pengaturan dan buku panduan punya pencarian, dan ada palet perintah.
- Perbaikan kecil: nama di rak muat di bawah ikonnya, dan jembatan agen memakai CPU lebih sedikit.

**2.6.1**

- Mode tutup menjaga Mac tetap aktif meski aplikasi lain mengizinkan tidur lagi.
- Monitor menampilkan berapa inti CPU yang sibuk, misalnya 8/10.
- Timer: saat selesai, tambahkan 5 menit dari notifikasi. Pelacak menampilkan rentetan hari aktif Anda.
- Shift-klik membuka entri papan klip, rak menerima file dan folder, dan modul yang disembunyikan kembali ke tempat semula. Di tangkapan layar, bilah pengaturan blur selalu tetap berada di layar.

**2.6.0**

- Modul prompter baru: menampilkan teks untuk dibaca di atas layar saat siaran atau presentasi.
- Perbaikan bug tutup tertutup dan pendinginan.
- Penghapus aplikasi kini bisa menghapus app dari App Store: Hop meminta kata sandi administrator, bukan Akses Disk Penuh.
- Perbaikan bug kecil lainnya.

**2.5.10**

- Mode tutup tetap aktif saat Anda membuka tutup lagi, berapa pun lamanya tertutup.

**2.5.9**

- Mode tutup tetap aktif sampai Anda mematikannya, waktunya habis, atau Mac tidur atau dimatikan.
- Menu hapus torrent muat dalam satu baris. Pemberitahuan pendinginan hanya muncul setelah mode kipas manual berakhir.

**2.5.8**

- Perintah dari agen AI selalu sampai ke Hop, meski versi uji Hop terpasang di sampingnya.

**2.5.7**

- Saat tutup ditutup dan layar mati, Awake dan sakelar tutup tidak lagi mati setelah sekitar satu setengah menit. Jika pengaman mematikan sakelar tutup, Awake tetap berjalan.

**2.5.6**

- Memulai mixer audio dan menghentikan Hop Mix tidak lagi menahan Hop. Mixer menunjukkan proses mulai sejak diklik.

**2.5.5**

- Kontrol langsung merespons saat diklik: tombol tutup layar, mode pendinginan, VPN, filter jaringan, kunci keyboard, buka saat masuk, dan menghentikan uji kecepatan. Perubahan yang ditolak kembali dengan alasannya.
- Menghapus aplikasi, mengosongkan Tong Sampah, memasang pembaruan, dan menata jendela tidak lagi menahan Hop.

**2.5.3**

- Plugin pribadi: impor berkas sendiri di pengaturan. Setiap plugin awalnya nonaktif dan meminta akses sebelum berjalan.
- Mode pendinginan diterapkan saat dipilih; monitor menampilkan mode yang sudah dikonfirmasi. Mac tanpa kipas menampilkan keterangan yang jelas.
- Sakelar tutup dan timer Awake bekerja secara terpisah.
- Arahkan penunjuk ke entri papan klip untuk melihat teks atau gambar. Pintasannya nonaktif secara bawaan.

[SDK](../plugins/sdk-v1.md) · [buat plugin sendiri](../plugins/authoring.md)

**Pendamping mungil di menu bar macOS: timer, pelacak waktu, daftar tugas,
anti-tidur, monitor sistem, riwayat clipboard, konverter file, pengelola
jendela, klien torrent ringan, tangkapan layar, menggambar di layar,
pengenalan teks, dan lainnya. Kamu menyalakan yang kamu butuhkan dan
menyebarnya di hingga empat tab pada ikon. Sekali klik – semua yang kamu
butuhkan langsung ada.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop membutuhkan 225 bintang untuk masuk ke katalog resmi Homebrew, dan setiap bintang membuatnya semakin dekat.

📣 Ikuti Hop di [Instagram](https://www.instagram.com/hop.tools/) dan [X](https://x.com/hoptools).

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

**Bahasa Indonesia** · [Deutsch](README.de.md) · [English](../../README.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/id/overview.webp" width="360" alt="Panel Hop – timer di menu bar dengan tampilan dot-matrix, preset, dan siklus kerja-istirahat">

</div>

Hop tinggal di menu bar Mac kamu dan menggantikan segenggam utilitas
kecil: timer ala Pomodoro, pelacak waktu dengan daftar tugas, pencegah
tidur ala caffeinate, monitor sistem, pengelola clipboard, konverter file
drag-and-drop, penata jendela, firewall aplikasi, dan klien torrent ringan – satu aplikasi
native yang ringan, dengan modul yang kamu pakai tersebar di hingga empat
tab pada ikon.


## Unduh

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – buka lalu seret `Hop.app` ke Applications (disarankan)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – aplikasi yang sama dalam bentuk arsip biasa (dipakai oleh pembaru bawaan); lihat [rilis terbaru](https://github.com/antonyshakirov/hop/releases/latest)
- Mirror cepat: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop ditandatangani dengan Apple Developer ID dan dinotarisasi oleh Apple,
jadi macOS membukanya seperti aplikasi lain. Kode sumbernya terbuka, dan
pembaruan bawaan diverifikasi dengan Ed25519. Membutuhkan macOS 14 atau
lebih baru.

### 2.4.6

### 2.4.5

- bar menu: pilih ruang disk, memori, baterai dan data lainnya
- pengaturan: modul dikelompokkan menurut fungsi
- panel: tinggi sesuai setiap tab

### 2.4.4

- Pelacak waktu: perbaikan pengeditan durasi tercatat dengan papan ketik.
- Kolom waktu hanya menerima angka dan titik dua. Teks petunjuk dan nilai masukan memiliki perataan yang sama.

### 2.4.3

- Torrent: file yang tidak dipilih tidak lagi dibuat atau diubah.
- Pelacak waktu: mengubah durasi sesi mempertahankan waktu mulai yang tepat.

### 2.4.1

- Klik lagi ikon bilah menu untuk menyembunyikan panel.
- Kolom angka mempertahankan masukan saat berpindah pengaturan.
- Jika hanya ada satu tab, baris pengaturan dan keluar disembunyikan. Kedua tindakan tetap tersedia di menu klik kanan ikon.

### 2.3.2

- Monitor sistem: memori dan beban grafis menyalakan penanda masalah di bilah menu, dan beban grafis punya ambang sendiri.
- Tetap bangun: sesi dan mode penutup tertutup kembali setelah pembaruan.

### 2.3.1

- Dengan dua layar, panel tetap di bilah menu saat isinya lebih tinggi dari layar.

### 2.3.0

- Hop menemukan dan menghapus sisa aplikasi yang tidak terhapus sepenuhnya.
- macOS 27: kompatibilitas ditingkatkan.
- Papan klip: klik kanan pada entri untuk menyimpannya sebagai file.
- Torrent: satu file dari torrent bisa dihapus, dan klik kanan pada baris membuka menu.
- Blokir lalu lintas: sakelar filter di jendelanya.
- Perbaikan bug dan peningkatan lainnya.

### 2.2.1

- Modul “blokir lalu lintas” tidak lagi menampilkan pemberitahuan saat filternya dimulai ulang.

### 2.2.0

- Modul baru “blokir lalu lintas”: lihat program mana yang online dan ke mana, lalu blokir satu klik seluruh program atau hanya satu alamatnya.
- Hop disesuaikan untuk macOS 27.
- Pengenalan teks: pembacaan pertama setelah pembaruan langsung cepat, dan satu pengaturan menentukan apakah jendela hasil dibuka.
- Tes kecepatan bisa dihentikan lebih awal.

### 2.1.8

- perbaikan bug

## Fitur

### Ruang

Ikon menampung hingga empat tab, dan kamu menyeret tiap modul ke tab yang
kamu mau: timer di satu, monitor di lainnya, yang jarang dibuka ke samping.
Tombol daya di samping modul mematikannya: tempatnya tetap, tapi berhenti
bekerja – tanpa pintasan, tanpa tanda, tanpa apa pun yang dikumpulkan di latar.

### Timer & siklus

Hitung mundur dot-matrix yang kamu atur dengan satu gerakan: seret
angkanya, ketik waktunya seperti di microwave, atau pilih preset. Siklus
kerja-istirahat (Pomodoro 25/5, 52/17, 90/15 – atau buatanmu sendiri),
stopwatch, kantong simpanan yang menjaga timer tetap berjalan saat kamu
mencoba timer lain, dan notifikasi selesai yang juga bisa menjeda media.
Saat hitung mundur selesai, terdengar satu bunyi dan angkanya berkedip
sampai kamu mereset.

<div align="center">
<img src="https://hop.tools/screens/id/timer.webp" width="420" alt="Hop – Timer & siklus">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Pelacak waktu & tugas

Tugas bisa dikelompokkan ke proyek, masing-masing membawa jumlahnya sendiri,
dan sakelar di atas daftar menampilkan hari ini, minggu ini, atau seluruhnya.
Tugas yang sedang berjalan menghitung sesi yang kamu jalani, dari nol; ✓ di
sampingnya menutup sesi itu dan baris kembali ke jumlah periode. Buka sebuah
tugas dan semua potongan waktunya ada di sana: ubah durasi atau waktunya,
tambahkan sesi yang tak sempat dicatat, atau hapus satu baris; koreksi manual
ada di daftar yang sama, jadi barisnya berjumlah sama dengan total di atasnya.
Kalau satu berjalan terlalu lama, sebuah spanduk mengingatkan setelah delapan
jam. Di sebelahnya ada daftar tugas terpisah, tempat yang selesai turun ke
bawah.

Beberapa tugas bisa berjalan sekaligus, dan bilah menu menampilkan jam yang
terakhir dimulai.

Klik sebuah tugas dan barisnya terbuka: teks lengkap di baris pertama,
deskripsi di bawahnya, bintang untuk favorit. Sebuah to-do juga bisa membawa
pengingat – hari, jam, dan hari-hari dalam seminggu untuk mengulanginya – dan Hop
memberi tahu saat waktunya: spanduk dengan «tunda» dan «selesai», suara, tanda di
bilah menu; masing-masing dinyalakan terpisah.

**Agen AI Anda juga bisa menambah tugas.** Daftarnya berupa berkas JSON biasa,
dan Hop membaca perubahannya saat berjalan, jadi agen – atau skrip, atau Anda
sendiri di editor teks – bisa menambahkan tugas dan melihatnya muncul. Hop juga
menjalankan perintah dari sebuah berkas dan memahami tautan `hop://`: agen yang
sama, atau sebuah Pintasan yang dibuat dari tautan itu, bisa memulai pengatur
waktu, menambah tugas berpengingat, atau membaca apa yang sedang berjalan. Lihat
[docs/automation.md](../automation.md).

<div align="center">
<img src="https://hop.tools/screens/id/tracker.webp" width="420" alt="Hop – Pelacak waktu & tugas">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### Anti-tidur

Menjaga Mac tetap terjaga dari 15 menit hingga ∞. “layar tetap menyala” juga menjaga layar tetap terang.

Tombol tutup mengaktifkan atau mematikan mode tutup tertutup secara terpisah dari Awake. tombol ini tidak memilih ∞ atau mengubah timer. kuning berarti aktif.

Saat tutup tertutup, mode mati setelah waktu tidur sistem jika tidak ada aplikasi yang menjaga Mac terjaga. macOS lalu menentukan waktu tidur; mode kipas tetap sama.

Mode ini berjalan lewat layanan latar yang diizinkan sekali di Pengaturan Sistem. layanan memulihkan tidur dan kendali kipas dengan sendirinya: saat baterai 10% tanpa daya listrik, saat macOS melaporkan panas berlebih, segera setelah Hop ditutup atau crash, dan setelah 90 detik jika Hop berhenti merespons.

Pembaruan menunggu kedua kendali dimatikan. letakkan Mac di permukaan keras dengan ventilasi baik.

<div align="center">
<img src="https://hop.tools/screens/id/awake.webp" width="420" alt="Hop – Anti-tidur">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### Monitor sistem

Beban dan suhu CPU dan GPU, memori dan swap, jaringan, disk, kesehatan
baterai, dan konsumsi daya – nilai langsung dengan grafik sparkline, ambang
warna yang kamu atur sendiri, °C/°F, dan baris uptime. Semua pembacaan datang
langsung dari macOS dan hanya diperbarui saat tabnya terbuka. Baris memori
juga memperingatkan saat banyak memori pindah ke disk, bukan hanya saat macOS
sendiri bilang sedang sesak.

<div align="center">
<img src="https://hop.tools/screens/id/system.webp" width="420" alt="Hop – Monitor sistem">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

pendinginan: otomatis / maksimum / kecepatan tetap / berdasarkan suhu. Kontrol manual tersedia di Mac kompatibel yang memiliki kipas.

Layanan yang diizinkan administrator mengontrol kipas dan melindungi sesi saat tutup tertutup.

pembaruan menunggu kedua kendali dimatikan. letakkan Mac di permukaan keras dengan ventilasi baik.

### Riwayat clipboard

100 hal terakhir yang kamu salin (hingga 300) – teks, gambar, dan file –
sekali klik untuk menyalin kembali atau menempel langsung ke aplikasi
sebelumnya. File yang disalin diingat berdasarkan namanya (beberapa sekaligus
tampil sebagai «nama +N»), dan menempel akan mengembalikan file itu sendiri.
Kata sandi dan input tersembunyi lainnya tidak pernah disimpan.

Pintasan untuk membuka riwayat mati secara default. Atur di pengaturan → pintasan. ⌘1–⌘9 menyalin hasil; tombol panah dan enter memilih dan menyalin. Escape menutup jendela.

<div align="center">
<img src="https://hop.tools/screens/id/clipboard.webp" width="420" alt="Hop – Riwayat clipboard">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### Konverter file

Jatuhkan sekumpulan gambar, PDF, video, atau audio ke panel: keluarannya JPEG,
PNG, HEIC, AVIF, dan WebP; kompresi PDF; pengecilan video HEVC dengan
perkiraan ukuran yang jujur dan langsung sebelum kamu mengonversi. Semuanya
diproses secara lokal. Video juga bisa dibingkai ulang saat dikonversi – 9:16,
4:5, persegi, atau 16:9, dipangkas, diberi bilah, atau di atas salinan
buramnya – dan kompresi punya tingkatnya sendiri, jadi ukuran yang dijanjikan
sama dengan yang keluar.

Satu tombol menyiapkan klip untuk tujuannya – reels, feed, tiktok, shorts,
atau youtube – menuliskan bingkai, resolusi, dan kompresi sesuai anjuran
platform itu sendiri, dengan bitrate hasilnya di sebelah penggeser. MKV dan
WebM dikemas ulang ke MP4 lebih dulu (macOS tidak membuka keduanya) oleh
pembantu kecil yang diunduh sekali. Dokumen Pages, Numbers, dan Keynote
diekspor secara massal oleh aplikasinya sendiri: ke PDF, atau ke docx, xlsx,
dan pptx.

Halaman web juga bisa: tempel sebuah alamat atau jatuhkan halaman tersimpan, dan
hasilnya keluar sebagai PDF, docx, Markdown, RTF, atau teks polos.

<div align="center">
<img src="https://hop.tools/screens/id/converter.webp" width="480" alt="Hop – Konverter file">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Pengelola jendela

Tata jendela ke setengah, seperempat, sepertiga, dan tengah layar dengan
sekali klik pada glyph zona atau pintasan ⌃⌥ – tanpa aplikasi tambahan.

<div align="center">
<img src="https://hop.tools/screens/id/windows.webp" width="420" alt="Hop – Pengelola jendela">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrent

Klien BitTorrent ringan di panel yang sama: jatuhkan file .torrent atau
tempel tautan magnet, pilih persis file mana yang mau diunduh – sebelum
atau bahkan selama pengunduhan – jeda, lanjutkan, dan seeding, dengan
opsi berhenti otomatis di rasio 1.0. Modul ini nonaktif secara bawaan;
saat diaktifkan, mesin open source diunduh sebagai paket kecil terpisah
(~26 MB, tanda tangannya diverifikasi) yang hanya berkomunikasi dengan
Hop lewat port lokal. Hop juga bisa menjadi aplikasi bawaan untuk file
.torrent dan tautan magnet.

<div align="center">
<img src="https://hop.tools/screens/id/torrents.webp" width="420" alt="Torrent Hop – klien BitTorrent ringan di panel menu bar">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### Arsip berkas

Baris modul membuka sebuah jendela, dan di jendela itulah berkas dijatuhkan –
⌘V juga bisa, beberapa berkas sekaligus. Yang kamu tambahkan menunggu dalam
daftar sampai kamu menekan tombol: arsip diekstrak, sisanya masuk ke satu arsip.
Hasilnya jatuh ke desktop secara bawaan, atau di sebelah aslinya, atau ke folder
mana pun yang kamu pilih. Yang didukung: zip, rar, 7z, tar, tar.gz, tar.bz2,
tar.xz, dan gz; untuk rar dan 7z, saat pertama kali dijumpai, diunduh pembantu
kecil (~6 MB) yang tanda tangannya diperiksa. Hop membuka rar tetapi tidak
pernah membuatnya – formatnya berpemilik. «Hop sebagai bawaan untuk arsip» di pengaturan hanya
menawarkan rar saat tidak ada aplikasi Apple yang menanganinya, dan dapat merebut rar
kembali dari aplikasi pihak ketiga; zip, 7z, dan format bawaan tetap di Utilitas Arsip. Ini
bekerja walau modulnya disembunyikan, dan kartunya menunjukkan keadaan asli, jadi ia tak pernah mengaku sebagai bawaan yang sudah diserahkan Finder ke aplikasi lain. Klik ganda pada arsip di Finder membukanya tepat di sebelah berkasnya, dalam jendela progres kecil tersendiri, dan kegagalan tidak meninggalkan apa pun yang tersembunyi. Berkas yang dibuka Hop membawa ikonnya sendiri dengan nama formatnya, jadi satu folder terbaca sekali lihat.

<div align="center">
<img src="https://hop.tools/screens/id/archives.webp" width="480" alt="Hop – Arsip berkas">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Dokumen

Konverter belajar dokumen: markdown → PDF yang ditata Hop sendiri, berkas Word
(.docx, .doc, .rtf) → PDF atau markdown, dan teks dari PDF sebagai markdown –
halaman pindaian dibaca oleh Vision milik Apple. Semuanya native dan offline,
tanpa paket kantor bawaan dan tanpa unduhan.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Pemilih warna

Ambil warna apa pun di layar dengan lup sistem: warnanya tinggal di daftar,
tiap baris membawa hex, rgb, dan hsl di kolomnya sendiri – klik salah satu dan
notasi itulah yang tersalin. Urutannya tak pernah berubah di bawah kursor,
berapa warna disimpan dan berapa baris tampil adalah pengaturan, dan izin rekam
layar tidak diperlukan: lup hanya mengembalikan satu warna, tidak lebih.

<div align="center">
<img src="https://hop.tools/screens/id/colors.webp" width="420" alt="Hop – Pemilih warna">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Pengenalan teks

Bingkai sebuah area layar, atau jatuhkan gambar ke jendela dan tempel satu
dengan ⌘V: teks dan kode QR di dalamnya keluar di jendela yang bisa dibaca,
disunting, dan disalin, sekaligus masuk ke riwayat papan klip. Pemenggalan
baris dipertahankan, jadi tabel atau potongan kode tetap terbaca. Pengenalannya memakai Vision
milik Apple, sepenuhnya di Mac ini.

Kalau hasilnya memuat alamat web, tombol «buka tautan» muncul: tautan dari
kode QR pada tagihan langsung terbuka di peramban, tanpa perlu ponsel. Hanya
alamat web: kode yang dipindai adalah masukan dari luar, jadi nomor telepon,
kata sandi Wi-Fi atau kartu kontak tetap teks biasa.

<div align="center">
<img src="https://hop.tools/screens/id/recognition.webp" width="480" alt="Hop – Pengenalan teks">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Tangkapan layar

Bingkai sebuah area, ambil jendela di bawah penunjuk atau seluruh layar — penyunting terbuka dengan gambarnya sudah di dalam. Tandai dengan pensil, stabilo, panah, bentuk, langkah bernomor dan teks, sembunyikan yang privat di balik buram atau mozaik — atau buramkan semuanya KECUALI yang sedang Anda tunjuk. Lalu simpan berkas atau salin ke papan klip.

Area yang sama diambil lagi dengan satu tombol, dan itulah yang dibutuhkan serangkaian tangkapan dari layar yang sama. Gambar bisa didandani untuk sebuah halaman: latar, ruang di sekelilingnya, sudut membulat, bayangan, bingkai peramban, dan tanda air Anda sendiri, berupa teks atau gambar.

<div align="center">
<img src="https://hop.tools/screens/id/shot.webp" width="480" alt="Hop – Penyunting tangkapan layar">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Menggambar di layar

Gambarlah langsung di layar saat panggilan, perekaman, atau tinjauan: pensil, stabilo lebar yang membuat teks di bawahnya tetap terbaca, panah, bentuk, dan langkah bernomor. Tinta yang memudar hilang sendiri beberapa detik setelah penunjuk diangkat, jadi tak ada yang perlu dibersihkan di tengah kalimat. Lup dan pengaburan juga bekerja di layar yang sedang berjalan: perbesar satu detail agar semua peserta panggilan melihatnya, atau tutup nama yang seharusnya tidak ada di sana.

Satu sakelar mengembalikan klik ke aplikasi di bawahnya sementara tanda tetap di layar, jadi Anda bisa terus bekerja dengan catatan di depan mata. «Simpan» dan «salin» merekam layar bersama gambarnya. Orang lain melihat tanda saat Anda berbagi seluruh layar; satu jendela yang dibagikan disusun macOS sendiri, dan tidak ada lapisan yang bisa ikut masuk ke sana.

<div align="center">
<img src="https://hop.tools/screens/id/annotate.webp" width="480" alt="Hop – Menggambar di layar">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Kunci papan ketik

Ketuk 1, 5, atau 15 menit – atau ∞ – dan seluruh papan ketik berhenti merespons,
sehingga bisa dilap tanpa mematikan Mac atau menutup layar. Penutup layar penuh
menjelaskan apa yang terjadi, dan ikon bilah menu berubah jadi papan ketik.
Empat jalan keluar: tombol di penutup, tombol di panel, membuka panel, atau
menahan esc + shift lima detik. Tekanan singkat tombol daya juga ditelan; menahannya
tetap mematikan Mac secara paksa, karena itu urusan perangkat keras.

<div align="center">
<img src="https://hop.tools/screens/id/keyboard.webp" width="480" alt="Hop – Kunci papan ketik">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Tes kecepatan

Sekali ketuk, koneksi diukur lewat networkQuality bawaan macOS terhadap server Apple – unduh, unggah, dan responsivitas, dengan hasil terakhir tersimpan di barisnya.

<div align="center">
<img src="https://hop.tools/screens/id/speed.webp" width="420" alt="Hop – Tes kecepatan">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### Ikon di bilah menu

Ikonnya membawa tanda kecil: waktu yang berjalan, penahan tidur, pengingat yang
berbunyi, titik selama VPN menyala (jingga bila tak ada lagi yang lewat), dan panah
selama torrent bergerak – berwarna atau monokrom, masing-masing bisa dimatikan.
Jendela milik Hop muncul di Dock selama terbuka, jadi satu klik mengembalikan jendela
alih-alih membuka panel, dan ikonnya pergi bersama jendela terakhir.

### Tema, pintasan, dan mode aman

Tema gelap dan terang dengan tekstur butiran film, pintasan global, jalan saat masuk, dan mode aman yang mengeluarkan aplikasi dari putaran kegagalan – semuanya di satu jendela pengaturan.

<div align="center">
<img src="https://hop.tools/screens/id/settings.webp" width="480" alt="Hop – Pengaturan">
</div>

### VPN

Semua VPN yang dikenal Mac Anda, masing-masing dengan sakelarnya, dari vendor mana
pun. Hop membaca daftarnya langsung dari pengaturan sistem: klien yang dipasang
kemarin muncul sendiri, yang dihapus menghilang. Tidak ada yang perlu ditambahkan
atau diatur di sini, dan tidak perlu menunggu dukungan untuk vendor tertentu.

Sambung dan putus tanpa membuka apa pun. Selama sebuah terowongan berdiri, titik kecil
menyala di sudut ikon bilah menu, di samping indikator lain, jadi terlihat walau panel
tertutup: hijau selama ada yang lewat, jingga ketika terowongan menyala tetapi tidak
ada yang kembali lewat sana. Sambungan yang mati diam-diam tidak lagi tampak sehat,
dan panel menandai baris yang dimaksud. Klik namanya dan jendela VPN itu terbuka
untuk saat-saat Anda membutuhkannya – memilih negara atau mengubah pengaturan – dan
setelah Anda menutupnya, Hop menutup aplikasinya lagi, jadi aplikasi itu tidak diam
di Dock dan bilah menu demi sakelar yang Anda sentuh dua kali seminggu. Sambungan
tetap ada: terowongan dipegang sistem, bukan aplikasi.

Barisnya menunjukkan apa yang dilaporkan klien itu sendiri: namanya dan, dalam
kurung, tambahan dari konfigurasi – biasanya negara. Hop tidak pernah menebak
negara dari alamat server: daftar alamat menyebut di mana rentang itu terdaftar,
bukan di mana mesinnya berada, dan negara yang salah tetapi disebut dengan yakin
lebih buruk daripada tidak menyebut negara sama sekali.

Titik itu bisa dimatikan di pengaturan; modul dan sakelarnya tetap bekerja.

<div align="center">
<img src="https://hop.tools/screens/id/vpn.webp" width="420" alt="Hop – Sakelar VPN">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Blokir lalu lintas

Lihat program mana di Mac Anda yang online, dan ke mana – lalu blokir salah satunya. Setiap program yang terhubung muncul bersama alamat yang dijangkaunya. Satu klik pada labelnya memutus seluruh program dari jaringan; buka programnya, dan satu alamat bisa diblokir sendiri – misalnya pemeriksaan lisensi, sementara sisa lalu lintasnya tetap jalan. Aturan bisa dipasang bahkan sebelum sebuah program pernah terhubung: setiap aplikasi yang terpasang tercantum di daftar, dan daftar alamat yang dimuat dari sebuah file (satu per baris, atau file hosts) diblokir untuk semua program sekaligus. Baris di panel menghitung blokir; jendela di baliknya menyimpan sisanya, dan sebuah baris tetap di tempatnya saat Anda mengubahnya.

Hop melakukan ini dengan filter jaringan yang disediakan macOS khusus untuk tugas ini, jenis yang sama dipakai LuLu dan Little Snitch. Pertama kali, macOS akan meminta Anda mengizinkannya di pengaturan sistem. Filter memutuskan pada paket pertama sebuah koneksi dan tidak pernah melihat isinya: filter memblokir seluruh server, bukan satu halaman di dalamnya, dan Hop tidak mendekripsi apa pun. Jika filter pernah berhenti, internet tetap berjalan – tidak ada yang diblokir sampai filter kembali – dan mematikan modul ini hanya menghentikan blokir Anda, bukan internet.

Modul ini aktif secara default dan tetap diam: tanpa aturan, semuanya lewat. Bertanya soal koneksi baru adalah sebuah pengaturan – saat aktif, sebuah kartu di kanan atas bertanya soal koneksi yang tidak tercakup aturan apa pun, untuk alamat itu saja atau seluruh program.

<div align="center">
<img src="https://hop.tools/screens/id/network.webp" width="560" alt="Hop – blokir lalu lintas: program, alamatnya, diizinkan dan diblokir">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### Aplikasi

Kisi berisi program yang Anda buka sepanjang hari, sekali klik tanpa mampir ke
folder Applications. Tekan + lalu pilih, atau seret dari Finder; sembilan muat dalam sebaris, sampai delapan baris.

Seret ikon untuk memindahkannya: garis kuning menunjukkan di antara ikon mana ia
akan jatuh dan yang lain bergeser seperti di layar utama. Tombol ubah memulai
goyangan, tiap ikon mendapat ✕, dan kisi bisa diberi nama sendiri; di sana pula
nama di bawah ikon bisa dimatikan kalau Anda mengenali aplikasi dari
tampilannya. Kisinya boleh sebanyak apa pun – kerja di satu ruang, sisanya di
ruang lain – masing-masing punya aplikasi sendiri.

Kisi dibuat dan dihapus di tempat Anda menyusun modul: di pengaturan atau di
tabel modul itu sendiri, di mana ✕ pada cip sebuah kisi menghapusnya untuk
selamanya. Kisi baru mulai kosong dan mengatakannya sampai Anda mengisinya.

<div align="center">
<img src="https://hop.tools/screens/id/apps.webp" width="420" alt="Hop – Kisi aplikasi">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Menghapus aplikasi

Jatuhkan aplikasi ke baris ini, atau pilih dari daftar semua yang terpasang, dan ia pergi bersama apa yang ditinggalkannya di sekitar tiga puluh tempat: application support, cache, preferensi, container, launch agents, plug-in, tanda terima pemasangan, dan selebihnya. Tiap aplikasi di daftar menunjukkan besarnya, bundel dan datanya terpisah. Aplikasi yang sudah ada di tempat sampah tetap dikenali: pengenalnya dibaca dari bundel di sana, atau disimpulkan dari sisa-sisa yang menyebut namanya.

Tidak ada yang dihapus permanen. Semuanya pindah ke tempat sampah, jadi kesalahan berharga satu pemulihan, bukan sebuah berkas; dan yang tidak diserahkan macOS disebutkan beserta alasannya, bukan dilewati diam-diam.

<div align="center">
<img src="https://hop.tools/screens/id/uninstall.webp" width="480" alt="Hop – Menghapus aplikasi beserta semua yang ditinggalkannya">
</div>

Modul yang sama merapikan tanpa menghapus apa pun: setiap aplikasi yang menyimpan cache, terbesar dulu; pemasang yang tertinggal di Unduhan, Meja, dan Dokumen; data aplikasi yang dihapus bertahun lalu; dan tempat sampah beserta ukurannya. Satu centang mengambil satu bagian penuh. Yang sengaja tidak disentuh juga didaftar – container tempat cache dan data berbagi satu folder, termasuk dua puluh gigabyte sebuah aplikasi pesan: hanya aplikasi itu yang tahu bagian mana yang bisa dibuang.

<div align="center">
<img src="https://hop.tools/screens/id/clean.webp" width="480" alt="Hop – Membersihkan cache, pemasang, sisa, dan tempat sampah">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Suara

Pilih perangkat audio dan atur volumenya. Hanya mikrofon ini yang dibisukan; aplikasi dengan mikrofon lain tidak terpengaruh

Merekam hingga 10 detik. Hentikan lalu dengarkan. Rekaman tetap di memori sampai jendela ini ditutup. Default mengikuti perangkat yang dipilih di macOS.

Mulai mixer untuk mengatur setiap aplikasi secara terpisah. tiap input memiliki penguatan hingga 200%, peredam bising dan bas. pilih Hop Input di aplikasi untuk memakai campuran yang diproses. mixer tetap aktif setelah jendela ditutup; hentikan untuk melepas input.

## Bahasa

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – aplikasi langsung mengikuti bahasa sistem
kamu.

## Dukung proyek ini

Hop gratis dan akan tetap begitu. Kalau ia layak dapat tempat di bilah menumu,
kontribusi sukarela membantu merilis fitur baru dan memoles yang sudah ada – yang
dibelinya cuma waktu.

**[→ Dukung Hop](https://web.tribute.tg/d/Nvk)**

## Privasi – dan kenapa izinnya aman diberikan

**Hop tidak mengumpulkan apa pun. Sekarang tidak, nanti juga tidak.** Tidak ada
server sendiri, tidak ada analitik, tidak ada telemetri, tidak ada akun, tidak
ada laporan crash. Setiap izin di bawah baru diminta macOS ketika kamu memang
memakai fungsi yang membutuhkannya, dan izin itu ada persis supaya fungsi itu
bekerja – tidak ada yang dikumpulkan sambil jalan. Kamu tidak perlu percaya
begitu saja: aplikasinya open source, dan kode yang mengumpulkan itu memang
tidak ada. Cari SDK pelacakan atau panggilan analitik di repositori ini – tidak
akan ketemu.

Semuanya berjalan secara lokal: tanpa server, tanpa analitik, tanpa akun.
Aplikasi hanya menyentuh jaringan untuk memeriksa pembaruan, saat kamu
menjalankan tes kecepatan bawaan, dan – jika kamu mengaktifkan modul
torrent – untuk mengunduh mesinnya sekali serta memindahkan lalu lintas
torrent itu sendiri. Pemeriksaan pembaruan itu mengirim versi yang kamu
jalankan, dan tidak ada yang mengidentifikasi kamu atau Mac-mu. Pembaruan
dan mesin torrent dikirim sebagai arsip bertanda tangan dan diverifikasi
dengan tanda tangan Ed25519 sebelum
dipasang.

Lencana `downloads` di atas menjumlahkan setiap unduhan dari setiap berkas
rilis — image disk untuk Apple Silicon dan Intel bersama build zip. Setiap
unduhan dihitung, jadi satu Mac yang mengunduh lima versi secara manual
bernilai lima: aplikasinya sampai di sana lima kali. Pembaruan otomatis tidak
masuk ke angka itu, karena pembaru mengambilnya dari hop.tools dan tidak pernah
menyentuh berkas rilis; berkas tanda tangan yang menyertai zip juga tidak.
Penghitungannya milik GitHub sendiri, per berkas, sehingga untuk
menghasilkannya tidak ada apa pun tentang kamu yang diukur: aplikasi tidak
mengirim pengenal apa pun dan tidak ada log situs ini yang masuk ke angka
tersebut.

## Izin

Hop meminta izin hanya ketika fitur yang membutuhkannya benar-benar dipakai, dan
jendela pengaturan aplikasi mendaftar semuanya beserta statusnya saat ini:

- **mikrofon** – izinkan akses mikrofon di pengaturan macOS untuk menguji levelnya

- **jaringan – hop.tools** – memeriksa dan mengunduh pembaruan, plus dua
  pembantu opsional (mesin torrent dan pengarsip 7-Zip)
- **jaringan – torrent, tes kecepatan** – lalu lintas ke peer lain saat modul
  torrent aktif; tesnya memakai networkQuality bawaan macOS ke server Apple
- **aksesibilitas** – menempel ke aplikasi di bawah, pengatur jendela, dan kunci
  papan ketik
- **rekam layar** – pengenalan teks saat membingkai area, tangkapan layar,
  serta lup dan pengaburan di lapisan gambar; pemilih warna tidak
  memerlukannya
- **notifikasi** – peringatan pengatur waktu dan torrent yang selesai
- **filter jaringan** – sekali, untuk blokir lalu lintas: macOS meminta Anda mengizinkan filter Hop di pengaturan sistem; apa yang dilihatnya tetap di Mac ini
- **kata sandi administrator** – sekali, untuk mode layar tertutup (pmset hanya
  jalan sebagai root)
- **buka saat masuk** – mati sampai kamu menyalakannya

Tidak ada yang ditanyakan untuk modul yang belum kamu nyalakan. Satu-satunya permintaan yang bisa muncul saat dibuka adalah filter jaringan, sekali, setelah pembaruan yang membawa blokir lalu lintas: modul itu aktif secara default. Tanpa analitik, tanpa telemetri, tanpa akun, tanpa laporan
crash: hop.tools dihubungi hanya untuk menanyakan apakah ada versi lebih
baru – dan mengunduhnya, atau salah satu dari dua pembantu opsional, kalau kamu
setuju. Sisanya tetap di Mac ini: riwayat papan klip, waktu yang tercatat, daftar
tugas, teks hasil pengenalan, dan warna yang diambil.

Setiap izin di atas ada supaya sebuah fungsi bisa bekerja – dan tidak untuk hal
lain. Kamu tidak perlu percaya begitu saja: Hop open source, dan kode yang
mengumpulkan itu memang tidak ada – baca di repositori ini. Jendela pengaturan
aplikasi punya bagian «izin aplikasi» dengan daftar yang sama dan status setiap
izin saat ini.

Pembaruan ke 1.10.0 menghapus semua izin sekali dan memintanya lagi. Izin
melekat pada tanda tangan kode, dan tanda tangan Hop berubah saat Apple
menandatanganinya: izin yang diberikan ke tanda tangan lama masih terdaftar
tetapi tidak lagi berfungsi. Sejak 1.10.0 izin bertahan melewati pembaruan.

Situs web: [hop.tools](https://hop.tools)

## Gratis, dan alasannya

Hop sepenuhnya gratis: tanpa masa coba, tanpa versi pro, tanpa pembelian dalam
aplikasi. Tanpa iklan, tanpa pengumpulan data, tanpa akun – tidak ada yang bisa
dimonetisasi dan tidak ada yang bisa dijual. Ini proyek pribadi: saya membuat
Hop untuk diri sendiri, memakainya setiap hari, dan sekadar membagikannya.
Kalau bermanfaat, teruskan ke orang lain. Dan kalau kamu ingin ikut membantu,
kini ada cara untuk mendukung Hop – murni sebuah hadiah, tanpa imbalan apa pun.

## Membangun dari sumber

Swift Package Manager, macOS 14+, tanpa dependensi eksternal:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

Alur pengembangan, pipeline rilis, dan spesifikasi perilaku ada di
[docs/development.md](../development.md) dan [docs/spec.md](../spec.md).

## Dukung proyek ini

Tiga cara, semuanya diterima dengan senang hati:

- **[Dukung Hop dengan kontribusi](https://web.tribute.tg/d/Nvk)** – langsung jadi
  fitur baru dan perbaikan. Sukarela, tanpa imbalan, tanpa apa pun yang berbayar:
  setiap modul sama untuk semua orang.
- **[Beri bintang ke repo](https://github.com/antonyshakirov/hop/stargazers)** –
  lewat bintang orang lain menemukannya.
- **[Buka issue](https://github.com/antonyshakirov/hop/issues)** – laporan bug atau
  sebuah ide nilainya sama.

## Pembuat & lisensi

Dibuat oleh [Anton Shakirov](https://www.antonshakirov.com/en). Dirilis di
bawah [lisensi MIT](../../LICENSE): gunakan dan modifikasi dengan bebas,
pertahankan pemberitahuan hak cipta – mengaku-ngaku aplikasi ini sebagai
karyamu sendiri adalah pelanggaran lisensi.
