import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum FileType {
  text,
  docx,
  unknown,
}

class FileResult {
  final String? content;
  final String? filePath;
  final String? fileName;
  final FileType fileType;
  final String? errorMessage;
  final bool success;

  const FileResult({
    this.content,
    this.filePath,
    this.fileName,
    this.fileType = FileType.unknown,
    this.errorMessage,
    required this.success,
  });

  factory FileResult.success({
    required String content,
    String? filePath,
    String? fileName,
    FileType fileType = FileType.text,
  }) {
    return FileResult(
      content: content,
      filePath: filePath,
      fileName: fileName,
      fileType: fileType,
      success: true,
    );
  }

  factory FileResult.error(String message) {
    return FileResult(
      errorMessage: message,
      success: false,
    );
  }
}

class FileUtils {
  FileUtils._();

  static const List<String> _textExtensions = [
    'txt', 'md', 'json', 'xml', 'html', 'css', 'js', 'dart', 'py', 'java',
    'kt', 'swift', 'c', 'cpp', 'h', 'hpp', 'cs', 'go', 'rs', 'rb', 'php',
    'yaml', 'yml', 'toml', 'ini', 'cfg', 'conf', 'log', 'csv', 'tsv',
  ];

  static const List<String> _docxExtensions = ['docx'];

  /// Get file type from extension
  static FileType getFileType(String filePath) {
    final ext = path.extension(filePath).toLowerCase().replaceFirst('.', '');

    if (_textExtensions.contains(ext)) {
      return FileType.text;
    } else if (_docxExtensions.contains(ext)) {
      return FileType.docx;
    }

    return FileType.unknown;
  }

  /// Pick a file using file picker (supports local storage and cloud providers like Google Drive)
  static Future<FileResult> pickFile({bool allowCloudSources = true}) async {
    try {
      final result = await fp.FilePicker.platform.pickFiles(
        // Use FileType.any to allow all sources including Google Drive
        type: allowCloudSources ? fp.FileType.any : fp.FileType.custom,
        allowedExtensions: allowCloudSources ? null : [..._textExtensions, ..._docxExtensions],
        allowMultiple: false,
        withData: true, // Required for cloud files (downloads the content)
        withReadStream: false,
      );

      if (result == null || result.files.isEmpty) {
        return FileResult.error('No file selected');
      }

      final file = result.files.first;
      final filePath = file.path;
      final fileName = file.name;
      final fileType = getFileType(fileName);

      // Validate file extension
      final ext = path.extension(fileName).toLowerCase().replaceFirst('.', '');
      final allowedExtensions = [..._textExtensions, ..._docxExtensions];
      if (!allowedExtensions.contains(ext) && ext.isNotEmpty) {
        return FileResult.error(
          'Unsupported file type: .$ext\nSupported: ${allowedExtensions.take(10).join(", ")}...',
        );
      }

      // Cloud files (Google Drive, etc.) provide bytes directly
      if (file.bytes != null) {
        return _readFileBytes(file.bytes!, filePath, fileName, fileType);
      } else if (filePath != null) {
        // Local files can be read from path
        return readFile(filePath);
      }

      return FileResult.error('Could not read file');
    } catch (e) {
      return FileResult.error('Error picking file: $e');
    }
  }

