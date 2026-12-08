import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../services/sacred_share_service.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/indic_transliterator.dart';
import '../bloc/reader_bloc.dart';
import '../widgets/sacred_share_card.dart';
import '../widgets/stanza_share_bottom_sheet.dart';

class SacredPoojaReaderPage extends StatefulWidget {
  final String? initialWorkSlug;
  final int? initialStanzaIndex;

  const SacredPoojaReaderPage({
    super.key,
    this.initialWorkSlug,
    this.initialStanzaIndex,
  });

  @override
  State<SacredPoojaReaderPage> createState() => _SacredPoojaReaderPageState();
}

class _SacredPoojaReaderPageState extends State<SacredPoojaReaderPage> {
  final ScrollController _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  bool _didInitialScroll = false;

  @override
  void initState() {
    super.initState();
    // Keep screen awake during sacred chanting
    try {
      const SacredShareService().setWakelock(true);
    } catch (_) {}

    if (widget.initialWorkSlug != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<ReaderBloc>().add(OpenWorkBySlugEvent(widget.initialWorkSlug!));
        }
      });
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    try {
      const SacredShareService().setWakelock(false);
    } catch (_) {}
    super.dispose();
  }

  List<ShareStanzaItem> _buildShareStanzaItems({
    required dynamic work,
    required String langCode,
  }) {
    final int total = (work.stanzas.length as int);
    return [
      for (int i = 0; i < total; i++) ...[
        () {
          final st = work.stanzas[i];
          final String original = st.text;
          final String? deva = st.textDeva;
          final String localized;
          if ((langCode == 'hi' || langCode == 'sa' || langCode == 'mr') &&
              deva != null &&
              deva.isNotEmpty) {
            localized = deva;
          } else {
            localized = IndicTransliterator.transliterate(original, langCode);
          }
          return ShareStanzaItem(
            order: i + 1,
            label: st.label.forLocale(langCode),
            textPrimary: localized,
            textSecondary: st.iast,
          );
        }(),
      ],
    ];
  }

  void _handleAutoScroll(bool isScrolling, double speed) {
    _autoScrollTimer?.cancel();
    if (isScrolling) {
      _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
        if (_scrollController.hasClients) {
          final max = _scrollController.position.maxScrollExtent;
          final current = _scrollController.offset;
          if (current < max) {
            _scrollController.jumpTo(current + (1.2 * speed));
          } else {
            timer.cancel();
            if (mounted) {
              context.read<ReaderBloc>().add(const ToggleAutoScrollEvent());
            }
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReaderBloc, ReaderState>(
      listener: (context, state) {
        _handleAutoScroll(state.isAutoScrolling, state.scrollSpeed);
        if (!_didInitialScroll &&
            widget.initialStanzaIndex != null &&
            state.activeWork != null &&
            state.activeWork!.stanzas.isNotEmpty) {
          _didInitialScroll = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              final targetIdx = (widget.initialStanzaIndex! - 1)
                  .clamp(0, state.activeWork!.stanzas.length - 1);
              final max = _scrollController.position.maxScrollExtent;
              if (max > 0) {
                final targetOffset = max * (targetIdx / state.activeWork!.stanzas.length);
                _scrollController.animateTo(
                  targetOffset,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                );
              }
            }
          });
        }
      },
      builder: (context, state) {
        if (state.isLoading) {
          return const Scaffold(
            backgroundColor: AppColors.pearlSurface,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.saffron),
            ),
          );
        }

        final work = state.activeWork;
        final l10n = AppLocalizations.of(context);
        final langCode = Localizations.localeOf(context).languageCode;
        if (work == null) {
          final errorText = state.errorMessage == 'unableToLoadWork'
              ? l10n.unableToLoadWork
              : (state.errorMessage ?? l10n.noPoojaSelected);
          return Scaffold(
            backgroundColor: AppColors.pearlSurface,
            body: Center(
              child: Text(
                errorText,
                style: AppTypography.cardSubtitle,
              ),
            ),
          );
        }

        final localizedTitle = work.title.forLocale(langCode);

        return Scaffold(
          backgroundColor: AppColors.pearlSurface,
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    // Header Bar (Figma Frame 7:1365)
                    _buildReaderHeader(
                      context: context,
                      titleGu: localizedTitle,
                      titleEng: work.title.gujlish,
                      work: work,
                      currentShlokaIndex: state.currentShlokaIndex,
                      scriptMode: state.scriptMode,
                      langCode: langCode,
                    ),

                    // Script Mode Toggle Bar (Figma 1:1)
                    _buildScriptModeBar(context, state.scriptMode),

                    // Stanzas Content
                    Expanded(
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (notification) {
                          if (_scrollController.hasClients && work.stanzas.isNotEmpty) {
                            final max = _scrollController.position.maxScrollExtent;
                            if (max > 0) {
                              final progress = (_scrollController.offset / max).clamp(0.0, 1.0);
                              final newIndex = ((work.stanzas.length - 1) * progress).floor();
                              if (newIndex != state.currentShlokaIndex) {
                                context.read<ReaderBloc>().add(UpdateShlokaProgressEvent(newIndex));
                              }
                            }
                          }
                          return false;
                        },
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                          itemCount: work.stanzas.length + 1,
                          itemBuilder: (context, index) {
                            if (index == work.stanzas.length) {
                              return _buildEndingBenediction(localizedTitle, langCode);
                            }
                            final stanza = work.stanzas[index];
                            final allItems = _buildShareStanzaItems(work: work, langCode: langCode);
                            return _buildStanzaCard(
                              stanzaNumber: index + 1,
                              totalCount: work.stanzas.length,
                              label: stanza.label.forLocale(langCode),
                              originalText: stanza.text,
                              devaText: stanza.textDeva,
                              iastText: stanza.iast,
                              scriptMode: state.scriptMode,
                              fontSize: state.fontSize,
                              langCode: langCode,
                              workTitleGu: localizedTitle,
                              workTitleEn: work.title.gujlish,
                              workSlug: work.slug,
                              availableStanzas: allItems,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                // Docked Hands-Free Pooja Sanctuary Audio & Scroll Dock (Figma Frame 7:1381)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _buildHandsFreeDock(
                    context: context,
                    isAutoScrolling: state.isAutoScrolling,
                    fontSize: state.fontSize,
                    currentIndex: state.currentShlokaIndex + 1,
                    totalCount: work.stanzas.length,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReaderHeader({
    required BuildContext context,
    required String titleGu,
    required String titleEng,
    required dynamic work,
    required int currentShlokaIndex,
    required ScriptMode scriptMode,
    required String langCode,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.pearlSurface,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Semantics(
            label: AppLocalizations.of(context).semanticsBack,
            button: true,
            child: InkWell(
              onTap: () => context.pop(),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_back_ios, size: 14, color: AppColors.textSecondary),
                    Text(AppLocalizations.of(context).back, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  titleGu,
                  style: AppTypography.cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                Text(
                  titleEng,
                  style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: 'Share verse',
                button: true,
                child: InkWell(
                  onTap: () {
                    final int total = (work.stanzas.length as int);
                    if (total > 0) {
                      final int idx = currentShlokaIndex.clamp(0, total - 1).toInt();
                      final st = work.stanzas[idx];
                      final allItems = _buildShareStanzaItems(work: work, langCode: langCode);
                      StanzaShareBottomSheet.show(
                        context,
                        workTitleGu: titleGu,
                        workTitleEn: titleEng,
                        stanzaLabel: st.label.forLocale(langCode),
                        stanzaOrder: idx + 1,
                        totalStanzas: total,
                        textPrimary: allItems[idx].textPrimary,
                        textSecondary: st.iast,
                        workSlug: work.slug,
                        initialScriptMode: scriptMode,
                        availableStanzas: allItems,
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: AppColors.saffronLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.saffron.withValues(alpha: 0.3)),
                    ),
                    child: const Icon(Icons.share_outlined, size: 14, color: AppColors.saffron),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.saffronLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.saffron.withValues(alpha: 0.3)),
                ),
                child: Text(
                  AppLocalizations.of(context).poojaMode,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.saffron),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScriptModeBar(BuildContext context, ScriptMode currentMode) {
    final l10n = AppLocalizations.of(context);
    final langCode = Localizations.localeOf(context).languageCode;
    final localeItem = AppLocale.findByCode(langCode);

    // Dynamic button labels reflecting the current selected localization language
    final String primaryScriptLabel;
    final String secondaryScriptLabel;
    final ScriptMode primaryMode;
    final ScriptMode secondaryMode;

    if (langCode == 'en') {
      primaryScriptLabel = 'English';
      primaryMode = ScriptMode.iast;
      secondaryScriptLabel = 'ગુજરાતી';
      secondaryMode = ScriptMode.gu;
    } else {
      primaryScriptLabel = localeItem.nativeName; // e.g. हिन्दी, ગુજરાતી, संस्कृतम्, मराठी, বাংলা, தமிழ், తెలుగు
      primaryMode = ScriptMode.gu;
      secondaryScriptLabel = 'English';
      secondaryMode = ScriptMode.iast;
    }

    return Container(
      color: AppColors.cardAlt,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                _buildScriptButton(context, primaryScriptLabel, primaryMode, currentMode),
                _buildScriptButton(context, l10n.scriptDual, ScriptMode.dual, currentMode),
                _buildScriptButton(context, secondaryScriptLabel, secondaryMode, currentMode),
              ],
            ),
          ),
          Row(
            children: [
              Text(l10n.wakeLock, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
              Text(l10n.wakeLockOn, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.onlineSuccess)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScriptButton(BuildContext context, String label, ScriptMode mode, ScriptMode activeMode) {
    final isActive = mode == activeMode;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: '${l10n.semanticsSelectScript}: $label',
      selected: isActive,
      button: true,
      child: InkWell(
        onTap: () {
          context.read<ReaderBloc>().add(SetScriptModeEvent(mode));
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.saffron : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStanzaCard({
    required int stanzaNumber,
    required int totalCount,
    required String label,
    required String originalText,
    String? devaText,
    String? iastText,
    required ScriptMode scriptMode,
    required double fontSize,
    required String langCode,
    required String workTitleGu,
    required String workTitleEn,
    required String workSlug,
    required List<ShareStanzaItem> availableStanzas,
  }) {
    // If the language uses Devanagari (Hindi, Sanskrit, Marathi) and textDeva is available, use it directly!
    // Otherwise transliterate original Gujarati text into the selected script.
    final String localizedScriptText;
    if ((langCode == 'hi' || langCode == 'sa' || langCode == 'mr') &&
        devaText != null &&
        devaText.isNotEmpty) {
      localizedScriptText = devaText;
    } else {
      localizedScriptText = IndicTransliterator.transliterate(originalText, langCode);
    }

    return Semantics(
      label: '$label, ${AppLocalizations.of(context).shlok} $stanzaNumber / $totalCount: $localizedScriptText',
      container: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x06000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.saffron,
                    letterSpacing: 0.5,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${AppLocalizations.of(context).shlok} $stanzaNumber / $totalCount',
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      label: 'Share $label',
                      button: true,
                      child: InkWell(
                        onTap: () {
                          StanzaShareBottomSheet.show(
                            context,
                            workTitleGu: workTitleGu,
                            workTitleEn: workTitleEn,
                            stanzaLabel: label,
                            stanzaOrder: stanzaNumber,
                            totalStanzas: totalCount,
                            textPrimary: localizedScriptText,
                            textSecondary: iastText,
                            workSlug: workSlug,
                            initialScriptMode: scriptMode,
                            availableStanzas: availableStanzas,
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.share_outlined,
                            size: 15,
                            color: AppColors.saffron,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (langCode == 'en') ...[
              // English mode: Primary shows IAST phonetic chanting, Secondary shows Gujarati
              if (scriptMode == ScriptMode.iast || scriptMode == ScriptMode.dual)
                Text(
                  iastText ?? originalText,
                  style: AppTypography.stanzaIast(fontSize),
                ),
              if (scriptMode == ScriptMode.dual && originalText.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(color: AppColors.border, height: 1),
                ),
              if (scriptMode == ScriptMode.gu || (scriptMode == ScriptMode.dual && iastText != null))
                Text(
                  originalText,
                  style: AppTypography.stanzaGujarati(fontSize),
                ),
            ] else ...[
              // Indian Language mode: Primary shows the selected language's script
              if (scriptMode == ScriptMode.gu || scriptMode == ScriptMode.dual)
                Text(
                  localizedScriptText,
                  style: AppTypography.stanzaGujarati(fontSize),
                ),
              if (scriptMode == ScriptMode.dual && iastText != null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(color: AppColors.border, height: 1),
                ),
              if ((scriptMode == ScriptMode.iast || scriptMode == ScriptMode.dual) && iastText != null)
                Text(
                  iastText,
                  style: AppTypography.stanzaIast(fontSize),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEndingBenediction(String localizedTitle, String langCode) {
    String benediction;
    switch (langCode) {
      case 'hi':
      case 'sa':
      case 'mr':
        benediction = '॥ इति श्री $localizedTitle सम्पूर्णम् ॥';
        break;
      case 'bn':
        benediction = '॥ ইতি শ্রী $localizedTitle সম্পূর্ণম্ ॥';
        break;
      case 'te':
        benediction = '॥ ఇతి శ్రీ $localizedTitle సంపూర్ణమ్ ॥';
        break;
      case 'ta':
        benediction = '॥ இதி ஸ்ரீ $localizedTitle சம்பூர்ணம் ॥';
        break;
      case 'en':
        benediction = '|| Iti Shri $localizedTitle Sampoornam ||';
        break;
      case 'gu':
      default:
        benediction = '॥ ઇતિ શ્રી $localizedTitle સંપૂર્ણમ્ ॥';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      alignment: Alignment.center,
      child: Text(
        benediction,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.saffron,
        ),
      ),
    );
  }

  Widget _buildHandsFreeDock({
    required BuildContext context,
    required bool isAutoScrolling,
    required double fontSize,
    required int currentIndex,
    required int totalCount,
  }) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.98),
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Auto-scroll toggle
            Semantics(
              label: isAutoScrolling ? l10n.semanticsAutoScrollPause : l10n.semanticsAutoScrollPlay,
              button: true,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.read<ReaderBloc>().add(const ToggleAutoScrollEvent());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isAutoScrolling ? Colors.red.shade700 : AppColors.saffron,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                icon: Icon(isAutoScrolling ? Icons.pause : Icons.play_arrow, size: 16),
                label: Text(isAutoScrolling ? l10n.pauseBtn : l10n.autoScrollBtn, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),

            // Font size stepper (A-, 22 pt, A+)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.cardAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Semantics(
                    label: l10n.semanticsFontDecrease,
                    button: true,
                    child: IconButton(
                      icon: const Icon(Icons.remove, size: 14, color: AppColors.textSecondary),
                      onPressed: () => context.read<ReaderBloc>().add(const AdjustFontSizeEvent(-2)),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  Text(
                    '${fontSize.toInt()} pt',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.saffron),
                  ),
                  Semantics(
                    label: l10n.semanticsFontIncrease,
                    button: true,
                    child: IconButton(
                      icon: const Icon(Icons.add, size: 14, color: AppColors.textSecondary),
                      onPressed: () => context.read<ReaderBloc>().add(const AdjustFontSizeEvent(2)),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),

            // Shloka counter
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.pathProgress, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
                Text(
                  '$currentIndex / $totalCount ${l10n.shlok}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.saffron),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

