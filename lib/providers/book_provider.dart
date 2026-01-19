import 'package:flutter/foundation.dart';
import '../data/models/book_model.dart';
import '../data/repositories/book_repository.dart';
import '../data/services/database_helper.dart';

enum BookLoadingState { initial, loading, loaded, error, loadingMore }

class BookProvider with ChangeNotifier {
  final BookRepository _repository;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  
  List<Book> _books = [];
  List<Book> _allBooks = []; // Store all fetched books
  BookLoadingState _state = BookLoadingState.initial;
  String _errorMessage = '';
  
  int _currentPage = 0;
  static const int _booksPerPage = 20;
  bool _hasMoreBooks = true;

  BookProvider({BookRepository? repository})
      : _repository = repository ?? BookRepository();

  // Getters
  List<Book> get books => _books;
  BookLoadingState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == BookLoadingState.loading;
  bool get isLoadingMore => _state == BookLoadingState.loadingMore;
  bool get hasError => _state == BookLoadingState.error;
  bool get hasMoreBooks => _hasMoreBooks;

  /// Load books from the already-read list
  Future<void> loadBooks() async {
    _state = BookLoadingState.loading;
    _errorMessage = '';
    _currentPage = 0;
    _hasMoreBooks = true;
    notifyListeners();

    try {
      _allBooks = await _repository.getAlreadyReadBooks();
      
      // Load read statuses from database
      await _loadBookStatuses();
      
      // Load first page
      _loadPage();
      
      _state = BookLoadingState.loaded;
    } catch (e) {
      _state = BookLoadingState.error;
      _errorMessage = e.toString();
      _books = [];
      _allBooks = [];
    }
    notifyListeners();
  }

  /// Load book statuses from database
  Future<void> _loadBookStatuses() async {
    final statuses = await _dbHelper.getAllBookStatuses();
    for (var book in _allBooks) {
      if (statuses.containsKey(book.id)) {
        book.isRead = statuses[book.id]!;
      }
    }
  }

  /// Load a specific page of books
  void _loadPage() {
    final startIndex = _currentPage * _booksPerPage;
    final endIndex = startIndex + _booksPerPage;
    
    if (startIndex < _allBooks.length) {
      final pageBooks = _allBooks.sublist(
        startIndex,
        endIndex > _allBooks.length ? _allBooks.length : endIndex,
      );
      
      if (_currentPage == 0) {
        _books = pageBooks;
      } else {
        _books.addAll(pageBooks);
      }
      
      _hasMoreBooks = endIndex < _allBooks.length;
    } else {
      _hasMoreBooks = false;
    }
  }

  /// Load more books (pagination)
  Future<void> loadMoreBooks() async {
    if (!_hasMoreBooks || _state == BookLoadingState.loadingMore) {
      return;
    }

    _state = BookLoadingState.loadingMore;
    notifyListeners();

    // Simulate a small delay for better UX
    await Future.delayed(const Duration(milliseconds: 300));

    _currentPage++;
    _loadPage();

    _state = BookLoadingState.loaded;
    notifyListeners();
  }

  /// Refresh book statuses from database (without reloading all books)
  Future<void> refreshBookStatuses() async {
    if (_books.isEmpty && _allBooks.isEmpty) {
      return;
    }

    // Reload statuses from database
    await _loadBookStatuses();
    
    // Update the displayed books with new statuses
    final startIndex = 0;
    final endIndex = _books.length;
    
    if (endIndex <= _allBooks.length) {
      _books = _allBooks.sublist(startIndex, endIndex);
    }
    
    notifyListeners();
  }

  /// Toggle the read/unread status of a book
  Future<void> toggleBookStatus(int index) async {
    if (index >= 0 && index < _books.length) {
      _books[index].isRead = !_books[index].isRead;
      
      // Save to database
      await _dbHelper.saveBookStatus(
        _books[index].title,
        _books[index].author,
        _books[index].isRead,
      );
      
      // Also update in allBooks list
      final bookId = _books[index].id;
      final allBooksIndex = _allBooks.indexWhere((b) => b.id == bookId);
      if (allBooksIndex != -1) {
        _allBooks[allBooksIndex].isRead = _books[index].isRead;
      }
      
      notifyListeners();
    }
  }

  /// Get a book by index
  Book? getBook(int index) {
    if (index >= 0 && index < _books.length) {
      return _books[index];
    }
    return null;
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
