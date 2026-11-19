class Peminjaman {
  final String namaAlat;
  final bool sudahDikembalikan;
  final BigInt waktuPinjam;
  final String peminjam;
  final bool sudahDihapus;

  Peminjaman({
    required this.namaAlat,
    required this.sudahDikembalikan,
    required this.waktuPinjam,
    required this.peminjam,
    required this.sudahDihapus,
  });
}