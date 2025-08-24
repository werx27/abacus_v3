import 'package:abacus_v3/data/enums.dart';

class Unit {
  final String id; // e.g., U01
  final String title;
  final LessonCategory category;
  final int order; // order across units
  final List<String> lessonIds; // IDs from kLessons
  final bool optional;

  const Unit({
    required this.id,
    required this.title,
    required this.category,
    required this.order,
    required this.lessonIds,
    this.optional = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category.name,
    'order': order,
    'lessonIds': lessonIds,
    'optional': optional,
  };

  factory Unit.fromMap(Map<String, dynamic> map) => Unit(
    id: map['id'] as String,
    title: map['title'] as String,
    category: LessonCategory.values.firstWhere(
      (e) => e.name == map['category'],
      orElse: () => LessonCategory.foundations,
    ),
    order: (map['order'] as num).toInt(),
    lessonIds: (map['lessonIds'] as List).cast<String>(),
    optional: (map['optional'] as bool?) ?? false,
  );
}
