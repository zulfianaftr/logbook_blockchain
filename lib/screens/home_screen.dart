import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/peminjaman_model.dart';
import '../services/web3_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Web3Service _web3Service = Web3Service();

  List<Peminjaman> _daftarPinjaman = [];
  String _filterAktif = 'Semua';
  bool _isLoading = true;
  bool _isSubmitting = false;

  final List<String> _opsiFilter = [
    'Semua',
    'Dipinjam',
    'Dikembalikan',
    'Milik Saya',
  ];

  @override
  void initState() {
    super.initState();
    _inisialisasiData();
  }

  Future<void> _inisialisasiData() async {
    setState(() => _isLoading = true);
    try {
      await _web3Service.initWeb3();
      if (mounted) setState(() {});
      await _muatDaftarPinjaman();
    } catch (e) {
      _tampilkanPesan('Gagal terhubung ke Sepolia: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _muatDaftarPinjaman() async {
    setState(() => _isLoading = true);
    try {
      final data = await _web3Service.getSemuaPinjaman();
      if (mounted) {
        setState(() {
          _daftarPinjaman = data;
        });
      }
    } catch (e) {
      _tampilkanPesan('Gagal memuat logbook: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Menyaring item yang belum dihapus sekaligus mempertahankan index asli (ID) kontrak
  List<MapEntry<int, Peminjaman>> _getDaftarTersaring() {
    final alamatSaya = _web3Service.walletAddress.toLowerCase();

    return _daftarPinjaman.asMap().entries.where((entry) {
      final item = entry.value;
      if (item.sudahDihapus) return false;

      final peminjam = item.peminjam.toLowerCase();
      switch (_filterAktif) {
        case 'Dipinjam':
          return !item.sudahDikembalikan;
        case 'Dikembalikan':
          return item.sudahDikembalikan;
        case 'Milik Saya':
          return peminjam == alamatSaya;
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _kirimTransaksi(
    Future<String> Function() aksiWeb3,
    String pesanTunggu,
  ) async {
    setState(() => _isSubmitting = true);
    try {
      final txHash = await aksiWeb3();
      _tampilkanPesan(
        '$pesanTunggu (${_singkatHash(txHash)}). Menunggu konfirmasi Sepolia...',
      );
      await Future.delayed(const Duration(seconds: 15));
      await _muatDaftarPinjaman();
    } catch (e) {
      _tampilkanPesan('Transaksi gagal: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _tampilkanDialogPinjam() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Pinjam Alat Lab IoT',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Nama Alat / Komponen',
            hintText: 'Contoh: ESP32 DevKit, Multimeter',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.lightBlue.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final nama = controller.text.trim();
              if (nama.isNotEmpty) {
                Navigator.pop(context);
                _kirimTransaksi(
                  () => _web3Service.pinjamAlat(nama),
                  'Peminjaman dikirim',
                );
              }
            },
            child: const Text('Pinjam'),
          ),
        ],
      ),
    );
  }

  void _tampilkanDialogEdit(int idKontrak, String namaLama) {
    final controller = TextEditingController(text: namaLama);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Edit Nama Alat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Nama Alat Baru',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.lightBlue.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final namaBaru = controller.text.trim();
              if (namaBaru.isNotEmpty && namaBaru != namaLama) {
                Navigator.pop(context);
                _kirimTransaksi(
                  () => _web3Service.editNamaAlat(idKontrak, namaBaru),
                  'Perubahan nama dikirim',
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _tampilkanDialogHapus(int idKontrak, String namaAlat) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Riwayat Peminjaman',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Yakin ingin menghapus catatan peminjaman "$namaAlat" dari logbook?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              _kirimTransaksi(
                () => _web3Service.hapusPeminjaman(idKontrak),
                'Penghapusan data dikirim',
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _tampilkanPesan(String pesan, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor:
            isError ? Colors.red.shade700 : Colors.lightBlue.shade800,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _singkatHash(String hash) {
    if (hash.length <= 12) return hash;
    return '${hash.substring(0, 6)}...${hash.substring(hash.length - 4)}';
  }

  String _formatWaktu(BigInt timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp.toInt() * 1000);
    final tgl = '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
    final jam = '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
    return '$tgl • $jam';
  }

  @override
  Widget build(BuildContext context) {
    final daftarTampil = _getDaftarTersaring();
    final alamatWallet = _web3Service.walletAddress;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9FD),
      appBar: AppBar(
        title: const Text(
          'Logbook Lab IoT',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.lightBlue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang Data Blockchain',
            onPressed:
                (_isLoading || _isSubmitting) ? null : _muatDaftarPinjaman,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Colors.lightBlue.shade700,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Wallet Aktif (Sepolia Testnet)',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                        Text(
                          alamatWallet.isEmpty
                              ? 'Memuat alamat...'
                              : _singkatHash(alamatWallet),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (alamatWallet.isNotEmpty)
                    IconButton(
                      icon:
                          const Icon(Icons.copy, color: Colors.white, size: 18),
                      tooltip: 'Salin Alamat Wallet',
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: alamatWallet));
                        _tampilkanPesan('Alamat wallet berhasil disalin');
                      },
                    ),
                ],
              ),
            ),
          ),
          if (_isSubmitting)
            LinearProgressIndicator(
              backgroundColor: Colors.lightBlue.shade100,
              color: Colors.lightBlue.shade700,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _opsiFilter.map((kategori) {
                  final terpilih = _filterAktif == kategori;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(kategori),
                      selected: terpilih,
                      selectedColor: Colors.lightBlue.shade100,
                      backgroundColor: Colors.white,
                      checkmarkColor: Colors.lightBlue.shade800,
                      side: BorderSide(
                        color: terpilih
                            ? Colors.lightBlue.shade600
                            : Colors.grey.shade300,
                      ),
                      labelStyle: TextStyle(
                        color: terpilih
                            ? Colors.lightBlue.shade900
                            : Colors.black87,
                        fontWeight:
                            terpilih ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _filterAktif = kategori;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : daftarTampil.isEmpty
                    ? Center(
                        child: Text(
                          'Tidak ada data untuk filter "$_filterAktif"',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _muatDaftarPinjaman,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                          itemCount: daftarTampil.length,
                          itemBuilder: (context, index) {
                            final entry = daftarTampil[index];
                            final originalId = entry.key;
                            final item = entry.value;
                            final isMilikSaya = item.peminjam.toLowerCase() ==
                                alamatWallet.toLowerCase();

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              elevation: 1,
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: Colors.lightBlue.shade100,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.namaAlat,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: item.sudahDikembalikan
                                                ? Colors.green.shade50
                                                : Colors.orange.shade50,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            item.sudahDikembalikan
                                                ? 'Dikembalikan'
                                                : 'Dipinjam',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: item.sudahDikembalikan
                                                  ? Colors.green.shade700
                                                  : Colors.orange.shade800,
                                            ),
                                          ),
                                        ),
                                        if (isMilikSaya) ...[
                                          IconButton(
                                            icon: Icon(
                                              Icons.edit_outlined,
                                              size: 20,
                                              color: Colors.lightBlue.shade700,
                                            ),
                                            tooltip: 'Edit Nama Alat',
                                            onPressed: _isSubmitting
                                                ? null
                                                : () => _tampilkanDialogEdit(
                                                      originalId,
                                                      item.namaAlat,
                                                    ),
                                          ),
                                          IconButton(
                                            icon: Icon(
                                              Icons.delete_outline,
                                              size: 20,
                                              color: Colors.red.shade600,
                                            ),
                                            tooltip: 'Hapus Riwayat',
                                            onPressed: _isSubmitting
                                                ? null
                                                : () => _tampilkanDialogHapus(
                                                      originalId,
                                                      item.namaAlat,
                                                    ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Peminjam: ${_singkatHash(item.peminjam)}${isMilikSaya ? " (Anda)" : ""}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Waktu: ${_formatWaktu(item.waktuPinjam)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    if (!item.sudahDikembalikan &&
                                        isMilikSaya) ...[
                                      const SizedBox(height: 10),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          icon: const Icon(
                                            Icons.check_circle_outline,
                                            size: 18,
                                          ),
                                          label: const Text('Kembalikan Alat'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                Colors.lightBlue.shade700,
                                            side: BorderSide(
                                              color: Colors.lightBlue.shade600,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          onPressed: _isSubmitting
                                              ? null
                                              : () => _kirimTransaksi(
                                                    () => _web3Service
                                                        .kembalikanAlat(
                                                      originalId,
                                                    ),
                                                    'Pengembalian dikirim',
                                                  ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSubmitting ? null : _tampilkanDialogPinjam,
        backgroundColor: Colors.lightBlue.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Pinjam Alat'),
      ),
    );
  }
}