enum CourseKind { course, youtube }

class CourseModel {
  const CourseModel({
    required this.id,
    required this.title,
    required this.kind,
    required this.totalLectures,
    required this.totalHours,
    this.doneLectures = 0,
    this.touchedAt = 0,
  });

  final String id;
  final String title;
  final CourseKind kind;
  final int totalLectures;
  final double totalHours;
  final int doneLectures;
  final int touchedAt;

  double get progress =>
      totalLectures == 0 ? 0 : (doneLectures / totalLectures).clamp(0.0, 1.0);

  int get percent => (progress * 100).round();

  int get remainingLectures => (totalLectures - doneLectures).clamp(0, 9999);

  double get remainingHours =>
      double.parse((totalHours * (1 - progress)).toStringAsFixed(1));

  bool get isFinished => doneLectures >= totalLectures;

  int get lectureMinutes => totalLectures == 0
      ? 25
      : ((totalHours * 60) / totalLectures).round().clamp(5, 120);

  CourseModel copyWith({int? doneLectures, int? touchedAt}) {
    return CourseModel(
      id: id,
      title: title,
      kind: kind,
      totalLectures: totalLectures,
      totalHours: totalHours,
      doneLectures: doneLectures ?? this.doneLectures,
      touchedAt: touchedAt ?? this.touchedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'kind': kind.name,
    'totalLectures': totalLectures,
    'totalHours': totalHours,
    'doneLectures': doneLectures,
    'touchedAt': touchedAt,
  };

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] as String,
      title: json['title'] as String,
      kind: json['kind'] == 'youtube' ? CourseKind.youtube : CourseKind.course,
      totalLectures: (json['totalLectures'] as num).toInt(),
      totalHours: (json['totalHours'] as num).toDouble(),
      doneLectures: (json['doneLectures'] as num?)?.toInt() ?? 0,
      touchedAt: (json['touchedAt'] as num?)?.toInt() ?? 0,
    );
  }
}