  /// Read a file from path
  static Future<FileResult> readFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return FileResult.error('File not found');
      }

      final bytes = await file.readAsBytes();
      final fileName = path.basename(filePath);
      final fileType = getFileType(filePath);

      return _readFileBytes(bytes, filePath, fileName, fileType);
    } catch (e) {
      return FileResult.error('Error reading file: $e');
    }
  }

  /// Read file bytes with encoding detection
  static Future<FileResult> _readFileBytes(
    Uint8List bytes,
    String? filePath,
    String fileName,
    FileType fileType,
  ) async {
    try {
      if (fileType == FileType.docx) {
        final content = await _extractDocxText(bytes);
        return FileResult.success(
          content: content,
          filePath: filePath,
          fileName: fileName,
          fileType: fileType,
        );
      }

      // Try UTF-8 first
      String? content;
      try {
        content = utf8.decode(bytes, allowMalformed: false);
      } catch (_) {
        // Try Latin-1 (ISO-8859-1) as fallback
        try {
          content = latin1.decode(bytes);
        } catch (_) {
          // Try system encoding with malformed allowed
          content = utf8.decode(bytes, allowMalformed: true);
        }
      }

      return FileResult.success(
        content: content,
        filePath: filePath,
        fileName: fileName,
        fileType: fileType,
      );
    } catch (e) {
      return FileResult.error('Error decoding file: $e');
    }
  }

  /// Extract text from DOCX file
  static Future<String> _extractDocxText(Uint8List bytes) async {
    return compute(_extractDocxTextIsolate, bytes);
  }

  static String _extractDocxTextIsolate(Uint8List bytes) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);

      // Find document.xml
      final documentXml = archive.findFile('word/document.xml');
      if (documentXml == null) {
        throw Exception('Invalid DOCX: document.xml not found');
      }

      final xmlContent = utf8.decode(documentXml.content);

      // Extract text from XML
      // This is a simplified extraction - handles basic text content
      final textBuffer = StringBuffer();
      final paragraphRegex = RegExp(r'<w:p[^>]*>(.*?)</w:p>', dotAll: true);
      final textRegex = RegExp(r'<w:t[^>]*>([^<]*)</w:t>');

      for (final pMatch in paragraphRegex.allMatches(xmlContent)) {
        final paragraph = pMatch.group(1) ?? '';
        for (final tMatch in textRegex.allMatches(paragraph)) {
          textBuffer.write(tMatch.group(1) ?? '');
        }
        textBuffer.writeln();
      }

      return textBuffer.toString().trim();
    } catch (e) {
      throw Exception('Error extracting DOCX text: $e');
    }
  }

  /// Save text to a file
  static Future<FileResult> saveFile(
    String content,
    String? suggestedPath,
  ) async {
    try {
      String? outputPath = suggestedPath;

      if (outputPath == null) {
        outputPath = await fp.FilePicker.platform.saveFile(
          dialogTitle: 'Save file',
          fileName: 'document.txt',
          type: fp.FileType.custom,
          allowedExtensions: _textExtensions,
        );
      }

      if (outputPath == null) {
        return FileResult.error('No save location selected');
      }

      final file = File(outputPath);
      await file.writeAsString(content, encoding: utf8);

      return FileResult.success(
        content: content,
        filePath: outputPath,
        fileName: path.basename(outputPath),
      );
    } catch (e) {
      return FileResult.error('Error saving file: $e');
    }
  }

  /// Save content as new file (Save As)
  static Future<FileResult> saveFileAs(String content) async {
    return saveFile(content, null);
  }

  /// Share text content
  static Future<void> shareText(String content, {String? fileName}) async {
    try {
      // Create temporary file for sharing
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        path.join(tempDir.path, fileName ?? 'shared_text.txt'),
      );
      await tempFile.writeAsString(content);

      await Share.shareXFiles(
        [XFile(tempFile.path)],
        text: '문서 수정기에서 공유됨',
      );
    } catch (e) {
      // Fallback to text sharing
      await Share.share(content);
    }
  }

  /// Save DOCX with replaced content
  static Future<FileResult> saveDocx(
    String originalPath,
    String newContent,
    String? outputPath,
  ) async {
    try {
      final originalFile = File(originalPath);
      if (!await originalFile.exists()) {
        return FileResult.error('Original file not found');
      }

      final bytes = await originalFile.readAsBytes();
      final newBytes = await compute(
        _replaceDocxContent,
        (bytes, newContent),
      );

      final savePath = outputPath ?? originalPath;
      final file = File(savePath);
      await file.writeAsBytes(newBytes);

      return FileResult.success(
        content: newContent,
        filePath: savePath,
        fileName: path.basename(savePath),
        fileType: FileType.docx,
      );
    } catch (e) {
      return FileResult.error('Error saving DOCX: $e');
    }
  }

  static Uint8List _replaceDocxContent((Uint8List, String) args) {
    final (bytes, newContent) = args;

    final archive = ZipDecoder().decodeBytes(bytes);
    final newArchive = Archive();

    // Split new content into paragraphs
    final paragraphs = newContent.split('\n');

    for (final file in archive) {
      if (file.name == 'word/document.xml') {
        // Replace content in document.xml
        final xmlContent = utf8.decode(file.content);
        final newXml = _replaceDocxParagraphs(xmlContent, paragraphs);
        final newFile = ArchiveFile(
          file.name,
          newXml.length,
          utf8.encode(newXml),
        );
        newArchive.addFile(newFile);
      } else {
        newArchive.addFile(file);
      }
    }

    return Uint8List.fromList(ZipEncoder().encode(newArchive)!);
  }

  static String _replaceDocxParagraphs(String xml, List<String> paragraphs) {
    // This is a simplified replacement
    // It finds existing paragraphs and replaces their text content
    final paragraphRegex = RegExp(r'<w:p[^>]*>.*?</w:p>', dotAll: true);
    final matches = paragraphRegex.allMatches(xml).toList();

    if (matches.isEmpty || paragraphs.isEmpty) {
      return xml;
    }

    String result = xml;
    int paragraphIndex = 0;

    for (final match in matches) {
      if (paragraphIndex >= paragraphs.length) break;

      final originalParagraph = match.group(0)!;
      final newText = paragraphs[paragraphIndex];

      // Create new paragraph with same structure but new text
      final textRegex = RegExp(r'(<w:t[^>]*>)[^<]*(</w:t>)');
      if (textRegex.hasMatch(originalParagraph)) {
        final newParagraph = originalParagraph.replaceFirst(
          textRegex,
          '\$1$newText\$2',
        );
        result = result.replaceFirst(originalParagraph, newParagraph);
      }

      paragraphIndex++;
    }

    return result;
  }

  /// Get file size in human readable format
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
