class ApiConstants {
  // Base URLs
  static const String baseUrl = 'https://openlibrary.org';
  static const String coverBaseUrl = 'https://covers.openlibrary.org';
  
  // Endpoints
  static const String alreadyReadBooksEndpoint = '/people/mekBot/books/already-read.json';
  static const String searchEndpoint = '/search.json';
  
  // Cover image URL builder
  static String getCoverImageUrl(String coverId, {String size = 'M'}) {
    return '$coverBaseUrl/b/id/$coverId-$size.jpg';
  }
  
  // Search URL builder
  static String getSearchUrl(String query, {int limit = 20}) {
    return '$baseUrl$searchEndpoint?title=$query&limit=$limit';
  }
  
  // Already read books URL
  static String get alreadyReadBooksUrl => '$baseUrl$alreadyReadBooksEndpoint';
}
