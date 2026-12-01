import 'package:deutschawy/feat/courses/data/repo/courses_repo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'built-in course lessons load from the local catalog without networking',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repository = CoursesRepo();
      final courses = await repository.load();
      final government = courses.singleWhere(
        (course) => course.id == 'german-government',
      );

      expect(government.levels.map((level) => level.lessons.length), [
        greaterThan(70),
        greaterThan(70),
        greaterThan(70),
      ]);
      expect(
        government.levels.every(
          (level) =>
              level.lessons.every((lesson) => lesson.durationSeconds > 0),
        ),
        isTrue,
      );
      expect(government.levels.first.lessons.first.title, contains('Folge 1'));
      expect(repository.hasMissingPlaylistLessons(courses), isFalse);
    },
  );
}
