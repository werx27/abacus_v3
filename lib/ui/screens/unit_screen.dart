import 'package:abacus_v3/data/lessons/lesson_data.dart';
import 'package:abacus_v3/ui/screens/lesson_detail_screen.dart';
import 'package:abacus_v3/ui/widgets/start_next_lesson_fab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/lesson.dart';
import '../../logic/cubit/curiculum_progress/curriculum_progress_cubit.dart';

class UnitScreen extends StatelessWidget {
  final String unitId;
  const UnitScreen({super.key, required this.unitId});

  @override
  Widget build(BuildContext context) {
    final curriculum = kAbacusCurriculum;
    final unit = curriculum.units.firstWhere((u) => u.id == unitId);
    final lessons = curriculum.lessonsInUnit(unitId);

    return Scaffold(
      appBar: AppBar(title: Text(unit.title)),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: lessons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _LessonTile(lesson: lessons[index]),
      ),
      floatingActionButton: const StartNextLessonFab(),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final Lesson lesson;
  const _LessonTile({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CurriculumProgressCubit>();
    final completed = cubit.isCompleted(lesson.id);
    final unlocked = cubit.isUnlocked(lesson);

    IconData leadingIcon;
    if (completed) {
      leadingIcon = Icons.check_circle;
    } else if (unlocked) {
      leadingIcon = Icons.stars;
    } else {
      leadingIcon = Icons.lock_outline;
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(leadingIcon),
        title: Text(lesson.title),
        subtitle: Text(lesson.shortDescription),
        trailing: ElevatedButton(
          onPressed: unlocked
              ? () {
                  cubit.startLesson(lesson.id);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonDetailScreen(lessonId: lesson.id),
                    ),
                  );
                }
              : null,
          child: Text(completed ? 'Review' : 'Start'),
        ),
      ),
    );
  }
}
