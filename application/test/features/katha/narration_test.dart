import 'dart:async';

import 'package:bhaktivaani/features/katha/data/narration/narration_player.dart';
import 'package:bhaktivaani/features/katha/domain/entities/segment.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/narration/katha_narration_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeNarrationPlayer implements NarrationPlayer {
  final playing = StreamController<bool>.broadcast();
  final progress = StreamController<NarrationProgress>.broadcast();
  final completed = StreamController<void>.broadcast();
  List<Uri> loaded = const [];
  double speed = 1;
  int rewinds = 0;
  bool failToLoad = false;
  bool disposed = false;

  @override
  Stream<bool> get playingStream => playing.stream;
  @override
  Stream<NarrationProgress> get progressStream => progress.stream;
  @override
  Stream<void> get completedStream => completed.stream;
  @override
  Future<void> load(List<Uri> clips) async {
    if (failToLoad) throw Exception('404');
    loaded = clips;
  }

  @override
  Future<void> play() async => playing.add(true);
  @override
  Future<void> pause() async => playing.add(false);
  @override
  Future<void> rewind() async => rewinds++;
  @override
  Future<void> setSpeed(double value) async => speed = value;
  @override
  Future<void> dispose() async => disposed = true;
}

KathaSegment _segment({List<String> audio = const [], Map<String, dynamic>? narration}) =>
    KathaSegment.fromJson({
      'id': 's',
      'lang': 'gu',
      'blocks': [
        {'id': 'p', 'type': 'paragraph', 'text': 'x'},
        for (final path in audio)
          {'id': path, 'type': 'paragraph', 'text': 'x', 'audioUrl': path},
      ],
      'narration': ?narration,
    });

void main() {
  const base = 'https://example.test';

  group('narrationClips', () {
    test('uses the paragraph clips of the asked language only', () {
      final segment = _segment(audio: ['/a/1.mp3', '/a/2.mp3']);
      expect(narrationClips(segment, 'gu', baseUrl: base).map((u) => '$u'),
          ['$base/a/1.mp3', '$base/a/2.mp3']);
      expect(narrationClips(segment, 'hi', baseUrl: base), isEmpty);
    });

    test('falls back to the full recording', () {
      final segment = _segment(narration: {
        'gu': {'fullAudioUrl': '/a/full.mp3'},
      });
      expect(narrationClips(segment, 'gu', baseUrl: base).single.path, '/a/full.mp3');
    });
  });

  group('KathaNarrationCubit', () {
    late FakeNarrationPlayer player;
    late KathaNarrationCubit cubit;

    setUp(() {
      player = FakeNarrationPlayer();
      cubit = KathaNarrationCubit(player: player);
    });
    tearDown(() => cubit.close());

    test('a scene without audio is unavailable', () async {
      await cubit.loadScene(_segment(), 'gu');
      await cubit.toggle();
      await pumpEventQueue();
      expect(cubit.state.available, isFalse);
      expect(cubit.state.playing, isFalse);
    });

    test('a clip that fails to load leaves narration unavailable', () async {
      player.failToLoad = true;
      await cubit.loadScene(_segment(audio: ['/a/1.mp3']), 'gu');
      expect(cubit.state.available, isFalse);
    });

    test('loads, auto-plays and toggles', () async {
      await cubit.loadScene(_segment(audio: ['/a/1.mp3']), 'gu', autoPlay: true);
      await pumpEventQueue();
      expect(cubit.state.available, isTrue);
      expect(cubit.state.playing, isTrue);
      await cubit.toggle();
      await pumpEventQueue();
      expect(cubit.state.playing, isFalse);
    });

    test('speed cycles and carries to the next scene', () async {
      await cubit.cycleSpeed();
      expect(cubit.state.speed, 1.25);
      await cubit.loadScene(_segment(audio: ['/a/1.mp3']), 'gu');
      expect(player.speed, 1.25);
      await cubit.cycleSpeed();
      await cubit.cycleSpeed();
      expect(cubit.state.speed, 1);
    });

    test('reports progress across clips', () async {
      await cubit.loadScene(_segment(audio: ['/a/1.mp3', '/a/2.mp3']), 'gu');
      player.progress.add(const NarrationProgress(
        clip: 1,
        position: Duration(seconds: 5),
        duration: Duration(seconds: 10),
      ));
      await pumpEventQueue();
      expect(cubit.state.fraction, 0.75);
    });

    test('finishing rewinds and signals the scene is done', () async {
      var finished = 0;
      cubit.sceneFinished.listen((_) => finished++);
      await cubit.loadScene(_segment(audio: ['/a/1.mp3']), 'gu', autoPlay: true);
      player.completed.add(null);
      await pumpEventQueue();
      expect(finished, 1);
      expect(player.rewinds, 1);
      expect(cubit.state.playing, isFalse);
    });

    test('closing releases the player', () async {
      await cubit.close();
      expect(player.disposed, isTrue);
    });
  });
}
