class AppStrings {
  AppStrings._();

  // App info
  static const String appName = '문서 수정기';
  static const String appVersion = '1.0.0';

  // Default regex flags
  static const String defaultRegexFlags = 'g';

  // File extensions
  static const List<String> supportedTextExtensions = ['txt', 'md', 'json', 'xml', 'html', 'css', 'js', 'dart'];
  static const List<String> supportedDocxExtensions = ['docx'];

  // Default templates
  static const Map<String, Map<String, String>> defaultTemplates = {
    'duplicateSpaces': {
      'name': 'Duplicate Spaces',
      'pattern': r'\s{2,}',
      'replacement': ' ',
      'description': 'Replace multiple spaces with single space',
    },
    'trailingSpaces': {
      'name': 'Trailing Spaces',
      'pattern': r'[ \t]+$',
      'replacement': '',
      'description': 'Remove trailing spaces from lines',
    },
    'leadingSpaces': {
      'name': 'Leading Spaces',
      'pattern': r'^[ \t]+',
      'replacement': '',
      'description': 'Remove leading spaces from lines',
    },
    'emptyLines': {
      'name': 'Empty Lines',
      'pattern': r'\n{3,}',
      'replacement': '\n\n',
      'description': 'Replace multiple empty lines with single empty line',
    },
    'chineseCharacters': {
      'name': 'Chinese Characters',
      'pattern': r'[\u4e00-\u9fff]+',
      'replacement': '',
      'description': 'Detect untranslated Chinese characters',
    },
    'fullWidthPunctuation': {
      'name': 'Full Width Punctuation',
      'pattern': r'[，。！？；：]',
      'replacement': '',
      'description': 'Detect full-width punctuation marks',
    },
  };
}
