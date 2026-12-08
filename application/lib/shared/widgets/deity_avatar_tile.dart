import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/localization/app_localizations.dart';
import '../../features/deities/domain/entities/deity_entity.dart';

/// Reusable circular deity avatar tile matching Figma 1:1
class DeityAvatarTile extends StatelessWidget {
  final DeityEntity deity;
  final VoidCallback onTap;

  const DeityAvatarTile({
    super.key,
    required this.deity,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final langCode = Localizations.localeOf(context).languageCode;
    final deityName = deity.nameForLocale(langCode);
    final l10n = AppLocalizations.of(context);

    return Semantics(
      label: '$deityName, ${deity.gujlish}',
      hint: l10n.viewDeityWorksHint,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 58,
          margin: const EdgeInsets.only(right: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.border,
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: (deity.avatarUrl != null && deity.avatarUrl!.isNotEmpty)
                          ? Image.asset(
                              deity.avatarUrl!,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Center(
                                child: Text(deity.icon, style: const TextStyle(fontSize: 22)),
                              ),
                            )
                          : Center(
                              child: Text(deity.icon, style: const TextStyle(fontSize: 22)),
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                deityName,
                style: AppTypography.cardTitle.copyWith(fontSize: 11),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

