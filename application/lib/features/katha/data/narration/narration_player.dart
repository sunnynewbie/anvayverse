import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:equatable/equatable.dart';
import 'package:just_audio/just_audio.dart';

/// Where playback is within a queue of clips.
class NarrationProgress extends Equatable {
  final int clip;
  final Duration position;
  final Duration? duration;

  const NarrationProgress({
    this.clip = 0,
    this.position = Duration.zero,
    this.duration,
  });

  @override
  List<Object?> get props => [clip, position, duration];
}

/// Plays a queue of audio clips. An interface so tests need no device audio.
abstract class NarrationPlayer {
  Stream<bool> get playingStream;
  Stream<NarrationProgress> get progressStream;

  /// Fires when the last clip of the queue ends.
  Stream<void> get completedStream;

  Future<void> load(List<Uri> clips);
  Future<void> play();
  Future<void> pause();

  /// Back to the start of the first clip.
  Future<void> rewind();
  Future<void> setSpeed(double speed);
  Future<void> dispose();
}

class JustAudioNarrationPlayer implements NarrationPlayer {
  final AudioPlayer _player = AudioPlayer();
  bool _sessionReady = false;

  @override
  Stream<bool> get playingStream => _player.playingStream;

  @override
  Stream<NarrationProgress> get progressStream => _player.positionStream.map(
        (position) => NarrationProgress(
          clip: _player.currentIndex ?? 0,
          position: position,
          duration: _player.duration,
        ),
      );

  @override
  Stream<void> get completedStream => _player.processingStateStream
      .distinct()
      .where((state) => state == ProcessingState.completed);

  @override
  Future<void> load(List<Uri> clips) async {
    if (!_sessionReady) {
      // Spoken audio: pause for calls and duck correctly.
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      _sessionReady = true;
    }
    await _player.stop();
    await _player.setAudioSources([for (final uri in clips) AudioSource.uri(uri)]);
  }

  @override
  Future<void> play() async {
    // just_audio's play() only completes when playback stops.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> rewind() => _player.seek(Duration.zero, index: 0);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> dispose() => _player.dispose();
}
