import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../data/models/curriculum.dart';
import '../../../data/models/lesson.dart';
import '../../../data/models/unit.dart';

part 'curriculum_progress_state.dart';

class CurriculumProgressCubit extends HydratedCubit<CurriculumProgressState> {
  CurriculumProgressCubit() : super(const CurriculumProgressState());

  // Mark a lesson as started (doesn't complete it yet)
  void startLesson(String lessonId) {
    emit(state.copyWith(inProgressLessonId: lessonId));
  }

  void markCompleted(String lessonId) {
    final updated = {...state.completedLessonIds, lessonId};
    emit(state.copyWith(completedLessonIds: updated, inProgressLessonId: null));
  }

  void uncomplete(String lessonId) {
    final updated = {...state.completedLessonIds}..remove(lessonId);
    emit(state.copyWith(completedLessonIds: updated));
  }

  bool isCompleted(String lessonId) =>
      state.completedLessonIds.contains(lessonId);

  // TODO update
  bool isUnlocked(Lesson lesson) =>
      lesson.prerequisites.every((id) => state.completedLessonIds.contains(id));

  // bool isUnlocked(Lesson lesson) => true;

  /// First eligible lesson not yet completed
  Lesson? nextLesson(Curriculum c) {
    final next = c.nextLessons(state.completedLessonIds);
    if (next.isEmpty) return null;
    return next.first;
  }

  double unitProgress(Unit u) {
    if (u.lessonIds.isEmpty) return 0.0;
    final done = u.lessonIds
        .where((id) => state.completedLessonIds.contains(id))
        .length;
    return done / u.lessonIds.length;
  }

  void resetAll() => emit(const CurriculumProgressState());

  // Hydrated overrides
  @override
  CurriculumProgressState? fromJson(Map<String, dynamic> json) {
    try {
      return CurriculumProgressState.fromMap(json);
    } catch (_) {
      return const CurriculumProgressState();
    }
  }

  @override
  Map<String, dynamic>? toJson(CurriculumProgressState state) => state.toMap();
}
