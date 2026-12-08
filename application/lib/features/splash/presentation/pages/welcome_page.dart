import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/localization/story_strings.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../../katha/presentation/widgets/katha_progressive_image.dart';

/// Remembers whether the welcome screen is still due.
abstract final class FirstRun {
  static const _seenKey = 'welcome_seen';

  /// Anyone who has already chosen a language or read a story is not new.
  static Future<bool> isDue() async {
    final prefs = await SharedPreferences.getInstance();
    return !prefs.containsKey(_seenKey) &&
        !prefs.containsKey('app_language_code') &&
        !prefs.containsKey('katha_reading_positions_v1');
  }

  static Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenKey, true);
  }
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({
    super.key,
    this.artUrl = '/assets/images/katha/variants/blue_jackal_scene_1_dyer_vat_full.webp',
  });

  /// The picture under the logo; tests pass none.
  final String? artUrl;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  static const _languages = [
    ('gu', 'ગુજરાતી', 'Gujarati'),
    ('hi', 'हिन्दी', 'Hindi'),
    ('en', 'English', 'English'),
  ];

  late String _chosen;

  @override
  void initState() {
    super.initState();
    final current = context.read<LocaleBloc>().state.locale.languageCode;
    _chosen = _languages.any((l) => l.$1 == current) ? current : 'gu';
  }

  Future<void> _start() async {
    context.read<LocaleBloc>().add(ChangeLocaleEvent(Locale(_chosen)));
    await FirstRun.markSeen();
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 18,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/branding/app_icon.png',
                            width: 40,
                            height: 40,
                            excludeFromSemantics: true,
                          ),
                        ),
                        Text(
                          'ANVAY',
                          style: AppTypography.display(20).copyWith(letterSpacing: 2),
                        ),
                      ],
                    ),
                    Container(
                      foregroundDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: KathaProgressiveImage(assetUrl: widget.artUrl),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        Text(
                          l10n.story('welcomeTitle'),
                          style: AppTypography.display(30, height: 1.15),
                        ),
                        Text(
                          l10n.story('welcomeBody'),
                          style: AppTypography.body(16, color: AppColors.muted),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        Text(
                          l10n.story('chooseLanguage'),
                          style: AppTypography.body(
                            13,
                            weight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                        for (final (code, native, english) in _languages)
                          _languageCard(code, native, english),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        PrimaryPillButton(
                          label: storyStrings[_chosen]!['startReading']!,
                          height: 52,
                          onPressed: _start,
                        ),
                        Text(
                          l10n.story('changeAnytime'),
                          textAlign: TextAlign.center,
                          style: AppTypography.meta(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _languageCard(String code, String native, String english) {
    final selected = code == _chosen;
    return Semantics(
      container: true,
      label: '$native, $english',
      inMutuallyExclusiveGroup: true,
      checked: selected,
      onTap: () => setState(() => _chosen = code),
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.card : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? AppColors.saffron : AppColors.line,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _chosen = code),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        native,
                        style: AppTypography.body(18, weight: FontWeight.w700, height: 1.3),
                      ),
                      Text(english, style: AppTypography.meta()),
                    ],
                  ),
                ),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? AppColors.saffron : AppColors.switchOff,
                      width: selected ? 7 : 2,
                    ),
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
