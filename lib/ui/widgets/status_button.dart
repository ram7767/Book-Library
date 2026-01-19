import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';

class StatusButton extends StatelessWidget {
  final bool isRead;
  final VoidCallback onPressed;

  const StatusButton({
    super.key,
    required this.isRead,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isRead ? AppTheme.readButtonColor : Colors.transparent,
          foregroundColor: isRead ? Colors.white : AppTheme.unreadBorderColor,
          elevation: isRead ? 2 : 0,
          side: isRead 
              ? null 
              : const BorderSide(color: AppTheme.unreadBorderColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        ),
        child: Text(
          isRead ? 'Read' : 'Unread',
          style: AppTheme.buttonTextStyle,
        ),
      ),
    );
  }
}
