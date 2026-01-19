import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/api_constants.dart';
import '../../data/models/book_model.dart';
import 'status_button.dart';
import 'common_loader.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onStatusToggle;

  const BookCard({
    super.key,
    required this.book,
    required this.onStatusToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: AppTheme.cardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book Cover
            _buildCoverImage(),
            const SizedBox(width: 16),
            
            // Book Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    book.title,
                    style: AppTheme.titleStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  
                  // Author
                  Text(
                    book.author,
                    style: AppTheme.authorStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  
                  // Published Year
                  if (book.publishedYear != null)
                    Text(
                      'Published: ${book.publishedYear}',
                      style: AppTheme.yearStyle,
                    ),
                  const SizedBox(height: 12),
                  
                  // Status Button
                  StatusButton(
                    isRead: book.isRead,
                    onPressed: onStatusToggle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoverImage() {
    if (book.coverId != null && book.coverId!.isNotEmpty) {
      final imageUrl = ApiConstants.getCoverImageUrl(book.coverId!);
      
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          width: AppTheme.coverWidth,
          height: AppTheme.coverHeight,
          fit: BoxFit.cover,
          placeholder: (context, url) => const ImageBookLoader(),
          errorWidget: (context, url, error) => _buildPlaceholder(),
        ),
      );
    }
    
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      width: AppTheme.coverWidth,
      height: AppTheme.coverHeight,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.book,
        size: 40,
        color: Colors.grey,
      ),
    );
  }
}
