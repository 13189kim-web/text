import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appName': 'RegexPen',
      'editor': 'Editor',
      'batchReplace': 'Batch Replace',
      'josaCorrection': 'Josa Correction',
      'history': 'History',
      'templates': 'Templates',
      'settings': 'Settings',
      'find': 'Find',
      'replace': 'Replace',
      'replaceAll': 'Replace All',
      'save': 'Save',
      'saveAs': 'Save As',
      'open': 'Open',
      'new': 'New',
      'undo': 'Undo',
      'redo': 'Redo',
      'cancel': 'Cancel',
      'apply': 'Apply',
      'preview': 'Preview',
      'scan': 'Scan',
      'delete': 'Delete',
      'edit': 'Edit',
      'add': 'Add',
      'close': 'Close',
      'selectAll': 'Select All',
      'deselectAll': 'Deselect All',
      'noMatches': 'No matches found',
      'matchesFound': '{count} matches found',
      'replacementsCount': '{count} replacements',
      'correctionsFound': '{count} corrections found',
      'allCorrect': 'All josa usages are correct',
      'unsavedChanges': 'Unsaved Changes',
      'unsavedChangesMessage':
          'You have unsaved changes. Do you want to save before continuing?',
      'discard': 'Discard',
      'theme': 'Theme',
      'themeSystem': 'System',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'language': 'Language',
      'fontSize': 'Font Size',
      'lineNumbers': 'Line Numbers',
      'autoSave': 'Auto-save',
      'about': 'About',
      'version': 'Version',
      'resetSettings': 'Reset Settings',
    },
    'ko': {
      'appName': 'RegexPen',
      'editor': '편집기',
      'batchReplace': '일괄 치환',
      'josaCorrection': '조사 교정',
      'history': '기록',
      'templates': '템플릿',
      'settings': '설정',
      'find': '찾기',
      'replace': '바꾸기',
      'replaceAll': '모두 바꾸기',
      'save': '저장',
      'saveAs': '다른 이름으로 저장',
      'open': '열기',
      'new': '새 문서',
      'undo': '실행 취소',
      'redo': '다시 실행',
      'cancel': '취소',
      'apply': '적용',
      'preview': '미리보기',
      'scan': '검사',
      'delete': '삭제',
      'edit': '편집',
      'add': '추가',
      'close': '닫기',
      'selectAll': '모두 선택',
      'deselectAll': '모두 해제',
      'noMatches': '일치하는 항목이 없습니다',
      'matchesFound': '{count}개 찾음',
      'replacementsCount': '{count}개 치환',
      'correctionsFound': '{count}개 교정 필요',
      'allCorrect': '모든 조사가 올바르게 사용되었습니다',
      'unsavedChanges': '저장되지 않은 변경사항',
      'unsavedChangesMessage': '저장되지 않은 변경사항이 있습니다. 저장하시겠습니까?',
      'discard': '무시',
      'theme': '테마',
      'themeSystem': '시스템',
      'themeLight': '라이트',
      'themeDark': '다크',
      'language': '언어',
      'fontSize': '글꼴 크기',
      'lineNumbers': '줄 번호',
      'autoSave': '자동 저장',
      'about': '정보',
      'version': '버전',
      'resetSettings': '설정 초기화',
    },
  };

  String get appName => _localizedValues[locale.languageCode]!['appName']!;
  String get editor => _localizedValues[locale.languageCode]!['editor']!;
  String get batchReplace =>
      _localizedValues[locale.languageCode]!['batchReplace']!;
  String get josaCorrection =>
      _localizedValues[locale.languageCode]!['josaCorrection']!;
  String get history => _localizedValues[locale.languageCode]!['history']!;
  String get templates => _localizedValues[locale.languageCode]!['templates']!;
  String get settings => _localizedValues[locale.languageCode]!['settings']!;
  String get find => _localizedValues[locale.languageCode]!['find']!;
  String get replace => _localizedValues[locale.languageCode]!['replace']!;
  String get replaceAll =>
      _localizedValues[locale.languageCode]!['replaceAll']!;
  String get save => _localizedValues[locale.languageCode]!['save']!;
  String get saveAs => _localizedValues[locale.languageCode]!['saveAs']!;
  String get open => _localizedValues[locale.languageCode]!['open']!;
  String get newDoc => _localizedValues[locale.languageCode]!['new']!;
  String get undo => _localizedValues[locale.languageCode]!['undo']!;
  String get redo => _localizedValues[locale.languageCode]!['redo']!;
  String get cancel => _localizedValues[locale.languageCode]!['cancel']!;
  String get apply => _localizedValues[locale.languageCode]!['apply']!;
  String get preview => _localizedValues[locale.languageCode]!['preview']!;
  String get scan => _localizedValues[locale.languageCode]!['scan']!;
  String get delete => _localizedValues[locale.languageCode]!['delete']!;
  String get edit => _localizedValues[locale.languageCode]!['edit']!;
  String get add => _localizedValues[locale.languageCode]!['add']!;
  String get close => _localizedValues[locale.languageCode]!['close']!;
  String get selectAll =>
      _localizedValues[locale.languageCode]!['selectAll']!;
  String get deselectAll =>
      _localizedValues[locale.languageCode]!['deselectAll']!;
  String get noMatches =>
      _localizedValues[locale.languageCode]!['noMatches']!;
  String get theme => _localizedValues[locale.languageCode]!['theme']!;
  String get language => _localizedValues[locale.languageCode]!['language']!;
  String get fontSize => _localizedValues[locale.languageCode]!['fontSize']!;
  String get about => _localizedValues[locale.languageCode]!['about']!;
  String get version => _localizedValues[locale.languageCode]!['version']!;

  String matchesFound(int count) {
    return _localizedValues[locale.languageCode]!['matchesFound']!
        .replaceAll('{count}', count.toString());
  }

  String replacementsCount(int count) {
    return _localizedValues[locale.languageCode]!['replacementsCount']!
        .replaceAll('{count}', count.toString());
  }

  String correctionsFound(int count) {
    return _localizedValues[locale.languageCode]!['correctionsFound']!
        .replaceAll('{count}', count.toString());
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ko'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
