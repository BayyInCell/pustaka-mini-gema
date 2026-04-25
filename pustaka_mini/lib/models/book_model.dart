// File: lib/models/book_model.dart

/// Merepresentasikan entitas Buku berdasarkan Kontrak API.
/// Menggunakan immutable class dengan factory constructor untuk parsing JSON.
class BookModel {
  final int id;
  final String judul;
  final String penulis;
  final String kategori;
  final String urlCoverBuku;

  const BookModel({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.kategori,
    required this.urlCoverBuku,
  });

  /// Factory method untuk membuat instance dari JSON map.
  /// Menggunakan null-safety dengan fallback default agar parsing tidak crash
  /// ketika server mengembalikan field yang tidak terduga.
  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      judul: (json['judul'] as String?) ?? 'Judul Tidak Tersedia',
      penulis: (json['penulis'] as String?) ?? 'Penulis Tidak Diketahui',
      kategori: (json['kategori'] as String?) ?? 'Umum',
      urlCoverBuku: (json['url_cover_buku'] as String?) ?? '',
    );
  }

  /// Untuk keperluan debugging di console.
  @override
  String toString() {
    return 'BookModel(id: $id, judul: $judul, penulis: $penulis, '
        'kategori: $kategori)';
  }
}