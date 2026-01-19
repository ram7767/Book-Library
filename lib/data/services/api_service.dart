import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book_model.dart';
import '../../core/constants/api_constants.dart';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetch books from the already-read list
  Future<List<Book>> fetchAlreadyReadBooks() async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConstants.alreadyReadBooksUrl),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final readingLog = data['reading_log_entries'] as List;
        
        // Parse books and filter out those without required data
        final books = readingLog
            .map((entry) => Book.fromAlreadyReadJson(entry))
            .where((book) => book.title.isNotEmpty && book.author.isNotEmpty)
            .toList();
        
        return books;
      } else {
        throw Exception('Failed to load books: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching already-read books: $e');
    }
  }

  /// Search for books by title
  Future<List<Book>> searchBooks(String query) async {
    if (query.isEmpty) {
      return [];
    }

    try {
      final url = ApiConstants.getSearchUrl(query, limit: 50);
      final response = await _client.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final docs = data['docs'] as List;
        
        // Parse books and filter out those without required data
        final books = docs
            .map((doc) => Book.fromSearchJson(doc))
            .where((book) => book.title.isNotEmpty && book.author.isNotEmpty)
            .toList();
        
        return books;
      } else {
        throw Exception('Failed to search books: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searching books: $e');
    }
  }

  /// Dispose the HTTP client
  void dispose() {
    _client.close();
  }
}
