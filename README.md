# Logbook Peminjaman Alat Lab IoT (Blockchain dApp)

Aplikasi mobile berbasis Flutter yang terintegrasi dengan jaringan Ethereum Sepolia Testnet untuk mencatat riwayat peminjaman dan pengembalian perangkat laboratorium IoT secara transparan, permanen (*immutable*), dan terdesentralisasi menggunakan *Smart Contract* Solidity.

---

## Anggota Kelompok & Pembagian Tugas
- **Robin Hermanto** (NIM: 246661008) — Pengembangan & *deployment* Smart Contract Solidity ke Sepolia Testnet, verifikasi kontrak di Etherscan, serta integrasi RPC & transaksi Web3 menggunakan `web3dart`.
- **Najwa Zulfiana Fitri** (NIM: 246661028) — Perancangan UI/UX Flutter, manajemen repositori GitHub, keamanan konfigurasi kunci privat, serta penyusunan dokumentasi laporan dan video demo.

---

## Informasi Smart Contract (Sepolia Testnet)
- **Jaringan:** Ethereum Sepolia Testnet (`Chain ID: 11155111`)
- **Contract Address:** `0x22B568A55cf69AC8448E4f257F1476de33cebeaC`
- **Sepolia Etherscan:** [https://sepolia.etherscan.io/address/0x22B568A55cf69AC8448E4f257F1476de33cebeaC](https://sepolia.etherscan.io/address/0x22B568A55cf69AC8448E4f257F1476de33cebeaC)

---

## Fitur Utama & Fitur Tambahan (Bonus)

### Fitur Utama
1. **Informasi Wallet Aktif:** Menampilkan potongan alamat *wallet* Sepolia Testnet yang terhubung beserta tombol salin alamat cepat.
2. **Riwayat Logbook On-Chain (`getSemuaPinjaman`):** Membaca daftar peminjaman alat, alamat peminjam, waktu lokal, dan status pengembalian langsung dari *smart contract*.
3. **Catat Peminjaman Baru (`pinjamAlat`):** Mengirim transaksi pencatatan peminjaman alat baru ke jaringan Sepolia.
4. **Tandai Alat Dikembalikan (`kembalikanAlat`):** Memperbarui status peminjaman alat menjadi *Dikembalikan* melalui transaksi *smart contract*.
5. **Indikator Proses & Hash Transaksi:** Menampilkan *progress bar* dan notifikasi *SnackBar* berisi potongan *Transaction Hash* saat transaksi dikirim ke *blockchain*.

### Fitur Tambahan (Bonus)
6. **Edit Nama Alat (`editNamaAlat`):** Memperbarui nama perangkat yang salah ketik secara *on-chain* khusus oleh peminjam asli.
7. **Hapus Riwayat Peminjaman (`hapusPeminjaman`):** Menghapus catatan peminjaman dari tampilan daftar logbook melalui transaksi *smart contract*.
8. **Filter Kategori Real-Time:** Menyaring daftar logbook berdasarkan 4 kategori: **Semua**, **Dipinjam**, **Dikembalikan**, dan **Milik Saya**.

---

## Versi Paket & Teknologi Utama
- **Solidity:** `^0.8.20` — Bahasa pemrograman *Smart Contract* (Remix IDE).
- **Dart SDK:** `^3.13.0`
- **`web3dart`:** `^3.0.3` — Komunikasi RPC, pemanggilan fungsi *view*, dan penandatanganan transaksi ke jaringan Ethereum.
- **`wallet`:** `^0.0.18` — Pengelolaan struktur alamat Ethereum (`EthereumAddress`).
- **`http`:** `^1.6.0` — Klien HTTP untuk koneksi ke endpoint RPC Ethereum Sepolia Testnet.
- **`flutter_dotenv`:** `^6.0.1` — Pengelolaan konfigurasi lingkungan lokal.
- **`cupertino_icons`:** `^1.0.8` — Ikon antarmuka aplikasi.

---

## Cara Menjalankan Aplikasi

### Opsi 1: Instalasi Langsung via APK (Direkomendasikan untuk Pengujian)
1. Unduh file **`app-release.apk`** yang dilampirkan pada pengumpulan tugas / halaman *Releases*.
2. Instal file APK tersebut di perangkat Android (aktifkan izin *Install from unknown sources* jika diminta).
3. Buka aplikasi **Logbook Lab IoT**—aplikasi sudah terhubung ke jaringan Ethereum Sepolia Testnet dan langsung siap digunakan.

### Opsi 2: Menjalankan dari Source Code (Pengembangan Lokal)
1. **Clone repositori ini:**
   ```bash
   git clone [https://github.com/zulfianaftr/logbook_blockchain.git](https://github.com/zulfianaftr/logbook_blockchain.git)
   cd logbook_blockchain
   ```

2. **Unduh dependensi Flutter:**
   ```bash
   flutter pub get
   ```

3. **Tambahkan Private Key Sepolia:**
   Demi keamanan, *private key* dikosongkan pada repositori publik ini. Buka `lib/config/blockchain_config.dart` dan masukkan *private key* akun Sepolia Testnet Anda (64 karakter tanpa awalan `0x`):
   ```dart
   static const String privateKey = 'ISI_PRIVATE_KEY_SEPOLIA_ANDA';
   ```

4. **Jalankan aplikasi:**
   ```bash
   flutter run -d chrome
   ```
   *(Atau jalankan langsung melalui mode **Run > Start Debugging (`F5`)** di VS Code).*