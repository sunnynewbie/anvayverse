import 'package:equatable/equatable.dart';
import 'navigation_event.dart';

class NavigationState extends Equatable {
  final AppTab currentTab;
  final List<AppTab> tabHistory;

  const NavigationState({
    this.currentTab = AppTab.home,
    this.tabHistory = const [AppTab.home],
  });

  NavigationState copyWith({
    AppTab? currentTab,
    List<AppTab>? tabHistory,
  }) {
    return NavigationState(
      currentTab: currentTab ?? this.currentTab,
      tabHistory: tabHistory ?? this.tabHistory,
    );
  }

  @override
  List<Object?> get props => [currentTab, tabHistory];
}

