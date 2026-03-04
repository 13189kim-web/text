import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class LineNumberWidget extends StatelessWidget {
  final int lineCount;
  final ScrollController scrollController;
  final double lineHeight;
  final int? currentLine;

  const LineNumberWidget({
    super.key,
    required this.lineCount,
    required this.scrollController,
    this.lineHeight = 24.0,
    this.currentLine,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor =
        isDark ? AppColors.lineNumberBackgroundDark : AppColors.lineNumberBackground;
    final textColor =
        isDark ? AppColors.lineNumberTextDark : AppColors.lineNumberText;

    // Calculate the width needed for line numbers
    final maxDigits = lineCount.toString().length;
    final width = (maxDigits * 10.0) + 24.0;

    return Container(
      width: width,
      color: backgroundColor,
      child: ListView.builder(
        controller: scrollController,
        itemCount: lineCount,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final lineNumber = index + 1;
          final isCurrentLine = lineNumber == currentLine;

          return Container(
            height: lineHeight,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 8.0),
            color: isCurrentLine
                ? (isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.05))
                : null,
            child: Text(
              lineNumber.toString(),
              style: AppTheme.lineNumberStyle.copyWith(
                color: isCurrentLine
                    ? (isDark ? Colors.white70 : Colors.black54)
                    : textColor,
                fontWeight: isCurrentLine ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }
}
