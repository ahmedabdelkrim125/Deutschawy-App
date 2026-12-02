enum YoutubeLinkKind { playlist, video, channel }

class YoutubeCourseUrl {
  const YoutubeCourseUrl._();

  static Uri? tryParse(String value) {
    final uri = _normalizeYoutubeUri(value);
    if (uri == null) return null;
    return playlistId(uri) != null || videoId(uri) != null ? uri : null;
  }

  /// Parses playlists, videos, shorts, live streams, and YouTube channel URLs
  /// (`@handle`, `/channel/...`, `/c/...`, `/user/...`).
  static ({Uri uri, YoutubeLinkKind kind})? tryParseSmart(String value) {
    final uri = _normalizeYoutubeUri(value);
    if (uri == null) return null;
    if (playlistId(uri) != null) {
      return (uri: uri, kind: YoutubeLinkKind.playlist);
    }
    if (videoId(uri) != null) {
      return (uri: uri, kind: YoutubeLinkKind.video);
    }
    if (channelIdentifier(uri) != null) {
      return (uri: uri, kind: YoutubeLinkKind.channel);
    }
    return null;
  }

  static Uri? _normalizeYoutubeUri(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;

    final normalized =
        RegExp(r'^https?://', caseSensitive: false).hasMatch(trimmed)
        ? trimmed
        : 'https://$trimmed';
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        !_isYoutubeHost(uri.host)) {
      return null;
    }
    return uri;
  }

  static String? playlistId(Uri uri) {
    final id = uri.queryParameters['list']?.trim();
    return id == null || id.isEmpty ? null : id;
  }

  static String? videoId(Uri uri) {
    final host = uri.host.toLowerCase();
    final segments = uri.pathSegments;
    if (host == 'youtu.be') return segments.firstOrNull;

    if (segments.length > 1 &&
        const {'embed', 'live', 'shorts', 'v'}.contains(segments.first)) {
      return segments[1];
    }
    return uri.queryParameters['v'];
  }

  static String? channelIdentifier(Uri uri) {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    final first = segments.first;
    if (first.startsWith('@') && first.length > 1) return first;
    if (segments.length >= 2 &&
        const {'channel', 'c', 'user'}.contains(first.toLowerCase())) {
      return '${first.toLowerCase()}:${segments[1]}';
    }
    return null;
  }

  static bool _isYoutubeHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == 'youtu.be' ||
        normalized == 'youtube.com' ||
        normalized.endsWith('.youtube.com') ||
        normalized == 'youtube-nocookie.com' ||
        normalized.endsWith('.youtube-nocookie.com');
  }
}
