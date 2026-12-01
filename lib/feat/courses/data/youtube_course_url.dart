class YoutubeCourseUrl {
  const YoutubeCourseUrl._();

  static Uri? tryParse(String value) {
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

    return playlistId(uri) != null || videoId(uri) != null ? uri : null;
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

  static bool _isYoutubeHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == 'youtu.be' ||
        normalized == 'youtube.com' ||
        normalized.endsWith('.youtube.com') ||
        normalized == 'youtube-nocookie.com' ||
        normalized.endsWith('.youtube-nocookie.com');
  }
}
