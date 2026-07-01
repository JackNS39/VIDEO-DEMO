class StokLogModel {
  final DateTime tanggal;
  final String kodeBarang;
  final String namaBarang;
  final String jenis;
  final int jumlah;
  final String keterangan;

  StokLogModel({
    required this.tanggal,
    required this.kodeBarang,
    required this.namaBarang,
    required this.jenis,
    required this.jumlah,
    required this.keterangan,
  });

  factory StokLogModel.fromJson(Map<String, dynamic> json) {
    return StokLogModel(
      tanggal: DateTime.tryParse(json['tanggal']?.toString() ?? '') ?? DateTime.now(),
      kodeBarang: json['kode_barang']?.toString() ?? '',
      namaBarang: json['nama_barang']?.toString() ?? '',
      jenis: json['jenis']?.toString() ?? '',
      jumlah: int.tryParse(json['jumlah'].toString()) ?? 0,
      keterangan: json['keterangan']?.toString() ?? '',
    );
  }

  bool get isMasuk => jenis == 'masuk';
  bool get isKeluar => jenis == 'keluar' || jenis == 'hapus';

  String get labelJenis {
    if (jenis == 'masuk') return 'Stok Masuk';
    if (jenis == 'keluar') return 'Stok Keluar';
    if (jenis == 'hapus') return 'Barang Dihapus';
    return 'Edit Data';
  }
}
