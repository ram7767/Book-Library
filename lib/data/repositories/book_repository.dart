import '../models/book_model.dart';
import '../services/api_service.dart';

class BookRepository {
  final ApiService _apiService;

  BookRepository({ApiService? apiService}) 
      : _apiService = apiService ?? ApiService();

  /// Get the list of already-read books
  Future<List<Book>> getAlreadyReadBooks() async {
    try {
      final books = await _apiService.fetchAlreadyReadBooks();
      return books;
    } catch (e) {
      rethrow;
    }
  }

  /// Search for books by title
  Future<List<Book>> searchBooks(String query) async {
    try {
      final books = await _apiService.searchBooks(query);
      return books;
    } catch (e) {
      rethrow;
    }
  }

  /// Dispose resources
  void dispose() {
    _apiService.dispose();
  }
}
