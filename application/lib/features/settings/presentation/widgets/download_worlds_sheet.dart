import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../../katha/domain/entities/universe.dart';
import '../../../katha/domain/repositories/katha_repository.dart';
import '../../../katha/domain/usecases/download_world_usecase.dart';

/// The worlds, each with a button that saves it for reading offline.
class DownloadWorldsSheet extends StatefulWidget {
  const DownloadWorldsSheet({
    super.key,
    required this.repository,
    required this.languageCode,
    required this.savePicture,
  });

  final KathaRepository repository;
  final String languageCode;
  final Future<void> Function(KathaPicture picture) savePicture;

  @override
  State<DownloadWorldsSheet> createState() => _DownloadWorldsSheetState();
}

class _DownloadWorldsSheetState extends State<DownloadWorldsSheet> {
  List<KathaUniverse>? _worlds;
  Set<String> _done = {};
  final Map<String, String> _progress = {};
  final Set<String> _failed = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final worlds = (await widget.repository.getUniverses()).dataOrNull ?? [];
    final done = await DownloadWorldUseCase.downloaded(widget.languageCode);
    if (mounted) {
      setState(() {
        _worlds = worlds;
        _done = done;
      });
    }
  }

  Future<void> _download(AppLocalizations l10n, String id) async {
    setState(() {
      _failed.remove(id);
      _progress[id] = '';
    });
    final ok = await DownloadWorldUseCase(
      widget.repository,
      savePicture: widget.savePicture,
    ).call(
      id,
      widget.languageCode,
      onProgress: (done, total) {
        if (mounted) {
          setState(() => _progress[id] =
              l10n.story('downloading', {'n': done, 'total': total}));
        }
      },
    );
    if (!mounted) return;
    setState(() {
      _progress.remove(id);
      (ok ? _done : _failed).add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final worlds = _worlds;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(l10n.story('downloadStories'), style: AppTypography.display(22)),
          Text(l10n.story('downloadNote'), style: AppTypography.meta()),
          if (worlds == null)
            const Center(child: CircularProgressIndicator(color: AppColors.saffron))
          else
            for (final world in worlds) _row(l10n, world),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations l10n, KathaUniverse world) {
    final progress = _progress[world.id];
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                world.getTitle(widget.languageCode),
                style: AppTypography.body(15, weight: FontWeight.w700),
              ),
              if (progress != null)
                Text(progress, style: AppTypography.meta())
              else if (_failed.contains(world.id))
                Text(
                  l10n.story('downloadFailed'),
                  style: AppTypography.body(13, color: AppColors.disagree),
                ),
            ],
          ),
        ),
        if (progress != null)
          const SizedBox(
            width: 44,
            height: 44,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.saffron),
            ),
          )
        else if (_done.contains(world.id))
          StatusBadge(status: StoryStatus.read, label: l10n.story('downloaded'))
        else
          OutlinePillButton(
            label: l10n.story('download'),
            onPressed: () => _download(l10n, world.id),
          ),
      ],
    );
  }
}
