import 'package:abacus_v3/data/enums.dart';

class Lesson {
  final String id; // e.g., L001
  final String title;
  final LessonCategory category;
  final LessonType type;
  final int order; // order within category
  final String shortDescription; // kid-friendly one-liner
  final String longDescription; // 1–3 sentences
  final List<String> objectives; // bullet-like objectives
  final List<String> prerequisites; // previous lesson IDs
  final List<String> tags; // search/indexing helpers
  final int estimatedMinutes; // suggested time box
  final int minAge; // suggested minimum age
  final bool optional; // true for enrichment/optional tracks

  const Lesson({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.order,
    required this.shortDescription,
    required this.longDescription,
    required this.objectives,
    required this.prerequisites,
    required this.tags,
    required this.estimatedMinutes,
    required this.minAge,
    this.optional = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category.name,
    'type': type.name,
    'order': order,
    'shortDescription': shortDescription,
    'longDescription': longDescription,
    'objectives': objectives,
    'prerequisites': prerequisites,
    'tags': tags,
    'estimatedMinutes': estimatedMinutes,
    'minAge': minAge,
    'optional': optional,
  };

  factory Lesson.fromMap(Map<String, dynamic> map) => Lesson(
    id: map['id'] as String,
    title: map['title'] as String,
    category: LessonCategory.values.firstWhere(
      (e) => e.name == map['category'],
      orElse: () => LessonCategory.foundations,
    ),
    type: LessonType.values.firstWhere(
      (e) => e.name == map['type'],
      orElse: () => LessonType.concept,
    ),
    order: (map['order'] as num).toInt(),
    shortDescription: map['shortDescription'] as String,
    longDescription: map['longDescription'] as String,
    objectives: (map['objectives'] as List).cast<String>(),
    prerequisites: (map['prerequisites'] as List).cast<String>(),
    tags: (map['tags'] as List).cast<String>(),
    estimatedMinutes: (map['estimatedMinutes'] as num).toInt(),
    minAge: (map['minAge'] as num).toInt(),
    optional: (map['optional'] as bool?) ?? false,
  );
}
