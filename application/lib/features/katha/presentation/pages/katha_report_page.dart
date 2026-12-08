import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/report.dart';
import '../bloc/report/katha_report_bloc.dart';
import '../bloc/report/katha_report_event.dart';
import '../bloc/report/katha_report_state.dart';
import '../widgets/katha_app_bar.dart';

class KathaReportPage extends StatefulWidget {
  final String? storyId;
  final String? segmentId;

  const KathaReportPage({
    super.key,
    this.storyId,
    this.segmentId,
  });

  @override
  State<KathaReportPage> createState() => _KathaReportPageState();
}

class _KathaReportPageState extends State<KathaReportPage> {
  final TextEditingController _descController = TextEditingController();
  KathaReportCategory _selectedCategory = KathaReportCategory.factualInaccuracy;

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.katha);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeLanguage = context.watch<LocaleBloc>().state.locale.languageCode;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.pearlSurface,
        appBar: KathaAppBar(
          title: activeLanguage == 'gu' ? 'ભૂલ જણાવો • Report Issue' : 'Report Issue',
          subtitle: 'પ્રમાણિકતા અને ગુણવત્તા સુધારણા',
          onBack: () => _handleBack(context),
        ),
        body: BlocConsumer<KathaReportBloc, KathaReportState>(
          listener: (context, state) {
            if (state is KathaReportSuccess) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppColors.cardSurface,
                  title: const Row(
                    children: [
                      Icon(Icons.check_circle, color: AppColors.onlineSuccess),
                      SizedBox(width: 8),
                      Text('આભાર • Submitted', style: AppTypography.cardTitle),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeLanguage == 'gu'
                            ? 'આપનો પ્રતિસાદ સ્વીકારવામાં આવ્યો છે. સંપાદકીય ટીમ આની સમીક્ષા કરશે.'
                            : 'Your report has been received and will be reviewed by editorial.',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'સંદર્ભ ક્રમાંક (Reference ID):\n${state.reportId}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.saffron),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _handleBack(context);
                      },
                      child: const Text('સમજાઈ ગયું (OK)'),
                    ),
                  ],
                ),
              );
            }
          },
          builder: (context, state) {
            final isSubmitting = state is KathaReportSubmitting;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activeLanguage == 'gu' ? 'સમસ્યાનો પ્રકાર પસંદ કરો' : 'Select Category',
                    style: AppTypography.sectionHeader,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<KathaReportCategory>(
                        value: _selectedCategory,
                        isExpanded: true,
                        onChanged: (cat) {
                          if (cat != null) setState(() => _selectedCategory = cat);
                        },
                        items: KathaReportCategory.values.map((c) {
                          return DropdownMenuItem(
                            value: c,
                            child: Text(
                              c.getDisplayName(activeLanguage),
                              style: const TextStyle(fontSize: 13),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    activeLanguage == 'gu' ? 'વિગતવાર વર્ણન' : 'Description',
                    style: AppTypography.sectionHeader,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _descController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: activeLanguage == 'gu'
                          ? 'કૃપા કરીને ભૂલ અથવા સુધારા વિશે વિગતો લખો...'
                          : 'Describe the issue or correction in detail...',
                      filled: true,
                      fillColor: AppColors.cardSurface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.saffron),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.saffron,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () {
                              if (_descController.text.trim().isEmpty) return;
                              final rep = KathaReport(
                                // Unique across devices: the server dedupes on it.
                                id: 'rep-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(0x7fffffff)}',
                                storyId: widget.storyId,
                                segmentId: widget.segmentId,
                                category: _selectedCategory,
                                description: _descController.text.trim(),
                                languageCode: activeLanguage,
                                createdAt: DateTime.now(),
                              );
                              context.read<KathaReportBloc>().add(SubmitReportEvent(rep));
                            },
                      child: isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(activeLanguage == 'gu' ? 'મોકલો (Submit Report)' : 'Submit Report'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
