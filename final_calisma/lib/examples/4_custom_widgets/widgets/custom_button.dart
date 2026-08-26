import 'package:flutter/material.dart';

/// ============================================
/// CUSTOM BUTTON - YENIDEN KULLANILABİLİR BUTON
/// ============================================

enum ButtonType { primary, secondary, outline, text }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final IconData? icon;
  final bool isLoading;
  final double? width;
  final double height;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.width,
    this.height = 50,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Buton stilleri
    final Color backgroundColor = _getBackgroundColor(theme);
    final Color textColor = _getTextColor(theme);
    final Border? border = _getBorder(theme);

    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              border: border,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(textColor),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: textColor, size: 20),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          text,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor(ThemeData theme) {
    if (onPressed == null) return Colors.grey[300]!;
    
    switch (type) {
      case ButtonType.primary:
        return theme.primaryColor;
      case ButtonType.secondary:
        return theme.colorScheme.secondary;
      case ButtonType.outline:
      case ButtonType.text:
        return Colors.transparent;
    }
  }

  Color _getTextColor(ThemeData theme) {
    if (onPressed == null) return Colors.grey[600]!;
    
    switch (type) {
      case ButtonType.primary:
      case ButtonType.secondary:
        return Colors.white;
      case ButtonType.outline:
      case ButtonType.text:
        return theme.primaryColor;
    }
  }

  Border? _getBorder(ThemeData theme) {
    if (type == ButtonType.outline) {
      return Border.all(color: theme.primaryColor, width: 2);
    }
    return null;
  }
}

/// Kullanım örnekleri:
/// 
/// Primary button:
/// ```dart
/// CustomButton(
///   text: 'Kaydet',
///   onPressed: () {},
/// )
/// ```
/// 
/// Icon ile button:
/// ```dart
/// CustomButton(
///   text: 'Gönder',
///   icon: Icons.send,
///   onPressed: () {},
/// )
/// ```
/// 
/// Loading state:
/// ```dart
/// CustomButton(
///   text: 'Yükleniyor',
///   isLoading: true,
///   onPressed: () {},
/// )
/// ```
