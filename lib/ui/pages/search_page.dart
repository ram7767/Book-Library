import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/search_provider.dart';
import '../../core/constants/app_theme.dart';
import '../widgets/book_card.dart';
import '../widgets/common_loader.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Add listener to update UI when text changes (for clear button visibility)
    _searchController.addListener(() {
      setState(() {}); // Rebuild to show/hide clear button
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // Debounce search to avoid too many API calls
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && _searchController.text == query) {
        context.read<SearchProvider>().searchBooks(query);
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<SearchProvider>().clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Clear search when navigating back
      onPopInvoked: (didPop) {
        if (didPop) {
          context.read<SearchProvider>().clearSearch();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Search Books')),
        body: Column(
          children: [
            // Active Search Bar with Clear Button
            Container(
              margin: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search for books...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: _clearSearch,
                          tooltip: 'Clear search',
                        )
                      : null,
                ),
              ),
            ),

            // Search Results
            Expanded(
              child: Consumer<SearchProvider>(
                builder: (context, searchProvider, child) {
                  if (searchProvider.isSearching) {
                    return const BookOpeningLoader(message: 'Searching...');
                  }

                  if (searchProvider.hasError) {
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
                          Text('Search failed', style: AppTheme.titleStyle),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              searchProvider.errorMessage,
                              style: AppTheme.authorStyle,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (searchProvider.query.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'Search for books by title',
                            style: AppTheme.titleStyle.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (!searchProvider.hasResults) {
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
                          const SizedBox(height: 8),
                          Text(
                            'Try a different search term',
                            style: AppTheme.authorStyle,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: searchProvider.searchResults.length,
                    itemBuilder: (context, index) {
                      final book = searchProvider.searchResults[index];
                      return BookCard(
                        book: book,
                        onStatusToggle: () {
                          searchProvider.toggleBookStatus(index);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
