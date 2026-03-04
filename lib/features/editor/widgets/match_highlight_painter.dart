import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/regex_utils.dart';

class MatchHighlightPainter extends CustomPainter {
  final List<RegexMatch> matches;
  final int? currentMatchIndex;
  final TextPainter textPainter;
  final Offset textOffset;
  final bool isDarkMode;

  MatchHighlightPainter({
    required this.matches,
    this.currentMatchIndex,
    required this.textPainter,
    required this.textOffset,
    this.isDarkMode = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (matches.isEmpty) return;

    final highlightPaint = Paint()
      ..color = isDarkMode
          ? AppColors.matchHighlightDark.withValues(alpha: 0.5)
          : AppColors.matchHighlight.withValues(alpha: 0.5);

    final currentHighlightPaint = Paint()
      ..color = isDarkMode
          ? AppColors.currentMatchHighlightDark.withValues(alpha: 0.7)
          : AppColors.currentMatchHighlight.withValues(alpha: 0.7);

    for (int i = 0; i < matches.length; i++) {
      final match = matches[i];
      final paint = i == currentMatchIndex ? currentHighlightPaint : highlightPaint;

      try {
        final boxes = textPainter.getBoxesForSelection(
          TextSelection(baseOffset: match.start, extentOffset: match.end),
        );

        for (final box in boxes) {
          final rect = Rect.fromLTRB(
            box.left + textOffset.dx,
            box.top + textOffset.dy,
            box.right + textOffset.dx,
            box.bottom + textOffset.dy,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(2)),
            paint,
          );
        }
      } catch (_) {
        // Ignore errors from invalid text positions
      }
    }
  }

  @override
  bool shouldRepaint(covariant MatchHighlightPainter oldDelegate) {
    return matches != oldDelegate.matches ||
        currentMatchIndex != oldDelegate.currentMatchIndex ||
        isDarkMode != oldDelegate.isDarkMode;
  }
}

class HighlightableTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final List<RegexMatch> matches;
  final int? currentMatchIndex;
  final TextStyle? style;
  final int? maxLines;
  final ScrollController? scrollController;
  final ValueChanged<String>? onChanged;

  const HighlightableTextField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.matches = const [],
    this.currentMatchIndex,
    this.style,
    this.maxLines,
    this.scrollController,
    this.onChanged,
  });

  @override
  State<HighlightableTextField> createState() => _HighlightableTextFieldState();
}

class _HighlightableTextFieldState extends State<HighlightableTextField> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      style: widget.style,
      maxLines: widget.maxLines,
      scrollController: widget.scrollController,
      onChanged: widget.onChanged,
      decoration: const InputDecoration(
        border: InputBorder.none,
        contentPadding: EdgeInsets.all(8),
      ),
      buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
    );
  }
}
