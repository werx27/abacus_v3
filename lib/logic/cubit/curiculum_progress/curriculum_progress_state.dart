part of 'curriculum_progress_cubit.dart';

class CurriculumProgressState extends Equatable {
  final Set<String> completedLessonIds; // e.g., {'L001', 'L002'}
  final String? inProgressLessonId; // current lesson the learner opened

  const CurriculumProgressState({
    this.completedLessonIds = const {},
    this.inProgressLessonId,
  });

  CurriculumProgressState copyWith({
    Set<String>? completedLessonIds,
    String? inProgressLessonId,
  }) {
    return CurriculumProgressState(
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      inProgressLessonId: inProgressLessonId ?? this.inProgressLessonId,
    );
  }

  Map<String, dynamic> toMap() => {
    'completed': completedLessonIds.toList(),
    'inProgress': inProgressLessonId,
  };

  factory CurriculumProgressState.fromMap(Map<String, dynamic> map) =>
      CurriculumProgressState(
        completedLessonIds: {
          for (final id in (map['completed'] as List? ?? const <String>[]))
            id as String,
        },
        inProgressLessonId: map['inProgress'] as String?,
      );

  @override
  List<Object?> get props => [completedLessonIds, inProgressLessonId];
}
