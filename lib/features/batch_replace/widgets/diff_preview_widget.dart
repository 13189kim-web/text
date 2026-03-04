import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/diff_result.dart';

class DiffPreviewWidget extends StatelessWidget {
  final DiffResult diff;
  final ScrollController? scrollController;

  const DiffPreviewWidget({
    super.key,
    required this.diff,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.builder(
      controller: scrollController,
      itemCount: diff.segments.length,
      itemBuilder: (context, index) {
        final segment = diff.segments[index];
        return _buildSegment(context, segment, isDark);
      },
    );
  }

  Widget _buildSegment(BuildContext context, DiffSegment segment, bool isDark) {
    Color? backgroundColor;
    TextDecoration? decoration;
    Color? textColor;

    switch (segment.type) {
      case DiffType.added:
        backgroundColor = isDark ? AppColors.diffAddedDark : AppColors.diffAdded;
        textColor = AppColors.diffAddedText;
        decoration = TextDecoration.underline;
        break;
      case DiffType.removed:
        backgroundColor =
            isDark ? AppColors.diffRemovedDark : AppColors.diffRemoved;
        textColor = AppColors.diffRemovedText;
        decoration = TextDecoration.lineThrough;
        break;
      case DiffType.modified:
        backgroundColor = isDark
            ? Colors.orange.withValues(alpha: 0.3)
            : Colors.orange.withValues(alpha: 0.2);
        break;
      case DiffType.unchanged:
        break;
    }

    if (segment.type == DiffType.unchanged && segment.text.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      color: backgroundColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (segment.type != DiffType.unchanged)
            SizedBox(
              width: 20,
              child: Icon(
                segment.type == DiffType.added
                    ? Icons.add
                    : segment.type == DiffType.removed
                        ? Icons.remove
                        : Icons.edit,
                size: 16,
                color: textColor,
              ),
            ),
          if (segment.type == DiffType.unchanged) const SizedBox(width: 20),
          Expanded(
            child: Text(
              segment.text.isEmpty ? '(empty line)' : segment.text,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                decoration: decoration,
                color: textColor,
                fontStyle:
                    segment.text.isEmpty ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InlineDiffWidget extends StatelessWidget {
  final InlineDiff diff;

  const InlineDiffWidget({
    super.key,
    required this.diff,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RichText(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style.copyWith(
              fontFamily: 'monospace',
              fontSize: 13,
            ),
        children: diff.segments.map((segment) {
          return _buildSpan(segment, isDark);
        }).toList(),
      ),
    );
  }

  TextSpan _buildSpan(InlineDiffSegment segment, bool isDark) {
    Color? backgroundColor;
    TextDecoration? decoration;
    Color? textColor;

    switch (segment.type) {
      case DiffType.added:
        backgroundColor = isDark ? AppColors.diffAddedDark : AppColors.diffAdded;
        textColor = AppColors.diffAddedText;
        decoration = TextDecoration.underline;
        break;
      case DiffType.removed:
        backgroundColor =
            isDark ? AppColors.diffRemovedDark : AppColors.diffRemoved;
        textColor = AppColors.diffRemovedText;
        decoration = TextDecoration.lineThrough;
        break;
      default:
        break;
    }

    return TextSpan(
      text: segment.text,
      style: TextStyle(
        backgroundColor: backgroundColor,
        decoration: decoration,
        color: textColor,
      ),
    );
  }
}
