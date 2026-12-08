import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../features/navigation/presentation/bloc/navigation_event.dart';
import 'paper_icon.dart';

/// The 5-tab bottom bar: Home, Explore, Search, Saved, Settings.
class PaperBottomNav extends StatelessWidget {
  const PaperBottomNav({
    super.key,
    required this.activeTab,
    required this.onTabSelected,
  });

  final AppTab activeTab;
  final ValueChanged<AppTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = [
      (AppTab.home, PaperIcons.home, l10n.tabHome, l10n.semanticsTabHome),
      (AppTab.worlds, PaperIcons.explore, l10n.tabWorlds, l10n.semanticsTabWorlds),
      (AppTab.search, PaperIcons.search, l10n.tabSearch, l10n.semanticsTabSearch),
      (AppTab.bookmarks, PaperIcons.saved, l10n.tabSaved, l10n.semanticsTabSaved),
      (AppTab.settings, PaperIcons.settings, l10n.tabSettings, l10n.semanticsTabSettings),
    ];

    return Material(
      color: AppColors.card,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Row(
              children: [
                for (final (tab, icon, label, semanticLabel) in tabs)
                  Expanded(
                    child: _NavItem(
                      icon: icon,
                      label: label,
                      semanticLabel: semanticLabel,
                      selected: tab == activeTab,
                      onTap: () => onTabSelected(tab),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final String icon;
  final String label;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.saffronText : AppColors.muted;
    return Semantics(
      label: semanticLabel,
      button: true,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PaperIcon(icon, size: 22, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  12,
                  weight: FontWeight.w700,
                  color: color,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
