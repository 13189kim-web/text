import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HomeTab {
  editor,
  batchReplace,
  josaCorrection,
  history,
  templates,
  settings,
}

class HomeState {
  final HomeTab currentTab;
  final bool isDrawerOpen;

  const HomeState({
    this.currentTab = HomeTab.editor,
    this.isDrawerOpen = false,
  });

  HomeState copyWith({
    HomeTab? currentTab,
    bool? isDrawerOpen,
  }) {
    return HomeState(
      currentTab: currentTab ?? this.currentTab,
      isDrawerOpen: isDrawerOpen ?? this.isDrawerOpen,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  HomeNotifier() : super(const HomeState());

  void setTab(HomeTab tab) {
    state = state.copyWith(currentTab: tab);
  }

  void toggleDrawer() {
    state = state.copyWith(isDrawerOpen: !state.isDrawerOpen);
  }

  void closeDrawer() {
    state = state.copyWith(isDrawerOpen: false);
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier();
});
