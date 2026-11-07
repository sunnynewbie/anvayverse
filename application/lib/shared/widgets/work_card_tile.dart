import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/localization/app_localizations.dart';
import '../../features/library/domain/entities/work_entity.dart';

/// Highly reusable devotional work card tile matching Figma 1:1
class WorkCardTile extends StatelessWidget {
  final WorkEntity work;
  final VoidCallback onTap;

  const WorkCardTile({
    super.key,
    required this.work,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final langCode = Localizations.localeOf(context).languageCode;
    final title = work.title.forLocale(langCode);
    final deity = work.deity.forLocale(langCode);
    final form = work.form.forLocale(langCode);

    return Semantics(
      label: '$title, ${work.title.gujlish}, $deity, $form, ${work.durationMin ?? 5} ${l10n.durationMin}',
      hint: l10n.readWorkHint,
      button: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x06000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                work.title.forLocale(Localizations.localeOf(context).languageCode),
                                style: AppTypography.cardTitle,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (work.isNewDeity) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.saffronLight,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: AppColors.saffron.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  AppLocalizations.of(context).newDeity,
                                  style: const TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.saffron,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${work.title.gujlish} ${work.authorName != null ? "• ${work.authorName}" : ""}',
                          style: AppTypography.cardSubtitle,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _buildMetaBadge(
                              work.deity.forLocale(Localizations.localeOf(context).languageCode),
                              isAccent: true,
                            ),
                            _buildMetaBadge(
                              work.form.forLocale(Localizations.localeOf(context).languageCode),
                            ),
                            if (work.durationMin != null)
                              Text(
                                '• ${work.durationMin} ${AppLocalizations.of(context).durationMin}',
                                style: AppTypography.badgeText.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: AppColors.saffron,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetaBadge(String text, {bool isAccent = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isAccent ? AppColors.saffronLight : AppColors.cardAlt,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isAccent ? AppColors.saffron.withValues(alpha: 0.2) : AppColors.border,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          fontWeight: isAccent ? FontWeight.bold : FontWeight.w500,
          color: isAccent ? AppColors.saffron : AppColors.textSecondary,
        ),
      ),
    );
  }
}

