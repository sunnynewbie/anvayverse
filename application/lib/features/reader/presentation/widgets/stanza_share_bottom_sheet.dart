import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../bloc/reader_event.dart';
import '../services/sacred_share_service.dart';
import 'sacred_share_card.dart';

class StanzaShareBottomSheet extends StatefulWidget {
  final String workTitleGu;
  final String workTitleEn;
  final String stanzaLabel;
  final int stanzaOrder;
  final int totalStanzas;
  final String textPrimary;
  final String? textSecondary;
  final String workSlug;
  final ScriptMode initialScriptMode;
  final List<ShareStanzaItem>? availableStanzas;

  const StanzaShareBottomSheet({
    super.key,
    required this.workTitleGu,
    required this.workTitleEn,
    required this.stanzaLabel,
    required this.stanzaOrder,
    required this.totalStanzas,
    required this.textPrimary,
    this.textSecondary,
    required this.workSlug,
    this.initialScriptMode = ScriptMode.gu,
    this.availableStanzas,
  });

  static Future<void> show(
    BuildContext context, {
    required String workTitleGu,
    required String workTitleEn,
    required String stanzaLabel,
    required int stanzaOrder,
    required int totalStanzas,
    required String textPrimary,
    String? textSecondary,
    required String workSlug,
    ScriptMode initialScriptMode = ScriptMode.gu,
    List<ShareStanzaItem>? availableStanzas,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StanzaShareBottomSheet(
        workTitleGu: workTitleGu,
        workTitleEn: workTitleEn,
        stanzaLabel: stanzaLabel,
        stanzaOrder: stanzaOrder,
        totalStanzas: totalStanzas,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        workSlug: workSlug,
        initialScriptMode: initialScriptMode,
        availableStanzas: availableStanzas,
      ),
    );
  }

  @override
  State<StanzaShareBottomSheet> createState() => _StanzaShareBottomSheetState();
}

class _StanzaShareBottomSheetState extends State<StanzaShareBottomSheet> {
  final GlobalKey _repaintKey = GlobalKey();
  final SacredShareService _shareService = const SacredShareService();

