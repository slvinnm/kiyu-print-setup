# Panduan pengguna — KIYU Print Setup v1.0.0

## QZ Tray itu apa?

QZ Tray adalah aplikasi kecil yang berjalan **di komputer tempat printer
terpasang**. Browser tidak boleh mengakses USB/printer secara langsung, jadi QZ
Tray menjadi jembatan lokal:

    Browser KIYU  ->  QZ Tray (komputer ini)  ->  printer

QZ Tray bukan layanan cloud dan tidak perlu dipasang di server KIYU. Komputer
yang hanya membuka dashboard tidak perlu memasang QZ Tray.

## Kenapa perlu certificate?

Ada dua lapisan yang membuat pencetakan berjalan tanpa dialog berulang:

1. **Root CA KIYU** membuat QZ Tray mempercayai koneksi aman lokal dari KIYU.
2. **Public signing certificate** membuat QZ mengenali perintah cetak dari
   backend KIYU. Private key-nya tetap berada di backend dan tidak pernah
   dikirim ke komputer pengguna.

Paket ini mengatur keduanya. Tanpa langkah certificate, QZ dapat terus
menampilkan dialog keamanan atau menolak perintah cetak.

## Langkah memasang

### Windows

1. Unduh installer Windows dari halaman Releases v1.0.0.
2. Jika muncul **Windows protected your PC**, klik **More info**, lalu
   **Run anyway**. Installer belum code-signed; ini peringatan normal.

   ![More info](smartscreen-more-info.png)

   ![Run anyway](smartscreen-run-anyway.png)
3. Klik kanan lalu **Run as administrator** (atau setujui UAC).
4. Tunggu proses unduh QZ Tray (sekitar 140 MB) jika QZ belum terpasang.
5. Selesai. Buka QZ Tray dari tray Windows jika belum terbuka.
6. Di KIYU buka **Layanan -> Printing**, klik **Hubungkan QZ Tray**, pilih
   printer, isi tujuan **Tiket antrean**, lalu **Test print**.

### macOS

1. Unduh arsip macOS dari Releases, ekstrak.
2. Buka Terminal di folder hasil ekstrak.
3. Jalankan perintah bash install.sh, lalu masukkan password administrator.
4. Buka QZ Tray dari Applications jika belum berjalan.
5. Lanjutkan dari halaman Printing KIYU.

### Linux

1. Unduh arsip Linux dari Releases, ekstrak.
2. Jalankan perintah bash install.sh, lalu masukkan password sudo.
3. Jalankan QZ Tray dari menu aplikasi.
4. Lanjutkan dari halaman Printing KIYU.

## Bisa pasang QZ Tray manual?

Bisa. Unduh QZ dari situs resmi:

    https://qz.io/download/

Pasang QZ di komputer yang memiliki printer, lalu jalankan installer KIYU Print
Setup v1.0.0. Installer akan memakai QZ yang sudah memadai dan menambahkan Root
CA serta signing certificate KIYU.

Untuk sebagian besar pengguna, installer release KIYU tetap disarankan karena
QZ, certificate, dan urutan provisioning sudah dicocokkan. QZ resmi tanpa
certificate KIYU belum cukup untuk silent printing.

## Kalau certificate tidak dipasang?

- QZ dapat terus menampilkan dialog izin atau menolak koneksi lokal.
- Perintah cetak dari browser dapat ditolak QZ.
- Test print bisa gagal meskipun printer dan driver sudah benar.

Certificate hanya mengatur kepercayaan QZ. Agar bisa mencetak, driver printer
tetap harus terpasang dan printer harus terlihat oleh sistem operasi.

## Yang sering terjadi

| Gejala | Yang dilakukan |
|---|---|
| Windows protected your PC | Klik More info lalu Run anyway, hanya untuk installer dari release resmi KIYU. |
| QZ tidak terdeteksi | Pastikan QZ Tray berjalan di komputer yang sama dengan browser, lalu klik Hubungkan lagi. |
| Masih ada dialog QZ | Pastikan installer certificate terbaru sudah dipasang. Jangan mencampur certificate dari server lain. |
| Printer tidak muncul | Pasang driver, test page dari OS, restart QZ, lalu scan ulang. |
| Test print tidak keluar kertas | Periksa printer, kertas, dan driver. QZ hanya memastikan data terkirim ke printer/spooler. |
| Ingin berhenti memakai KIYU | Jangan hapus QZ jika aplikasi lain memakainya; hubungi admin untuk melepas provisioning KIYU. |

## Keamanan singkat

- Hanya pasang installer dari halaman Releases resmi KIYU.
- Jangan pernah meminta atau mengirim private key/passphrase.
- Certificate yang dipasang hanya dipercaya oleh QZ Tray, bukan seluruh sistem.
- Build yang belum code-signed dapat memicu peringatan SmartScreen/Gatekeeper;
  periksa sumber unduhan sebelum melanjutkan.
