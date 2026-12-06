# KIYU Print Setup v1.0.0

Paket pembantu untuk menyiapkan **QZ Tray** di komputer yang mencetak dari KIYU.
QZ Tray adalah jembatan lokal antara browser dan printer; paket ini tidak
menjalankan printer di server dan tidak berisi private key KIYU.

## Untuk apa paket ini?

QZ Tray perlu dipasang di **setiap komputer yang melakukan pencetakan**. Aplikasi
ini:

1. mengunduh QZ Tray resmi dari GitHub dengan versi dan SHA-256 yang dikunci;
2. memasang QZ Tray jika belum ada atau versinya terlalu lama;
3. memasang **Root CA publik KIYU** agar QZ mempercayai koneksi WSS lokal;
4. memasang **public signing certificate** agar perintah cetak dari browser
   dikenali QZ sebagai milik KIYU, sehingga dialog konfirmasi berulang tidak
   muncul;
5. membuka QZ Tray sebagai user yang sedang login.

Private key QZ tetap berada di backend KIYU. Paket ini hanya membawa material
publik.

## Windows SmartScreen: “Windows protected your PC”

Installer v1.0.0 **belum memiliki code-signing certificate**. Karena itu Windows
dapat menampilkan:

    Windows protected your PC
    Microsoft Defender SmartScreen prevented an unrecognized app from starting.

Ini normal untuk installer yang belum ditandatangani. Untuk melanjutkan:

1. Klik **More info**.
2. Klik **Run anyway**.
3. Lanjutkan wizard dan setujui UAC.

Lakukan hanya jika installer diunduh dari halaman Releases resmi KIYU dan
checksum-nya cocok. Jangan menjalankan installer dari mirror atau chat yang tidak
jelas. Code signing Windows direncanakan pada rilis berikutnya.

Langkah SmartScreen:

1. Klik More info: ![More info](docs/smartscreen-more-info.png)
2. Klik Run anyway: ![Run anyway](docs/smartscreen-run-anyway.png)

## Penting: certificate dan private key

Release v1.0.0 membawa material publik:

- CA publik: provision/root-ca.crt
- Signing cert publik: provision/kiyu-qz-signing-certificate.txt
- Private key: **tidak ada di repositori ini**

Private key signing hanya ada di backend KIYU. Root CA private key harus disimpan
offline oleh pengelola PKI. Jika certificate di paket ini diganti, private key
backend dan public certificate di paket harus diganti bersamaan.

## Isi paket

| Path | Fungsi |
|---|---|
| KIYU-Print-Setup.iss | Installer Windows (Inno Setup 7) |
| provision/provision.json | Instruksi QZ untuk CA dan signing certificate |
| provision/root-ca.crt | Root CA publik untuk WSS QZ |
| provision/kiyu-qz-signing-certificate.txt | Public signing certificate |
| platforms/macos/install.sh | Bootstrap macOS |
| platforms/linux/install.sh | Bootstrap Linux |
| scripts/validate.sh | Validasi material publik dan provisioning |
| .github/workflows | Build CI dan release GitHub |

## Perangkat lunak pihak ketiga

Paket ini menggunakan **QZ Tray**, perangkat lunak pihak ketiga yang
dikembangkan oleh **QZ Industries, LLC**. KIYU Print Setup tidak memiliki atau
mengklaim kepemilikan atas QZ Tray.

- Situs resmi: https://qz.io
- Unduhan resmi: https://qz.io/download
- Repositori resmi: https://github.com/qzind/tray
- Dokumentasi lisensi: https://qz.io/docs/licensing
- Lisensi upstream: https://github.com/qzind/tray/blob/master/LICENSE.txt

