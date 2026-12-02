class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.receivedAt,
    this.source = 'firebase',
    this.read = false,
    this.route,
    this.data = const {},
  });

  final String id;
  final String title;
  final String body;
  final DateTime receivedAt;
  final String source; // 'firebase', 'announcement', 'local'
  final bool read;
  final String? route;
  final Map<String, dynamic> data;

  AppNotificationItem copyWith({bool? read}) => AppNotificationItem(
    id: id,
    title: title,
    body: body,
    receivedAt: receivedAt,
    source: source,
    read: read ?? this.read,
    route: route,
    data: data,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'receivedAt': receivedAt.toIso8601String(),
    'source': source,
    'read': read,
    'route': route,
    'data': data,
  };

  factory AppNotificationItem.fromJson(Map<String, dynamic> json) =>
      AppNotificationItem(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        receivedAt:
            DateTime.tryParse(json['receivedAt']?.toString() ?? '') ??
            DateTime.now(),
        source: json['source']?.toString() ?? 'firebase',
        read: json['read'] as bool? ?? false,
        route: json['route']?.toString(),
        data: Map<String, dynamic>.from(json['data'] as Map? ?? const {}),
      );
}
