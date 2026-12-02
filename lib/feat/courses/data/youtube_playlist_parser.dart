import 'dart:convert';

import 'models/course_lesson.dart';

class YoutubePlaylistParser {
  const YoutubePlaylistParser._();

  static String? extractPlaylistTitle(String html) {
    try {
      final data = _decodeInitialData(html);
      if (data is Map) {
        final metaTitle = _findText(
          data['metadata']?['playlistMetadataRenderer']?['title'],
        );
        if (metaTitle.isNotEmpty) return metaTitle;
        final headerTitle = _findText(
          data['header']?['playlistHeaderRenderer']?['title'],
        );
        if (headerTitle.isNotEmpty) return headerTitle;
      }
    } catch (_) {}

    final titleMatch = RegExp(
      r'<title>(.*?)</title>',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(html);
    if (titleMatch != null) {
      final cleaned = titleMatch
          .group(1)!
          .replaceAll(RegExp(r'\s*-\s*YouTube\s*$', caseSensitive: false), '')
          .trim();
      if (cleaned.isNotEmpty) return cleaned;
    }
    return null;
  }

  static List<CourseLesson> parse(String html) {
    final initialData = _decodeInitialData(html);
    final lessonsById = <String, CourseLesson>{};

    void visit(dynamic node) {
      if (node is Map) {
        final lockup = node['lockupViewModel'];
        if (lockup is Map) {
          final id = lockup['contentId'] as String?;
          final title = _findText(
            lockup['metadata']?['lockupMetadataViewModel']?['title'],
          );
          if (id != null && id.isNotEmpty && title.isNotEmpty) {
            lessonsById.putIfAbsent(
              id,
              () => CourseLesson(
                id: id,
                videoId: id,
                title: title,
                durationSeconds: _findDurationSeconds(lockup),
              ),
            );
          }
        }

        final renderer = node['playlistVideoRenderer'];
        if (renderer is Map) {
          final id = renderer['videoId'] as String?;
          final title = _findText(renderer['title']);
          if (id != null && id.isNotEmpty && title.isNotEmpty) {
            lessonsById.putIfAbsent(
              id,
              () => CourseLesson(
                id: id,
                videoId: id,
                title: title,
                durationSeconds: _findDurationSeconds(renderer),
              ),
            );
          }
        }
        for (final value in node.values) {
          visit(value);
        }
      } else if (node is List) {
        for (final value in node) {
          visit(value);
        }
      }
    }

    visit(initialData);
    if (lessonsById.isEmpty) {
      throw const FormatException(
        'The YouTube page did not contain playlist video entries.',
      );
    }
    return lessonsById.values.toList();
  }

  static dynamic _decodeInitialData(String html) {
    final assignment = RegExp(
      r'(?:var\s+)?ytInitialData\s*=\s*',
    ).firstMatch(html);
    if (assignment == null) {
      throw const FormatException('YouTube playlist data was not found.');
    }
    final start = html.indexOf('{', assignment.end);
    if (start < 0) {
      throw const FormatException('YouTube playlist data was incomplete.');
    }

    var depth = 0;
    var inString = false;
    var escaped = false;
    for (var index = start; index < html.length; index++) {
      final character = html[index];
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (character == r'\') {
          escaped = true;
        } else if (character == '"') {
          inString = false;
        }
        continue;
      }
      if (character == '"') {
        inString = true;
      } else if (character == '{') {
        depth++;
      } else if (character == '}' && --depth == 0) {
        return jsonDecode(html.substring(start, index + 1));
      }
    }
    throw const FormatException('YouTube playlist data was truncated.');
  }

