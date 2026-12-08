import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/api_endpoints.dart';
import '../../../data/narration/narration_player.dart';
import '../../../domain/entities/segment.dart';

/// The recorded audio for one scene in one language: the paragraph clips, or
/// else the single recording named in the segment's narration entry.
List<Uri> narrationClips(KathaSegment segment, String languageCode, {String? baseUrl}) {
  var paths = [
    for (final block in segment.localizedBlocks[languageCode] ?? const [])
      if (block.audioUrl?.isNotEmpty ?? false) block.audioUrl!,
  ];
  if (paths.isEmpty) {
    final entry = segment.narration[languageCode];
    final full = entry is Map ? (entry['fullAudioUrl'] ?? entry['url']) : entry;
    if (full is String && full.isNotEmpty) paths = [full];
  }
  final base = Uri.parse(baseUrl ?? ApiEndpoints.defaultBaseUrl);
  return [for (final path in paths) base.resolve(path)];
}

class KathaNarrationState extends Equatable {
  /// Whether the current scene has audio that loaded.
  final bool available;
  final bool playing;
  final double speed;
  final int clipCount;
  final NarrationProgress progress;

  const KathaNarrationState({
    this.available = false,
    this.playing = false,
    this.speed = 1,
    this.clipCount = 0,
    this.progress = const NarrationProgress(),
  });

  /// 0–1 through the scene, weighting every clip equally.
  double get fraction {
    final length = progress.duration?.inMilliseconds ?? 0;
    if (clipCount == 0 || length == 0) return 0;
    final inClip = (progress.position.inMilliseconds / length).clamp(0.0, 1.0);
    return ((progress.clip + inClip) / clipCount).clamp(0.0, 1.0);
  }

  KathaNarrationState copyWith({
    bool? available,
    bool? playing,
    double? speed,
    int? clipCount,
    NarrationProgress? progress,
  }) {
    return KathaNarrationState(
      available: available ?? this.available,
      playing: playing ?? this.playing,
      speed: speed ?? this.speed,
      clipCount: clipCount ?? this.clipCount,
      progress: progress ?? this.progress,
    );
  }

  @override
  List<Object?> get props => [available, playing, speed, clipCount, progress];
}

class KathaNarrationCubit extends Cubit<KathaNarrationState> {
  static const List<double> speeds = [1, 1.25, 1.5];

  final NarrationPlayer player;
  final _sceneFinished = StreamController<void>.broadcast();
  late final List<StreamSubscription<dynamic>> _subscriptions;
  int _request = 0;

  KathaNarrationCubit({required this.player}) : super(const KathaNarrationState()) {
    _subscriptions = [
      player.playingStream.listen((playing) => emit(state.copyWith(playing: playing))),
      player.progressStream.listen((progress) => emit(state.copyWith(progress: progress))),
      player.completedStream.listen((_) => _onCompleted()),
    ];
  }

  /// Fires when a scene's narration has played to the end, for auto-advance.
  Stream<void> get sceneFinished => _sceneFinished.stream;

  Future<void> loadScene(
    KathaSegment segment,
    String languageCode, {
    bool autoPlay = false,
  }) async {
    final request = ++_request;
    await player.pause();
    final clips = narrationClips(segment, languageCode);
    emit(KathaNarrationState(speed: state.speed));
    if (clips.isEmpty) return;
    try {
      await player.load(clips);
      // A quicker swipe has already asked for another scene.
      if (request != _request || isClosed) return;
      await player.setSpeed(state.speed);
      emit(state.copyWith(available: true, clipCount: clips.length));
      if (autoPlay) await player.play();
    } catch (_) {
      // Offline or a missing file: the scene simply has no narration.
    }
  }

  Future<void> toggle() async {
    if (!state.available) return;
    await (state.playing ? player.pause() : player.play());
  }

  Future<void> cycleSpeed() async {
    final next = speeds[(speeds.indexOf(state.speed) + 1) % speeds.length];
    emit(state.copyWith(speed: next));
    await player.setSpeed(next);
  }

  Future<void> stop() async {
    _request++;
    await player.pause();
  }

  Future<void> _onCompleted() async {
    await player.pause();
    await player.rewind();
    _sceneFinished.add(null);
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _sceneFinished.close();
    await player.dispose();
    return super.close();
  }
}
