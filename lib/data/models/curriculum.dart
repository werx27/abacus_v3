import 'package:abacus_v3/data/models/lesson.dart';
import 'package:abacus_v3/data/models/unit.dart';

import '../enums.dart';

class Curriculum {
  final List<Lesson> lessons;
  final List<Unit> units;

  Curriculum({required this.lessons, required this.units});

  Lesson? lessonById(String id) => lessons.firstWhere(
    (l) => l.id == id,
    orElse: () => const Lesson(
      id: 'NOT_FOUND',
      title: 'Missing Lesson',
      category: LessonCategory.foundations,
      type: LessonType.concept,
      order: 0,
      shortDescription: '—',
      longDescription: 'This lesson could not be found.',
      objectives: [],
      prerequisites: [],
      tags: [],
      estimatedMinutes: 0,
      minAge: 0,
    ),
  );

  List<Lesson> lessonsByCategory(LessonCategory c) =>
      lessons.where((l) => l.category == c).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  /// Returns lessons you can take next given [completedIds].
  List<Lesson> nextLessons(Set<String> completedIds) {
    final remaining = lessons.where((l) => !completedIds.contains(l.id));
    return remaining
        .where((l) => l.prerequisites.every(completedIds.contains))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }
}
