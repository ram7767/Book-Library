# Flutter Book Library

A modern, production-ready Flutter mobile application for managing a personal book library with features including book browsing, search, and persistent read/unread status tracking.

![Flutter](https://img.shields.io/badge/Flutter-3.38.4-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.10.3-0175C2?logo=dart)
![License](https://img.shields.io/badge/license-MIT-green)

## Features

✨ **Core Features**
- Browse books from OpenLibrary's collection
- Real-time search functionality with debouncing
- Mark books as Read/Unread with persistent storage
- Pagination support (20 books per page)
- Pull-to-refresh functionality
- Image caching for optimal performance

🎨 **UI/UX**
- Custom book opening animation for loading states
- Modern Material Design with custom theme
- Smooth transitions and micro-animations
- Responsive card-based layout
- Empty states and error handling

💾 **Data Management**
- SQLite local database for persistent storage
- Cached network images for performance
- Shared status cache between pages
- Auto-sync on navigation

## Tech Stack

### Framework & Language
- **Flutter 3.38.4** - UI framework
- **Dart 3.10.3** - Programming language

### Architecture
- **MVVM (Model-View-ViewModel)** pattern
- **Provider** - State management
- **Repository Pattern** - Data layer abstraction

### Key Dependencies
```yaml
dependencies:
  provider: ^6.1.1              # State management
  http: ^1.2.0                  # API calls
  cached_network_image: ^3.3.1  # Image caching
  sqflite: ^2.3.2               # Local database
  path: ^1.9.0                  # Path utilities
```

## Architecture

```
lib/
├── core/
│   └── constants/           # App-wide constants
│       ├── api_constants.dart
│       └── app_theme.dart
├── data/
│   ├── models/              # Data models
│   │   └── book_model.dart
│   ├── repositories/        # Repository pattern
│   │   └── book_repository.dart
│   └── services/            # External services
│       ├── api_service.dart
│       └── database_helper.dart
├── providers/               # State management
│   ├── book_provider.dart
│   └── search_provider.dart
└── ui/
    ├── pages/               # Screen widgets
    │   ├── home_page.dart
    │   └── search_page.dart
    └── widgets/             # Reusable components
        ├── book_card.dart
        ├── status_button.dart
        ├── search_bar_widget.dart
        └── common_loader.dart
```

### MVVM Pattern

**Model** → Data models and business logic
- `Book` model with JSON serialization
- Database helper for persistence
- API service for network calls

**View** → UI components
- `HomePage` - Main book list
- `SearchPage` - Search interface
- Reusable widgets (BookCard, StatusButton)

**ViewModel** → State management with Provider
- `BookProvider` - Manages home page state
- `SearchProvider` - Manages search state
- Handles business logic and data flow

## API Integration

### OpenLibrary APIs
1. **Already-Read Books**
   ```
   GET https://openlibrary.org/people/mekBot/books/already-read.json
   ```

2. **Search Books**
   ```
   GET https://openlibrary.org/search.json?title={query}&limit=50
   ```

3. **Cover Images**
   ```
   GET https://covers.openlibrary.org/b/id/{cover_id}-M.jpg
   ```

## Getting Started

### Prerequisites
- Flutter SDK 3.38.4 or higher
- Dart SDK 3.10.3 or higher
- iOS Simulator / Android Emulator / Physical Device

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd book_library
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   # iOS
   flutter run -d ios

   # Android
   flutter run -d android

   # macOS (for testing)
   flutter run -d macos

   # Chrome (web)
   flutter run -d chrome
   ```

### Build for Production

```bash
# iOS
flutter build ios --release

# Android
flutter build apk --release
flutter build appbundle --release
```

## Key Features Implementation

### 1. Pagination
- Initial load: 20 books
- Scroll-based loading with 200px threshold
- Auto-reset on pull-to-refresh

### 2. Image Caching
- Uses `cached_network_image` for efficient caching
- Automatic disk and memory cache
- Custom loading animation
- Fallback placeholder for missing images

### 3. Persistent Storage
- SQLite database for read/unread status
- Survives app restarts
- Shared cache between home and search pages
- Automatic sync on navigation

### 4. Search Functionality
- 500ms debounce to reduce API calls
- Real-time results
- Clear button for quick reset
- Auto-clear on back navigation

### 5. Custom Animations
- Book opening animation for loading states
- Smooth page transitions
- Status button color transitions

## Project Structure Details

### State Management Flow
```
User Action → Provider (ViewModel) → Repository → Service/Database
                ↓
            notifyListeners()
                ↓
            UI Updates (View)
```

### Database Schema
```sql
CREATE TABLE books (
  id TEXT PRIMARY KEY,           -- Generated from title + author
  title TEXT NOT NULL,
  author TEXT NOT NULL,
  publishedYear TEXT,
  coverId TEXT,
  isRead INTEGER NOT NULL        -- 0 = unread, 1 = read
)
```

## Performance Optimizations

- ✅ Image caching reduces network calls
- ✅ Pagination prevents loading all books at once
- ✅ Debounced search reduces API requests
- ✅ SQLite for fast local data access
- ✅ Efficient state management with Provider
- ✅ ListView.builder for lazy loading

## Testing

Run tests with:
```bash
flutter test
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- [OpenLibrary API](https://openlibrary.org/developers/api) for book data
- Flutter team for the amazing framework
- Provider package for state management
- Community contributors

---

**Built with ❤️ using Flutter**
