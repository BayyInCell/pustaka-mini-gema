// File: lib/widgets/book_card.dart

import 'package:flutter/material.dart';
import '../models/book_model.dart';

/// Widget kartu buku yang menampilkan cover, judul, dan penulis.
///
/// Didesain sebagai StatelessWidget yang murni menerima data dari luar
/// (mengikuti prinsip Dependency Inversion — tidak bergantung pada provider
/// secara langsung sehingga mudah di-test dan di-reuse).
class BookCard extends StatelessWidget {
  final BookModel book;

  const BookCard({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias, // Agar cover tidak keluar dari border radius
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Cover Image ──────────────────────────────────────────────────
          Expanded(
            flex: 5,
            child: _CoverImage(imageUrl: book.urlCoverBuku),
          ),

          // ── Book Info ────────────────────────────────────────────────────
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Judul Buku
                  Text(
                    book.judul,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Penulis
                  Text(
                    book.penulis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Badge Kategori
                  _CategoryBadge(
                    category: book.kategori,
                    colorScheme: colorScheme,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Private Sub-Widgets ───────────────────────────────────────────────────
// Dipecah menjadi widget kecil agar [BookCard.build] tetap bersih dan mudah dibaca.

/// Menampilkan cover buku dengan state loading dan error yang elegan.
class _CoverImage extends StatelessWidget {
  final String imageUrl;

  const _CoverImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _buildPlaceholder(context);
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      // Tampilkan shimmer/skeleton saat gambar masih loading
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildShimmer(context, loadingProgress);
      },
      // Tampilkan placeholder jika URL rusak atau gambar gagal dimuat
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder(context);
      },
    );
  }

  Widget _buildShimmer(BuildContext context, ImageChunkEvent progress) {
    final percent = progress.expectedTotalBytes != null
        ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
        : null;

    return Container(
      color: Colors.grey.shade200,
      child: Center(
        child: CircularProgressIndicator(
          value: percent,
          strokeWidth: 2,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      child: Center(
        child: Icon(
          Icons.book_outlined,
          size: 40,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }
}

/// Badge kecil untuk menampilkan kategori buku.
class _CategoryBadge extends StatelessWidget {
  final String category;
  final ColorScheme colorScheme;

  const _CategoryBadge({
    required this.category,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}