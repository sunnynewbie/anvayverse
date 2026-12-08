import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../localization/app_localizations.dart';

/// A custom widget to display when an uncaught Flutter error occurs.
/// It replaces the default red error screen with a user‑friendly UI matching ANVAY.
class CustomErrorWidget extends StatelessWidget {
  final FlutterErrorDetails details;

  const CustomErrorWidget(this.details, {super.key});

  @override
  Widget build(BuildContext context) {
    AppLocalizations? l10n;
    try {
      l10n = AppLocalizations.of(context);
    } catch (_) {}
    final errorTitle = l10n?.loadError ?? 'Something went wrong';
    final retryText = l10n?.retry ?? 'Retry';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.saffron),
            const SizedBox(height: 16),
            Text(
              errorTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              details.exceptionAsString(),
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _restartApp(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.saffron,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(retryText),
            ),
          ],
        ),
      ),
    );
  }

  void _restartApp(BuildContext context) {
    try {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (_) {}
  }
}
