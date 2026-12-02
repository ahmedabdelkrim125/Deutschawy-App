import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'vocab_repo.dart';

/// Plays German pronunciation with maximum clarity:
/// 1) Real human / natural cloud neural audio via [AudioPlayer].
/// 2) Offline fallback using [FlutterTts] tuned to the best available German
///    neural/network voice on the device.
class GermanPronunciationPlayer {
  GermanPronunciationPlayer({
    required Future<HumanAudio?> Function(String text) fetchAudio,
    ValueChanged<bool>? onPlayingChanged,
  }) : _fetchAudio = fetchAudio,
       _onPlayingChanged = onPlayingChanged {
    _stateSub = _player.onPlayerStateChanged.listen((state) {
      if (_disposed) return;
      _onPlayingChanged?.call(state == PlayerState.playing);
    });
  }

  final Future<HumanAudio?> Function(String text) _fetchAudio;
  final ValueChanged<bool>? _onPlayingChanged;

  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _stateSub;
  FlutterTts? _tts;
  bool _ttsConfigured = false;
  bool _disposed = false;

  Future<void> speak(String germanText, {double rate = 1.0}) async {
    final trimmed = germanText.trim();
    if (trimmed.isEmpty || _disposed) return;

    await stop();

    try {
      final audio = await _fetchAudio(trimmed);
      if (_disposed) return;
      if (audio != null && audio.bytes.isNotEmpty) {
        await _player.setPlaybackRate(rate);
        await _player.play(BytesSource(audio.bytes, mimeType: audio.mimeType));
        return;
      }
    } catch (error) {
      debugPrint('Cloud/human audio fallback to enhanced TTS: $error');
    }

    if (_disposed) return;
    await _speakWithBestDeviceVoice(trimmed, rate: rate);
  }

  Future<void> _speakWithBestDeviceVoice(
    String text, {
    required double rate,
  }) async {
    final tts = _tts ??= FlutterTts();
    if (!_ttsConfigured) {
      _ttsConfigured = true;
      tts.setStartHandler(() {
        if (!_disposed) _onPlayingChanged?.call(true);
      });
      tts.setCompletionHandler(() {
        if (!_disposed) _onPlayingChanged?.call(false);
      });
      tts.setCancelHandler(() {
        if (!_disposed) _onPlayingChanged?.call(false);
      });
      tts.setErrorHandler((_) {
        if (!_disposed) _onPlayingChanged?.call(false);
      });
      await tts.setLanguage('de-DE');
      await tts.setPitch(1.0);
      await _selectBestGermanVoice(tts);
    }

    // FlutterTts speechRate 0.48 sounds natural (1.0 on FlutterTts is very fast).
    final mappedRate = (0.48 * rate).clamp(0.28, 0.85);
    await tts.setSpeechRate(mappedRate);
    if (!_disposed) _onPlayingChanged?.call(true);
    await tts.speak(text);
  }

  Future<void> _selectBestGermanVoice(FlutterTts tts) async {
    try {
      final rawVoices = await tts.getVoices;
      if (rawVoices is! List) return;

      Map<String, String>? bestVoice;
      var bestScore = -1;

      for (final item in rawVoices) {
        if (item is! Map) continue;
        final locale = (item['locale'] ?? '').toString().toLowerCase();
        final name = (item['name'] ?? '').toString().toLowerCase();
        if (!locale.startsWith('de')) continue;

        var score = 0;
        if (locale == 'de-de' || locale == 'de_de') score += 30;
        if (name.contains('network')) score += 40;
        if (name.contains('neural') ||
            name.contains('wavenet') ||
            name.contains('studio') ||
            name.contains('natural') ||
            name.contains('enhanced')) {
          score += 35;
        }
        if (name.contains('local')) score += 10;
        if (name.contains('espeak')) score -= 50;

        if (score > bestScore) {
          bestScore = score;
          bestVoice = {
            'name': (item['name'] ?? '').toString(),
            'locale': (item['locale'] ?? '').toString(),
          };
        }
      }

      if (bestVoice != null && bestVoice['name']!.isNotEmpty) {
        await tts.setVoice(bestVoice);
      }
    } catch (_) {
      // Ignore platforms where voice enumeration is unsupported.
    }
  }

  Future<void> setRate(double rate) async {
    if (_disposed) return;
    await _player.setPlaybackRate(rate);
  }

  Future<void> stop() async {
    if (_disposed) return;
    await _player.stop();
    await _tts?.stop();
    _onPlayingChanged?.call(false);
  }

  Future<void> pause() async {
    if (_disposed) return;
    await _player.pause();
    await _tts?.stop();
    _onPlayingChanged?.call(false);
  }

  void dispose() {
    _disposed = true;
    _stateSub?.cancel();
    _player.dispose();
    _tts?.stop();
  }
}
