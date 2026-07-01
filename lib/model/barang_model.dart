class BarangModel {
  String kode;
  String nama;
  String kategori;
  int jumlah;
  int harga;
  String lokasi;
  String gambarUrl;
  String keterangan;

  BarangModel({
    required this.kode,
    required this.nama,
    required this.kategori,
    required this.jumlah,
    required this.harga,
    required this.lokasi,
    required this.gambarUrl,
    required this.keterangan,
  });

  factory BarangModel.fromJson(Map<String, dynamic> json) {
    return BarangModel(
      kode: json['kode']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      jumlah: int.tryParse(json['jumlah'].toString()) ?? 0,
      harga: int.tryParse(json['harga'].toString()) ?? 0,
      lokasi: json['lokasi']?.toString() ?? '',
      gambarUrl: json['gambar_url']?.toString() ?? '',
      keterangan: json['keterangan']?.toString() ?? '',
    );
  }

  bool get stokMenipis => jumlah <= 50;

  String get status {
    if (jumlah <= 0) return 'Out of Stock';
    if (jumlah <= 50) return 'Low Stock';
    return 'In Stock';
  }
}
