import 'package:flutter_bloc/flutter_bloc.dart';
import 'navigation_event.dart';
import 'navigation_state.dart';

export 'navigation_event.dart';
export 'navigation_state.dart';

class NavigationBloc extends Bloc<NavigationEvent, NavigationState> {
  NavigationBloc() : super(const NavigationState()) {
    on<ChangeTabEvent>((event, emit) {
      if (event.tab == state.currentTab) return;
      final newHistory = List<AppTab>.from(state.tabHistory);
      if (event.tab == AppTab.home) {
        emit(state.copyWith(
          currentTab: AppTab.home,
          tabHistory: const [AppTab.home],
        ));
        return;
      }
      newHistory.remove(event.tab);
      newHistory.add(event.tab);
      if (!newHistory.contains(AppTab.home)) {
        newHistory.insert(0, AppTab.home);
      }
      emit(state.copyWith(
        currentTab: event.tab,
        tabHistory: newHistory,
      ));
    });

    on<PopTabEvent>((event, emit) {
      if (state.tabHistory.length > 1) {
        final newHistory = List<AppTab>.from(state.tabHistory);
        newHistory.removeLast();
        final prevTab = newHistory.last;
        emit(state.copyWith(
          currentTab: prevTab,
          tabHistory: newHistory,
        ));
      } else {
        emit(state.copyWith(
          currentTab: AppTab.home,
          tabHistory: const [AppTab.home],
        ));
      }
    });
  }
}
