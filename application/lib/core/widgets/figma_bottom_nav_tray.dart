import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../constants/app_typography.dart';
import '../localization/app_localizations.dart';
import '../../features/navigation/presentation/bloc/navigation_event.dart';

/// Exact 1:1 Figma Bottom Navigation Tray (Frame 7:773)
/// 5 Tabs: ગૃહ (Home), દેવ દર્શન (Deity), સંગ્રહ (Library), નિત્ય નિયમ (Niyam), શોધો (Search)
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
              icon: '🪔',
              label: l10n.tabHome,
              semanticLabel: AppStrings.semanticsTabHome,
            ),
            _buildTabItem(
              tab: AppTab.deities,
              icon: '🕉️',
              label: l10n.tabDeities,
              semanticLabel: AppStrings.semanticsTabDeities,
            ),
            _buildTabItem(
              tab: AppTab.library,
              icon: '📖',
              label: l10n.tabLibrary,
              semanticLabel: AppStrings.semanticsTabLibrary,
            ),
            _buildTabItem(
              tab: AppTab.niyam,
              icon: '📿',
              label: l10n.tabNiyam,
              semanticLabel: AppStrings.semanticsTabNiyam,
            ),
            _buildTabItem(
              tab: AppTab.search,
              icon: '🔍',
              label: l10n.tabSearch,
              semanticLabel: AppStrings.semanticsTabSearch,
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