  static String _findText(dynamic node) {
    if (node is String) return node.trim();
    if (node is Map) {
      for (final key in const ['content', 'simpleText', 'text', 'label']) {
        final value = node[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
      final runs = node['runs'];
      if (runs is List) {
        return runs
            .map((run) => run is Map ? run['text'] as String? ?? '' : '')
            .join()
            .trim();
      }
      for (final value in node.values) {
        final result = _findText(value);
        if (result.isNotEmpty) return result;
      }
    } else if (node is List) {
      for (final value in node) {
        final result = _findText(value);
        if (result.isNotEmpty) return result;
      }
    }
    return '';
  }

  static int _findDurationSeconds(dynamic node) {
    if (node is Map) {
      for (final key in const [
        'thumbnailOverlayTimeStatusRenderer',
        'thumbnailBadgeViewModel',
        'lengthText',
        'accessibilityContext',
        'accessibilityData',
      ]) {
        final text = _findText(node[key]);
        final seconds = _parseDuration(text);
        if (seconds > 0) return seconds;
      }
      for (final value in node.values) {
        final seconds = _findDurationSeconds(value);
        if (seconds > 0) return seconds;
      }
    } else if (node is List) {
      for (final value in node) {
        final seconds = _findDurationSeconds(value);
        if (seconds > 0) return seconds;
      }
    }
    return 0;
  }

  static int _parseDuration(String value) {
    final normalized = value
        .replaceAllMapped(
          RegExp('[٠-٩۰-۹]'),
          (match) => String.fromCharCode(
            match.group(0)!.codeUnitAt(0) <= 0x0669
                ? match.group(0)!.codeUnitAt(0) - 0x0660 + 0x30
                : match.group(0)!.codeUnitAt(0) - 0x06f0 + 0x30,
          ),
        )
        .trim();
    final timestamp = RegExp(
      r'(?:(\d+):)?(\d{1,2}):(\d{2})',
    ).firstMatch(normalized);
    if (timestamp != null) {
      final hours = int.tryParse(timestamp.group(1) ?? '') ?? 0;
      final minutes = int.tryParse(timestamp.group(2)!) ?? 0;
      final seconds = int.tryParse(timestamp.group(3)!) ?? 0;
      return hours * 3600 + minutes * 60 + seconds;
    }

    final hours =
        _unitValue(normalized, r'(\d+)\s*(?:hours?|hrs?|stunden?)\b') ??
        _arabicUnitValue(normalized, r'(\d+)\s*(?:ساعة|ساعات)', const {
          'ساعة': 1,
        });
    final minutes =
        _unitValue(normalized, r'(\d+)\s*(?:minutes?|mins?)\b') ??
        _arabicUnitValue(normalized, r'(\d+)\s*(?:دقيقة|دقائق)', const {
          'دقيقة': 1,
          'دقيقتان': 2,
          'دقيقتين': 2,
        });
    final seconds =
        _unitValue(normalized, r'(\d+)\s*(?:seconds?|secs?)\b') ??
        _arabicUnitValue(normalized, r'(\d+)\s*(?:ثانية|ثوان)', const {
          'ثانية': 1,
          'ثانيتان': 2,
          'ثانيتين': 2,
        });
    final standaloneArabicHours =
        normalized.contains('ساعتان') || normalized.contains('ساعتين')
        ? 2
        : normalized.contains('ساعة')
        ? 1
        : 0;
    final standaloneArabicMinutes =
        normalized.contains('دقيقتان') || normalized.contains('دقيقتين')
        ? 2
        : normalized.contains('دقيقة')
        ? 1
        : 0;
    final standaloneArabicSeconds =
        normalized.contains('ثانيتان') || normalized.contains('ثانيتين')
        ? 2
        : normalized.contains('ثانية')
        ? 1
        : 0;
    return ((hours ?? standaloneArabicHours) * 3600) +
        ((minutes ?? standaloneArabicMinutes) * 60) +
        (seconds ?? standaloneArabicSeconds);
  }

  static int? _unitValue(String text, String pattern) {
    final match = RegExp(pattern, caseSensitive: false).firstMatch(text);
    return int.tryParse(match?.group(1) ?? '');
  }

  static int? _arabicUnitValue(
    String text,
    String pattern,
    Map<String, int> implicitValues,
  ) {
    final match = RegExp(pattern).firstMatch(text);
    if (match == null) return null;
    final number = int.tryParse(match.group(1) ?? '');
    if (number != null) return number;
    for (final entry in implicitValues.entries) {
      if (text.contains(entry.key)) return entry.value;
    }
    return null;
  }
}
