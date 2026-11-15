import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../reader/presentation/bloc/reader_bloc.dart';
import '../bloc/settings_bloc.dart';

class LanguageSettingsPage extends StatefulWidget {
  final SettingsBloc? settingsBloc;

  const LanguageSettingsPage({super.key, this.settingsBloc});

  @override
  State<LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends State<LanguageSettingsPage>
    with AutomaticKeepAliveClientMixin {
  SettingsBloc get _settingsBloc =>
      widget.settingsBloc ?? context.read<SettingsBloc>();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final bloc = _settingsBloc;
    if (bloc.state.versionData == null) {
      bloc.add(const LoadContentVersionEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<LocaleBloc, LocaleState>(
      builder: (context, localeState) {
        final currentLocaleCode = localeState.locale.languageCode;

        return BlocBuilder<ReaderBloc, ReaderState>(
          builder: (context, readerState) {
            final currentScript = readerState.scriptMode;

            return RefreshIndicator(
              onRefresh: () async =>
                  _settingsBloc.add(const LoadContentVersionEvent()),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.languageSettings, style: AppTypography.sectionHeader),
                    const SizedBox(height: 1),
                    Text(
                      '૭ ભારતીય ભાષાઓ અને English (7 Indian Languages + English)',
                      style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
                    ),
                    const SizedBox(height: 16),

                    // 1. App Interface Language (All 8 Locales Grid)
                    AppContainer.card(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.interfaceLanguage,
                                  style: AppTypography.cardTitle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.saffronLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${AppLocale.all.length} ${l10n.langAvailable}',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.saffron,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.langDesc,
                            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 2.0,
                            ),
                            itemCount: AppLocale.all.length,
                            itemBuilder: (context, index) {
                              final item = AppLocale.all[index];
                              final isSelected = item.code == currentLocaleCode;
                              return _buildLanguageTile(
                                item: item,
                                isSelected: isSelected,
                                l10n: l10n,
                                onTap: () {
                                  context.read<LocaleBloc>().add(ChangeLocaleEvent(item.locale));
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2. Reader Script Style (Figma 1:1)
                    AppContainer.card(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.scriptDisplay, style: AppTypography.cardTitle),
                          const SizedBox(height: 10),
                          _buildScriptOption(
                            title: l10n.scriptOriginal,
                            subtitle: 'જય આદ્યાશક્તિ મા જય આદ્યાશક્તિ',
                            isSelected: currentScript == ScriptMode.gu,
                            onTap: () {
                              context.read<ReaderBloc>().add(const SetScriptModeEvent(ScriptMode.gu));
                            },
                          ),
                          _buildScriptOption(
                            title: 'બંને / દ્વિ-ભાષા (${l10n.dualScript})',
                            subtitle: 'મૂળ લખાણ + ગૂજલિશ ઉચ્ચારણ (IAST Phonetic)',
                            isSelected: currentScript == ScriptMode.dual,
                            onTap: () {
                              context.read<ReaderBloc>().add(const SetScriptModeEvent(ScriptMode.dual));
                            },
                          ),
                          _buildScriptOption(
                            title: 'English / Gujlish Phonetic',
                            subtitle: 'Jay Adhyashakti Maa Jay Adhyashakti',
                            isSelected: currentScript == ScriptMode.iast,
                            onTap: () {
                              context.read<ReaderBloc>().add(const SetScriptModeEvent(ScriptMode.iast));
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3. Devotional Pooja Chanting Preferences & Dynamic Version
                    BlocBuilder<SettingsBloc, SettingsState>(
                      bloc: widget.settingsBloc,
                      builder: (context, settingsState) {
                        return Column(
                          children: [
                            AppContainer.card(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
                                    child: Text(l10n.sadhanaSections, style: AppTypography.cardTitle),
                                  ),
                                  AppSwitch.tile(
                                    value: settingsState.keepAwake,
                                    title: l10n.keepAwake,
                                    subtitle: l10n.keepAwakeDesc,
                                    leading: const Icon(Icons.wb_sunny_outlined, size: 20, color: AppColors.saffron),
                                    onChanged: (val) => _settingsBloc.add(ToggleSettingsKeepAwakeEvent(val)),
                                  ),
                                  const Divider(height: 1, indent: 12, endIndent: 12, color: AppColors.border),
                                  AppSwitch.tile(
                                    value: settingsState.autoScroll,
                                    title: l10n.autoScroll,
                                    subtitle: l10n.autoScrollDesc,
                                    leading: const Icon(Icons.motion_photos_auto, size: 20, color: AppColors.saffron),
                                    onChanged: (val) => _settingsBloc.add(ToggleSettingsAutoScrollEvent(val)),
                                  ),
                                  const Divider(height: 1, indent: 12, endIndent: 12, color: AppColors.border),
                                  AppCheckbox.tile(
                                    value: settingsState.autoSync,
                                    title: l10n.autoSync,
                                    subtitle: l10n.autoSyncDesc,
                                    onChanged: (val) => _settingsBloc.add(ToggleSettingsAutoSyncEvent(val)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 4. Privacy Policy & Data Safety Link Card
                            AppContainer.card(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              child: InkWell(
                                onTap: () => context.push(AppRoutes.privacy),
                                borderRadius: BorderRadius.circular(10),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: AppColors.saffronLight,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.shield_outlined, size: 20, color: AppColors.saffron),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(l10n.privacyPolicyTitle, style: AppTypography.cardTitle),
                                          const SizedBox(height: 2),
                                          Text(l10n.privacyPolicySub, style: AppTypography.cardSubtitle.copyWith(fontSize: 10)),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // 5. Dynamic Version info
                            Center(
                              child: Column(
                                children: [
                                  if (settingsState.isLoadingVersion)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 4),
                                      child: SizedBox(
                                        height: 12,
                                        width: 12,
                                        child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.saffron),
                                      ),
                                    )
                                  else ...[
                                    Text(
                                      settingsState.versionData != null
                                          ? 'ANVAY Content v${settingsState.versionData!['version']} • શાસ્ત્રોક્ત અને પ્રામાણિક'
                                          : 'ANVAY Version 2.4 • શાસ્ત્રોક્ત અને પ્રામાણિક',
                                      style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      settingsState.versionData != null
                                          ? l10n.apiActive
                                          : l10n.offlineMode,
                                      style: const TextStyle(fontSize: 9, color: AppColors.saffron),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLanguageTile({
    required AppLocaleItem item,
    required bool isSelected,
    required AppLocalizations l10n,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: '${item.nativeName}, ${item.englishName}',
      hint: l10n.selectLanguageHint,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.saffronLight : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.saffron : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.nativeName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? AppColors.saffron : AppColors.textPrimary,
                              fontFamilyFallback: AppTypography.fontFallbacks,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.isPrimary) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.saffron,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              l10n.primaryLang,
                              style: const TextStyle(fontSize: 7, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      item.englishName,
                      style: TextStyle(
                        fontSize: 9,
                        color: isSelected ? AppColors.saffron.withValues(alpha: 0.8) : AppColors.textMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, size: 16, color: AppColors.saffron),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScriptOption({
    required String title,
    required String subtitle,
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.saffronLight.withValues(alpha: 0.5) : AppColors.cardAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.saffron : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  Text(subtitle, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, size: 16, color: AppColors.saffron),
          ],
        ),
      ),
    );
  }
}