QZ Tray memiliki ketentuan lisensi tersendiri. Rincian dan atribusi lengkap ada
di [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

## Windows

Prasyarat: Windows 10/11 x64 atau ARM64, hak administrator, koneksi internet.

1. Unduh installer Windows dari halaman Releases v1.0.0.
2. Jika SmartScreen muncul, klik **More info → Run anyway**.
3. Jalankan installer, setujui UAC.
4. Installer memeriksa QZ yang sudah ada. Versi lama/lebih rendah akan diganti
   dengan QZ 2.3.0; versi 2.2.5 atau lebih baru yang sudah memadai akan dipakai
   ulang.
5. Setelah selesai, QZ Tray dibuka sebagai user asli.
6. Kembali ke KIYU, buka **Layanan → Printing**, hubungkan QZ, lalu pilih printer.

Installer menjalankan certgen lewat javaw.exe bawaan QZ, sehingga tidak membuka
jendela Command Prompt. Jendela terminal hanya muncul jika memakai build lama
atau menjalankan qz-tray-console.exe secara manual.

Installer tidak membuat entri uninstall karena ini adalah alat provisioning.
Jangan menghapus QZ Tray jika komputer lain masih membutuhkannya.

## Bisa memasang QZ Tray manual?

Bisa. Unduh QZ Tray dari situs resmi QZ:

    https://qz.io/download/

Pasang QZ di komputer yang memiliki printer. Setelah itu jalankan installer KIYU
Print Setup v1.0.0. Installer akan:

- memakai QZ yang sudah kompatibel (minimal 2.2.5);
- memasang Root CA dan signing certificate KIYU;
- menjalankan provisioning yang diperlukan.

Cara ini berguna jika QZ sudah terpasang atau dikelola oleh admin. Namun untuk
sebagian besar pengguna, installer release KIYU lebih aman karena versi QZ,
certificate, dan urutan provisioning sudah dicocokkan.

QZ Tray resmi tanpa certificate KIYU belum cukup untuk silent printing. Jangan
memasang QZ di server atau VPS KIYU.

## Apa dampaknya jika certificate tidak dipasang?

- **Tanpa Root CA KIYU**: koneksi aman lokal QZ tidak dikenali. QZ/browser dapat
  menampilkan peringatan atau menolak koneksi.
- **Tanpa public signing certificate**: QZ dapat menampilkan dialog izin setiap
  kali perintah cetak dikirim, atau menolak perintah tersebut.
- **Dengan certificate yang salah**: certificate tidak cocok dengan private key
  backend; QZ tetap dapat menolak perintah cetak.

Certificate bukan pengganti driver printer. Driver dan printer tetap harus
terpasang dan berfungsi di Windows/macOS/Linux.

## macOS

Prasyarat: macOS Intel/Apple Silicon, administrator, internet.

1. Ekstrak arsip macOS dari halaman Releases.
2. Buka Terminal di folder hasil ekstrak.
3. Jalankan:

       bash install.sh

Skrip mengunduh QZ Tray .pkg resmi, memverifikasi SHA-256, memasang QZ ke
/Applications, menaruh provisioning di bundle QZ, menjalankan certgen, lalu
membuka QZ Tray.

## Linux

Prasyarat: distribusi Linux dengan CUPS, administrator/sudo, internet.

1. Ekstrak arsip Linux dari halaman Releases.
2. Jalankan:

       bash install.sh

Skrip memilih arsitektur x86_64, ARM64, atau RISC-V, mengunduh QZ .run resmi,
memverifikasi SHA-256, memasang QZ ke /opt/qz-tray, menaruh provisioning, lalu
menjalankan certgen.

QZ Tray di Linux membutuhkan sesi desktop untuk aplikasi tray. Untuk mesin
headless, lihat dokumentasi deployment QZ; pastikan user yang mencetak memiliki
allowed.dat.

## Alur setelah setup

1. Buka QZ Tray (tray Windows/macOS atau aplikasi Linux).
2. Di KIYU, buka **Printing**.
3. Klik **Hubungkan QZ Tray**.
4. Pilih printer secara eksplisit.
5. Isi tujuan **Tiket antrean**.
6. Kirim test print dan periksa kertas fisik.

Test print yang berhasil berarti data sudah dikirim ke printer/spooler. Itu
belum tentu berarti kertas fisik sudah keluar.

## Keamanan

- Jangan pernah commit private key, passphrase, atau file .pfx/.p12.
- Jangan mengganti URL QZ menjadi "latest" saat instalasi pelanggan.
- Jangan menonaktifkan verifikasi SHA-256.
- Root CA ini hanya untuk QZ, bukan untuk trust store sistem.
- Installer v1.0.0 belum code-signed. SmartScreen dan macOS Gatekeeper dapat
  menampilkan peringatan; verifikasi sumber dan checksum sebelum melanjutkan.
- Baca [SECURITY.md](SECURITY.md).

## Build lokal Windows

1. Pasang Inno Setup 7.
2. Dari root repositori:

       ISCC.exe KIYU-Print-Setup.iss

Output ada di output/.

## Release

Workflow GitHub Actions membangun installer Windows dan arsip macOS/Linux saat
tag v* dibuat, lalu menerbitkan release beserta SHA256SUMS. Release v1.0.0:

    https://github.com/slvinnm/kiyu-print-setup/releases/tag/v1.0.0

## Panduan pengguna

Lihat [docs/PENGGUNA.md](docs/PENGGUNA.md) untuk penjelasan QZ Tray, certificate, SmartScreen, dan langkah pemasangan dari sisi pengguna.

## Troubleshooting

- **SmartScreen muncul**: klik More info lalu Run anyway, hanya dari release
  resmi KIYU.
- **QZ tidak terdeteksi**: pastikan QZ Tray berjalan di komputer yang sama
  dengan browser, lalu klik Hubungkan lagi.
- **Masih ada dialog QZ**: signing certificate di paket harus cocok dengan
  private key backend. Jangan campur certificate dari environment lain.
- **Printer tidak muncul**: periksa driver dan test page dari OS, restart QZ,
  lalu scan ulang.
- **Profil user berbeda**: allowed.dat dapat bersifat per-user. Jalankan QZ
  sebagai user yang benar.
- **Upgrade**: jangan menimpa provision QZ milik aplikasi lain. Installer akan
  berhenti jika menemukan provision.json atau authcert.override yang berbeda.