  late ShareCardFormat _format;
  late ShareCardTheme _theme;
  late ScriptMode _scriptMode;
  late Set<int> _selectedOrders;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _format = ShareCardFormat.story;
    _theme = ShareCardTheme.kesari;
    _scriptMode = widget.initialScriptMode;
    _selectedOrders = {widget.stanzaOrder};
  }

  List<ShareStanzaItem> get _effectiveAvailableStanzas {
    if (widget.availableStanzas != null && widget.availableStanzas!.isNotEmpty) {
      return widget.availableStanzas!;
    }
    return [
      ShareStanzaItem(
        order: widget.stanzaOrder,
        label: widget.stanzaLabel,
        textPrimary: widget.textPrimary,
        textSecondary: widget.textSecondary,
      ),
    ];
  }

  List<ShareStanzaItem> get _selectedStanzas {
    final list = _effectiveAvailableStanzas
        .where((s) => _selectedOrders.contains(s.order))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    if (list.isEmpty) {
      return [_effectiveAvailableStanzas.first];
    }
    return list;
  }

  String get _webFallbackUrl {
    final sorted = _selectedOrders.toList()..sort();
    final first = sorted.isNotEmpty ? sorted.first : widget.stanzaOrder;
    return 'https://anvay.app/r/${widget.workSlug}/$first';
  }

  String get _shareCaption {
    final selected = _selectedStanzas;
    final firstLine = selected.first.textPrimary.split('\n').first.trim();
    final snippet = firstLine.length > 45 ? '${firstLine.substring(0, 42)}...' : firstLine;
    final stanzaLabel = selected.length == 1
        ? selected.first.label
        : '${selected.first.label} ${selected.first.order}–${selected.last.order}';
    return '"$snippet" — ${widget.workTitleGu} ($stanzaLabel) • $_webFallbackUrl';
  }

  Future<void> _handleShareAction(Future<void> Function() action) async {
    if (_isGenerating) return;
    setState(() => _isGenerating = true);

    try {
      // Small tick to ensure RepaintBoundary has finished layout
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not share card: $e'),
            backgroundColor: AppColors.destructive,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _shareToInstagram() async {
    await _handleShareAction(() async {
      final pngBytes = await _shareService.capturePng(_repaintKey);
      if (pngBytes == null) throw Exception('Image capture failed');

      final file = await _shareService.writeTempPng(pngBytes, prefix: 'anvay_story');
      if (file == null) throw Exception('Could not write temporary file');

      await _shareService.shareToInstagramStories(
        imageFile: file,
        contentUrl: _webFallbackUrl,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Card ready! Link copied for Story Link Sticker 🔗'),
            backgroundColor: AppColors.saffron,
            duration: Duration(seconds: 3),
          ),
        );
      }
    });
  }

  Future<void> _shareToWhatsApp() async {
    await _handleShareAction(() async {
      final pngBytes = await _shareService.capturePng(_repaintKey);
      if (pngBytes == null) throw Exception('Image capture failed');

      final file = await _shareService.writeTempPng(pngBytes, prefix: 'anvay_wa');
      if (file == null) throw Exception('Could not write temporary file');

      await _shareService.shareToWhatsApp(
        imageFile: file,
        text: _shareCaption,
      );
    });
  }

  Future<void> _shareGeneral() async {
    await _handleShareAction(() async {
      final pngBytes = await _shareService.capturePng(_repaintKey);
      if (pngBytes == null) throw Exception('Image capture failed');

      final file = await _shareService.writeTempPng(pngBytes, prefix: 'anvay_card');
      if (file == null) throw Exception('Could not write temporary file');

      await _shareService.shareGeneral(
        imageFile: file,
        text: _shareCaption,
      );
    });
  }

  Future<void> _copyLink() async {
    await _shareService.copyLink(_webFallbackUrl);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link copied to clipboard! 🔗'),
          backgroundColor: AppColors.saffron,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.90;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: AppColors.pearlSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderAlt,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header Title Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Share ${widget.stanzaLabel}',
                    style: AppTypography.cardTitle.copyWith(fontSize: 16),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: AppColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.border),

            // Scrollable Content: Live Preview & Customizers
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Live Card Preview Area
                    Center(
                      child: Container(
                        constraints: BoxConstraints(
                          maxHeight: _format == ShareCardFormat.story ? 440 : 260,
                          maxWidth: 260,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1A000000),
                              blurRadius: 14,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: RepaintBoundary(
                          key: _repaintKey,
                          child: SacredShareCard(
                            workTitleGu: widget.workTitleGu,
                            workTitleEn: widget.workTitleEn,
                            workSlug: widget.workSlug,
                            stanzas: _selectedStanzas,
                            totalStanzas: widget.totalStanzas,
                            format: _format,
                            theme: _theme,
                            scriptMode: _scriptMode,
                          ),
                        ),
                      ),
                    ),

                    if (_effectiveAvailableStanzas.length > 1) ...[
                      const SizedBox(height: 16),
                      _buildSectionHeader('Select Stanzas (${_selectedOrders.length} selected)'),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _effectiveAvailableStanzas.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (ctx, index) {
                            final item = _effectiveAvailableStanzas[index];
                            final isSelected = _selectedOrders.contains(item.order);
                            return FilterChip(
                              label: Text(
                                '${item.order}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.saffron,
                              backgroundColor: AppColors.cardSurface,
                              showCheckmark: false,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: isSelected ? AppColors.saffron : AppColors.border,
                                ),
                              ),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    if (_selectedOrders.length >= 6) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Maximum 6 stanzas can be shared in a single card'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                      return;
                                    }
                                    _selectedOrders.add(item.order);
                                  } else {
                                    if (_selectedOrders.length > 1) {
                                      _selectedOrders.remove(item.order);
                                    }
                                  }
                                });
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.add, size: 14),
                            label: const Text('Add Next', style: TextStyle(fontSize: 11)),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              foregroundColor: AppColors.saffron,
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            ),
                            onPressed: () {
                              final maxOrder = _selectedOrders.fold(0, (m, o) => o > m ? o : m);
                              if (maxOrder < widget.totalStanzas) {
                                if (_selectedOrders.length >= 6) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Maximum 6 stanzas reached')),
                                  );
                                  return;
                                }
                                setState(() => _selectedOrders.add(maxOrder + 1));
                              }
                            },
                          ),
                          if (_selectedOrders.length > 1) ...[
                            const SizedBox(width: 6),
                            TextButton.icon(
                              icon: const Icon(Icons.refresh, size: 14),
                              label: const Text('Only This Stanza', style: TextStyle(fontSize: 11)),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                foregroundColor: AppColors.textMuted,
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              ),
                              onPressed: () {
                                setState(() => _selectedOrders = {widget.stanzaOrder});
                              },
                            ),
                          ],
                        ],
                      ),
                    ],

                    const SizedBox(height: 18),

                    // Format Toggle: Story vs Post
                    _buildSectionHeader('Format / Aspect Ratio'),
                    const SizedBox(height: 6),
                    Row(
                      children: ShareCardFormat.values.map((fmt) {
                        final isSelected = _format == fmt;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(
                                fmt.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.saffron,
                              backgroundColor: AppColors.cardSurface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: isSelected ? AppColors.saffron : AppColors.border,
                                ),
                              ),
                              onSelected: (_) => setState(() => _format = fmt),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 14),

                    // Theme Selector: Kesari / Mandir / Pavitra
                    _buildSectionHeader('Card Theme'),
                    const SizedBox(height: 6),
                    Row(
                      children: ShareCardTheme.values.map((th) {
                        final isSelected = _theme == th;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: InkWell(
                              onTap: () => setState(() => _theme = th),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: th.backgroundGradient,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected ? AppColors.saffronBright : th.borderColor,
                                    width: isSelected ? 2.5 : 1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  th.name.split(' ').first,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: th.textColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 14),

                    // Script Mode Selector
                    _buildSectionHeader('Script / Translation'),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildScriptChip('Primary', ScriptMode.gu),
                        if (widget.textSecondary != null && widget.textSecondary!.isNotEmpty) ...[
                          _buildScriptChip('IAST / Phonetics', ScriptMode.iast),
                          _buildScriptChip('Dual Script', ScriptMode.dual),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const Divider(height: 1, color: AppColors.border),

            // Bottom Action Bar: Instant Social Sharing
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      // Instagram Stories Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isGenerating ? null : _shareToInstagram,
                          icon: const Icon(Icons.auto_stories, size: 18),
                          label: const Text('Instagram Stories', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC13584), // Instagram gradient base
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // WhatsApp Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isGenerating ? null : _shareToWhatsApp,
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: const Text('WhatsApp', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366), // WhatsApp brand green
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      // More Options (System Share)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isGenerating ? null : _shareGeneral,
                          icon: const Icon(Icons.share, size: 16),
                          label: const Text('More Options', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.borderAlt),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Copy Link
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isGenerating ? null : _copyLink,
                          icon: const Icon(Icons.link, size: 16),
                          label: const Text('Copy Link', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.borderAlt),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: AppColors.textSecondary,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildScriptChip(String label, ScriptMode mode) {
    final isSelected = _scriptMode == mode;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: ChoiceChip(
          label: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
          selected: isSelected,
          selectedColor: AppColors.saffron,
          backgroundColor: AppColors.cardSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: isSelected ? AppColors.saffron : AppColors.border,
            ),
          ),
          onSelected: (_) => setState(() => _scriptMode = mode),
        ),
      ),
    );
  }
}
