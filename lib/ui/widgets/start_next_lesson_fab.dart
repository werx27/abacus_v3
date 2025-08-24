import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/lessons/lesson_data.dart';
import '../../logic/cubit/curiculum_progress/curriculum_progress_cubit.dart';
import '../screens/lesson_detail_screen.dart';

class StartNextLessonFab extends StatelessWidget {
  const StartNextLessonFab({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CurriculumProgressCubit>();
    final next = cubit.nextLesson(kAbacusCurriculum);

    if (next == null) return const SizedBox.shrink();

    return FloatingActionButton.extended(
      onPressed: () {
        cubit.startLesson(next.id);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LessonDetailScreen(lessonId: next.id),
          ),
        );
      },
      icon: const Icon(Icons.play_arrow),
      label: Text('Start Next: ${next.title}'),
    );
  }
}
