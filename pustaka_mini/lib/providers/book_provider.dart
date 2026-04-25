// File: lib/providers/book_provider.dart

import 'package:flutter/foundation.dart';
import '../models/book_model.dart';
import '../services/api_service.dart';

/// Pola Three-State UI untuk mengelola kondisi tampilan secara eksplisit.
/// Menghindari kombinasi boolean yang rentan bug (isLoading + hasError, dll).
enum ViewState {
  loading,
  data,
  error,
}

/// Daftar kategori filter yang tersedia.
/// Menggunakan konstanta agar tidak ada typo di seluruh aplikasi.
abstract class BookCategory {
  static const String semua = 'Semua';
  static const String fiksi = 'Fiksi';
  static const String nonFiksi = 'Non-Fiksi';

  static const List<String> all = [semua, fiksi, nonFiksi];
}

/// [BookProvider] adalah satu-satunya sumber kebenaran (single source of truth)
/// untuk state halaman beranda. Mengikuti prinsip Open/Closed — fitur baru
/// seperti sorting bisa ditambah tanpa mengubah logika yang sudah ada.
class BookProvider extends ChangeNotifier {
  final ApiService _apiService;

  BookProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // ─── Private State ────────────────────────────────────────────────────────

  ViewState _viewState = ViewState.loading;
  List<BookModel> _allBooks = [];         // Data mentah dari API (tidak berubah)
  List<BookModel> _filteredBooks = [];    // Data yang ditampilkan ke UI
  String _selectedCategory = BookCategory.semua;
  String _errorMessage = '';

  // ─── Public Getters ───────────────────────────────────────────────────────

  ViewState get viewState => _viewState;
  List<BookModel> get books => _filteredBooks;
  String get selectedCategory => _selectedCategory;
  String get errorMessage => _errorMessage;

  bool get isLoading => _viewState == ViewState.loading;

  // ─── Private Helpers ──────────────────────────────────────────────────────

  void _setState(ViewState state) {
    _viewState = state;
    notifyListeners();
  }

  /// Menerapkan filter kategori secara lokal tanpa memanggil API.
  /// Dipanggil setelah fetch sukses DAN setiap kali kategori berubah.
  void _applyFilter() {
    if (_selectedCategory == BookCategory.semua) {
      _filteredBooks = List.from(_allBooks);
    } else {
      _filteredBooks = _allBooks
          .where((book) => book.kategori == _selectedCategory)
          .toList();
    }
  }

  // ─── Public Actions ───────────────────────────────────────────────────────

  /// Mengambil data buku dari API dan menyimpannya ke state internal.
  /// Dipanggil dari [HomeScreen.initState].
  Future<void> fetchBooks() async {
    _setState(ViewState.loading);

    try {
      _allBooks = await _apiService.getBooks();
      _applyFilter(); // Terapkan filter awal (defaultnya "Semua")
      _setState(ViewState.data);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setState(ViewState.error);
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan yang tidak diketahui.';
      _setState(ViewState.error);
    }
  }

  /// Mengubah kategori aktif dan memfilter ulang buku secara lokal.
  /// Tidak ada network call — instan dan efisien.
  void filterByCategory(String category) {
    if (_selectedCategory == category) return; // Tidak ada perubahan, skip
    _selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }

  /// Me-reset state ke kondisi awal dan memanggil ulang [fetchBooks].
  /// Berguna untuk tombol "Coba Lagi" di halaman error.
  Future<void> retry() => fetchBooks();
}