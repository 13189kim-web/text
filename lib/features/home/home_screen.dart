import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../batch_replace/batch_replace_screen.dart';
import '../editor/editor_screen.dart';
import '../history/history_screen.dart';
import '../josa_correction/josa_correction_screen.dart';
import '../settings/settings_screen.dart';
import '../templates/templates_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        Widget page;
        switch (settings.name) {
          case '/':
            page = const EditorScreen();
            break;
          case '/batch-replace':
            page = const BatchReplaceScreen();
            break;
          case '/josa-correction':
            page = const JosaCorrectionScreen();
            break;
          case '/history':
            page = const HistoryScreen();
            break;
          case '/templates':
            page = const TemplatesScreen();
            break;
          case '/settings':
            page = const SettingsScreen();
            break;
          default:
            page = const EditorScreen();
        }
        return MaterialPageRoute(
          builder: (context) => page,
          settings: settings,
        );
      },
    );
  }
}
