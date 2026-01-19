import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/book_provider.dart';
import '../../core/constants/app_theme.dart';
import '../widgets/book_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/common_loader.dart';
import 'search_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Load books when the page is first created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookProvider>().loadBooks();
    });

    // Add scroll listener for pagination
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when user is 200 pixels from the bottom
      context.read<BookProvider>().loadMoreBooks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Library')),
      body: Column(
        children: [
          // Search Bar (navigates to search page on tap)
          GestureDetector(
            onTap: () async {
              // Navigate to search page
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchPage()),
              );
              
              // Refresh book statuses when returning from search page
              if (mounted) {
                context.read<BookProvider>().refreshBookStatuses();
              }
            },
            child: AbsorbPointer(
              child: SearchBarWidget(enabled: false),
            ),
          ),

          // Book List
          Expanded(
            child: Consumer<BookProvider>(
              builder: (context, bookProvider, child) {
                if (bookProvider.isLoading) {
                  return const BookOpeningLoader(message: 'Loading books...');
                }

                if (bookProvider.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Failed to load books',
                          style: AppTheme.titleStyle,
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            bookProvider.errorMessage,
                            style: AppTheme.authorStyle,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => bookProvider.loadBooks(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (bookProvider.books.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.book_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text('No books found', style: AppTheme.titleStyle),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => bookProvider.loadBooks(),
                  color: AppTheme.primaryColor,
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount:
                        bookProvider.books.length +
                        (bookProvider.hasMoreBooks ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Show pagination loader at the end
                      if (index == bookProvider.books.length) {
                        return const PaginationBookLoader();
                      }

                      final book = bookProvider.books[index];
                      return BookCard(
                        book: book,
                        onStatusToggle: () {
                          bookProvider.toggleBookStatus(index);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
