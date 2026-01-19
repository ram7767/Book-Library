import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';

/// Animated book opening loader
class BookOpeningLoader extends StatefulWidget {
  final String? message;
  final double size;

  const BookOpeningLoader({
    super.key,
    this.message,
    this.size = 60.0,
  });

  @override
  State<BookOpeningLoader> createState() => _BookOpeningLoaderState();
}

class _BookOpeningLoaderState extends State<BookOpeningLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _openAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _openAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _openAnimation,
            builder: (context, child) {
              return CustomPaint(
                size: Size(widget.size, widget.size * 0.8),
                painter: BookOpeningPainter(_openAnimation.value),
              );
            },
          ),
          if (widget.message != null) ...[
            const SizedBox(height: 24),
            Text(
              widget.message!,
              style: AppTheme.authorStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Custom painter for book opening animation
class BookOpeningPainter extends CustomPainter {
  final double openProgress;

  BookOpeningPainter(this.openProgress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppTheme.primaryColor;

    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppTheme.primaryColor.withOpacity(0.8)
      ..strokeWidth = 2.0;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final bookWidth = size.width * 0.4;
    final bookHeight = size.height * 0.9;

    // Calculate the angle for the opening animation
    final leftAngle = -openProgress * 0.5; // Opens to the left
    final rightAngle = openProgress * 0.5; // Opens to the right

    // Draw left page
    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(leftAngle);
    
    final leftPageRect = Rect.fromCenter(
      center: Offset(-bookWidth / 4, 0),
      width: bookWidth,
      height: bookHeight,
    );
    
    final leftPageRRect = RRect.fromRectAndCorners(
      leftPageRect,
      topLeft: const Radius.circular(4),
      bottomLeft: const Radius.circular(4),
    );
    
    canvas.drawRRect(leftPageRRect, paint..color = AppTheme.primaryColor.withOpacity(0.7));
    canvas.drawRRect(leftPageRRect, outlinePaint);
    
    // Draw page lines on left page
    _drawPageLines(canvas, leftPageRect, paint);
    
    canvas.restore();

    // Draw right page
    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(rightAngle);
    
    final rightPageRect = Rect.fromCenter(
      center: Offset(bookWidth / 4, 0),
      width: bookWidth,
      height: bookHeight,
    );
    
    final rightPageRRect = RRect.fromRectAndCorners(
      rightPageRect,
      topRight: const Radius.circular(4),
      bottomRight: const Radius.circular(4),
    );
    
    canvas.drawRRect(rightPageRRect, paint..color = AppTheme.primaryColor);
    canvas.drawRRect(rightPageRRect, outlinePaint);
    
    // Draw page lines on right page
    _drawPageLines(canvas, rightPageRect, paint);
    
    canvas.restore();

    // Draw spine (center)
    final spinePaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.9)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(centerX, centerY - bookHeight / 2),
      Offset(centerX, centerY + bookHeight / 2),
      spinePaint,
    );
  }

  void _drawPageLines(Canvas canvas, Rect pageRect, Paint paint) {
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.0;

    final lineCount = 5;
    final lineSpacing = pageRect.height / (lineCount + 1);

    for (int i = 1; i <= lineCount; i++) {
      final y = pageRect.top + lineSpacing * i;
      canvas.drawLine(
        Offset(pageRect.left + 8, y),
        Offset(pageRect.right - 8, y),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(BookOpeningPainter oldDelegate) {
    return oldDelegate.openProgress != openProgress;
  }
}

/// Small book loader for pagination
class PaginationBookLoader extends StatelessWidget {
  const PaginationBookLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Center(
        child: BookOpeningLoader(size: 40),
      ),
    );
  }
}

/// Small book loader for images
class ImageBookLoader extends StatelessWidget {
  const ImageBookLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppTheme.coverWidth,
      height: AppTheme.coverHeight,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: BookOpeningLoader(size: 40),
      ),
    );
  }
}
