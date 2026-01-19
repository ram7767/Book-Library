import 'package:flutter/foundation.dart';
import '../data/models/book_model.dart';
import '../data/repositories/book_repository.dart';
import '../data/services/database_helper.dart';

enum SearchState { initial, searching, loaded, error }

class SearchProvider with ChangeNotifier {
  final BookRepository _repository;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  
  List<Book> _searchResults = [];
  SearchState _state = SearchState.initial;
  String _errorMessage = '';
  String _query = '';

  SearchProvider({BookRepository? repository})
      : _repository = repository ?? BookRepository();

  // Getters
  List<Book> get searchResults => _searchResults;
  SearchState get state => _state;
  String get errorMessage => _errorMessage;
  String get query => _query;
  bool get isSearching => _state == SearchState.searching;
  bool get hasError => _state == SearchState.error;
  bool get hasResults => _searchResults.isNotEmpty;

  /// Search for books by title
  Future<void> searchBooks(String query) async {
    _query = query.trim();
    
    if (_query.isEmpty) {
      _searchResults = [];
      _state = SearchState.initial;
      _errorMessage = '';
      notifyListeners();
      return;
    }

    _state = SearchState.searching;
    _errorMessage = '';
    notifyListeners();

    try {
      _searchResults = await _repository.searchBooks(_query);
      
      // Load read statuses from database
      await _loadBookStatuses();
      
      _state = SearchState.loaded;
    } catch (e) {
      _state = SearchState.error;
      _errorMessage = e.toString();
      _searchResults = [];
    }
    notifyListeners();
  }

  /// Load book statuses from database
  Future<void> _loadBookStatuses() async {
    final statuses = await _dbHelper.getAllBookStatuses();
    for (var book in _searchResults) {
      if (statuses.containsKey(book.id)) {
        book.isRead = statuses[book.id]!;
      }
    }
  }

  /// Toggle the read/unread status of a search result
  Future<void> toggleBookStatus(int index) async {
    if (index >= 0 && index < _searchResults.length) {
      _searchResults[index].isRead = !_searchResults[index].isRead;
      
      // Save to database
      await _dbHelper.saveBookStatus(
        _searchResults[index].title,
        _searchResults[index].author,
        _searchResults[index].isRead,
      );
      
      notifyListeners();
    }
  }

  /// Clear search results
  void clearSearch() {
    _query = '';
    _searchResults = [];
    _state = SearchState.initial;
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
