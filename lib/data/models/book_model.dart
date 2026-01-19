class Book {
  final String id; // Unique identifier
  final String title;
  final String author;
  final String? publishedYear;
  final String? coverId;
  bool isRead;

  Book({
    String? id,
    required this.title,
    required this.author,
    this.publishedYear,
    this.coverId,
    this.isRead = false,
  }) : id = id ?? _generateId(title, author);

  // Generate a unique ID for a book based on title and author
  static String _generateId(String title, String author) {
    return '${title}_$author'.replaceAll(' ', '_').toLowerCase();
  }

  // Factory constructor to create Book from JSON (already-read API)
  factory Book.fromAlreadyReadJson(Map<String, dynamic> json) {
    final work = json['work'] ?? {};
    
    // Extract author name
    String authorName = 'Unknown Author';
    if (work['author_names'] != null && (work['author_names'] as List).isNotEmpty) {
      authorName = work['author_names'][0];
    }
    
    // Extract published year
    String? year;
    if (work['first_publish_year'] != null) {
      year = work['first_publish_year'].toString();
    }
    
    // Extract cover ID
    String? coverId;
    if (work['cover_id'] != null) {
      coverId = work['cover_id'].toString();
    }
    
    return Book(
      title: work['title'] ?? 'Unknown Title',
      author: authorName,
      publishedYear: year,
      coverId: coverId,
      isRead: false,
    );
  }

  // Factory constructor to create Book from JSON (search API)
  factory Book.fromSearchJson(Map<String, dynamic> json) {
    // Extract author name
    String authorName = 'Unknown Author';
    if (json['author_name'] != null && (json['author_name'] as List).isNotEmpty) {
      authorName = json['author_name'][0];
    }
    
    // Extract published year
    String? year;
    if (json['first_publish_year'] != null) {
      year = json['first_publish_year'].toString();
    }
    
    // Extract cover ID
    String? coverId;
    if (json['cover_i'] != null) {
      coverId = json['cover_i'].toString();
    }
    
    return Book(
      title: json['title'] ?? 'Unknown Title',
      author: authorName,
      publishedYear: year,
      coverId: coverId,
      isRead: false,
    );
  }

  // Convert Book to JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'publishedYear': publishedYear,
      'coverId': coverId,
      'isRead': isRead,
    };
  }

  // Create a copy of Book with updated fields
  Book copyWith({
    String? title,
    String? author,
    String? publishedYear,
    String? coverId,
    bool? isRead,
  }) {
    return Book(
      title: title ?? this.title,
      author: author ?? this.author,
      publishedYear: publishedYear ?? this.publishedYear,
      coverId: coverId ?? this.coverId,
      isRead: isRead ?? this.isRead,
    );
  }
}
