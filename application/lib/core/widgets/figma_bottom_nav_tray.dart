import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_typography.dart';
import '../localization/app_localizations.dart';
import '../../features/navigation/presentation/bloc/navigation_event.dart';

/// Story World 5-Tab Bottom Navigation Tray
/// 5 Tabs: Home, Worlds, Search, Saved, Settings
class FigmaBottomNavTray extends StatelessWidget {
  final AppTab activeTab;
  final ValueChanged<AppTab> onTabSelected;

  const FigmaBottomNavTray({
    super.key,
    required this.activeTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.pearlSurface,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildTabItem(
              tab: AppTab.home,
              icon: '🏠',
              label: l10n.tabHome,
              semanticLabel: l10n.semanticsTabHome,
            ),
            _buildTabItem(
              tab: AppTab.worlds,
              icon: '🌌',
              label: l10n.tabWorlds,
              semanticLabel: l10n.semanticsTabWorlds,
            ),
            _buildTabItem(
              tab: AppTab.search,
              icon: '🔍',
              label: l10n.tabSearch,
              semanticLabel: l10n.semanticsTabSearch,
            ),
            _buildTabItem(
              tab: AppTab.bookmarks,
              icon: '🔖',
              label: l10n.tabSaved,
              semanticLabel: l10n.semanticsTabSaved,
            ),
            _buildTabItem(
              tab: AppTab.settings,
              icon: '⚙️',
              label: l10n.tabSettings,
              semanticLabel: l10n.semanticsTabSettings,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required AppTab tab,
    required String icon,
    required String label,
    required String semanticLabel,
  }) {
    final isActive = activeTab == tab;

    return Expanded(
      child: Semantics(
        label: semanticLabel,
        button: true,
        selected: isActive,
        child: InkWell(
          onTap: () => onTabSelected(tab),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  icon,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: (isActive
                          ? AppTypography.navLabelActive
                          : AppTypography.navLabelInactive)
                      .copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

