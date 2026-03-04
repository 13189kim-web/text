enum DiffType {
  unchanged,
  added,
  removed,
  modified,
}

class DiffSegment {
  final DiffType type;
  final String text;
  final int originalStart;
  final int originalEnd;
  final int newStart;
  final int newEnd;

  const DiffSegment({
    required this.type,
    required this.text,
    required this.originalStart,
    required this.originalEnd,
    required this.newStart,
    required this.newEnd,
  });

  bool get isChanged => type != DiffType.unchanged;
}

class DiffResult {
  final String originalText;
  final String newText;
  final List<DiffSegment> segments;
  final int addedCount;
  final int removedCount;
  final int modifiedCount;

  const DiffResult({
    required this.originalText,
    required this.newText,
    required this.segments,
    required this.addedCount,
    required this.removedCount,
    required this.modifiedCount,
  });

  int get totalChanges => addedCount + removedCount + modifiedCount;
  bool get hasChanges => totalChanges > 0;

  factory DiffResult.compute(String original, String newText) {
    final segments = <DiffSegment>[];
    int addedCount = 0;
    int removedCount = 0;
    int modifiedCount = 0;

    // Simple line-based diff
    final originalLines = original.split('\n');
    final newLines = newText.split('\n');

    int originalPos = 0;
    int newPos = 0;
    int originalLineStart = 0;
    int newLineStart = 0;

    final maxLines = originalLines.length > newLines.length
        ? originalLines.length
        : newLines.length;

    for (int i = 0; i < maxLines; i++) {
      final originalLine = i < originalLines.length ? originalLines[i] : null;
      final newLine = i < newLines.length ? newLines[i] : null;

      if (originalLine == newLine && originalLine != null) {
        // Unchanged line
        segments.add(DiffSegment(
          type: DiffType.unchanged,
          text: originalLine,
          originalStart: originalLineStart,
          originalEnd: originalLineStart + originalLine.length,
          newStart: newLineStart,
          newEnd: newLineStart + originalLine.length,
        ));
        originalLineStart += originalLine.length + 1;
        newLineStart += originalLine.length + 1;
      } else if (originalLine == null && newLine != null) {
        // Added line
        segments.add(DiffSegment(
          type: DiffType.added,
          text: newLine,
          originalStart: originalLineStart,
          originalEnd: originalLineStart,
          newStart: newLineStart,
          newEnd: newLineStart + newLine.length,
        ));
        newLineStart += newLine.length + 1;
        addedCount++;
      } else if (originalLine != null && newLine == null) {
        // Removed line
        segments.add(DiffSegment(
          type: DiffType.removed,
          text: originalLine,
          originalStart: originalLineStart,
          originalEnd: originalLineStart + originalLine.length,
          newStart: newLineStart,
          newEnd: newLineStart,
        ));
        originalLineStart += originalLine.length + 1;
        removedCount++;
      } else if (originalLine != null && newLine != null) {
        // Modified line
        segments.add(DiffSegment(
          type: DiffType.removed,
          text: originalLine,
          originalStart: originalLineStart,
          originalEnd: originalLineStart + originalLine.length,
          newStart: newLineStart,
          newEnd: newLineStart,
        ));
        segments.add(DiffSegment(
          type: DiffType.added,
          text: newLine,
          originalStart: originalLineStart + originalLine.length,
          originalEnd: originalLineStart + originalLine.length,
          newStart: newLineStart,
          newEnd: newLineStart + newLine.length,
        ));
        originalLineStart += originalLine.length + 1;
        newLineStart += newLine.length + 1;
        modifiedCount++;
      }
    }

    return DiffResult(
      originalText: original,
      newText: newText,
      segments: segments,
      addedCount: addedCount,
      removedCount: removedCount,
      modifiedCount: modifiedCount,
    );
  }
}

class InlineDiff {
  final String originalText;
  final String newText;
  final List<InlineDiffSegment> segments;

  const InlineDiff({
    required this.originalText,
    required this.newText,
    required this.segments,
  });

  factory InlineDiff.compute(String original, String newText) {
    final segments = <InlineDiffSegment>[];

    // Character-based diff using longest common subsequence approach
    int i = 0, j = 0;

    while (i < original.length || j < newText.length) {
      // Find common prefix
      int commonStart = i;
      int commonStartNew = j;
      while (i < original.length &&
          j < newText.length &&
          original[i] == newText[j]) {
        i++;
        j++;
      }
      if (i > commonStart) {
        segments.add(InlineDiffSegment(
          type: DiffType.unchanged,
          text: original.substring(commonStart, i),
        ));
      }

      // Find removed characters
      int removedStart = i;
      while (i < original.length &&
          (j >= newText.length || original[i] != newText[j])) {
        // Check if this character appears later in newText
        bool foundLater = false;
        for (int k = j; k < newText.length && k < j + 50; k++) {
          if (original[i] == newText[k]) {
            foundLater = true;
            break;
          }
        }
        if (!foundLater) {
          i++;
        } else {
          break;
        }
      }
      if (i > removedStart) {
        segments.add(InlineDiffSegment(
          type: DiffType.removed,
          text: original.substring(removedStart, i),
        ));
      }

      // Find added characters
      int addedStart = j;
      while (j < newText.length &&
          (i >= original.length || original[i] != newText[j])) {
        // Check if this character appears later in original
        bool foundLater = false;
        for (int k = i; k < original.length && k < i + 50; k++) {
          if (newText[j] == original[k]) {
            foundLater = true;
            break;
          }
        }
        if (!foundLater) {
          j++;
        } else {
          break;
        }
      }
      if (j > addedStart) {
        segments.add(InlineDiffSegment(
          type: DiffType.added,
          text: newText.substring(addedStart, j),
        ));
      }

      // Prevent infinite loop
      if (i < original.length &&
          j < newText.length &&
          original[i] != newText[j]) {
        segments.add(InlineDiffSegment(
          type: DiffType.removed,
          text: original[i],
        ));
        segments.add(InlineDiffSegment(
          type: DiffType.added,
          text: newText[j],
        ));
        i++;
        j++;
      }
    }

    return InlineDiff(
      originalText: original,
      newText: newText,
      segments: segments,
    );
  }
}

class InlineDiffSegment {
  final DiffType type;
  final String text;

  const InlineDiffSegment({
    required this.type,
    required this.text,
  });
}
