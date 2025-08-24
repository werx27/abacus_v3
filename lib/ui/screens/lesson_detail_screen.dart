import 'package:abacus_v3/ui/screens/practice_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/cubit/curiculum_progress/curriculum_progress_cubit.dart';
import '../../data/lessons/lessons_registry.dart';
import '../../data/lessons/lesson_data.dart';

class LessonDetailScreen extends StatelessWidget {
  final String lessonId;
  const LessonDetailScreen({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context) {
    final curriculum = kAbacusCurriculum;
    final lesson = curriculum.lessonById(lessonId)!;
    final cubit = context.watch<CurriculumProgressCubit>();
    final completed = cubit.isCompleted(lesson.id);

    final prereqOk = cubit.isUnlocked(lesson);

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          IconButton(
            tooltip: completed ? 'Mark as Incomplete' : 'Mark as Complete',
            onPressed: () {
              if (completed) {
                context.read<CurriculumProgressCubit>().uncomplete(lesson.id);
              } else {
                context.read<CurriculumProgressCubit>().markCompleted(
                  lesson.id,
                );
              }
            },
            icon: Icon(
              completed ? Icons.check_box : Icons.check_box_outline_blank,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(label: lesson.category.name),
                _Chip(label: lesson.type.name),
                if (lesson.optional) const _Chip(label: 'optional'),
                _Chip(label: '${lesson.estimatedMinutes} min'),
                _Chip(label: 'age ${lesson.minAge}+'),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              lesson.shortDescription,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Text(lesson.longDescription),
            const SizedBox(height: 16),
            Text('Objectives', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final obj in lesson.objectives)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• '),
                  Expanded(child: Text(obj)),
                ],
              ),
            const SizedBox(height: 16),
            Text(
              'Prerequisites',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (lesson.prerequisites.isEmpty)
              const Text('None')
            else
              Wrap(
                spacing: 8,
                children: lesson.prerequisites
                    .map(
                      (id) => ActionChip(
                        label: Text(id),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LessonDetailScreen(lessonId: id),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: prereqOk
                        ? () {
                            context
                                .read<CurriculumProgressCubit>()
                                .markCompleted(lesson.id);
                          }
                        : null,
                    icon: const Icon(Icons.flag),
                    label: Text(completed ? 'Completed' : 'Mark Complete'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: LessonPracticeRegistry.supports(lesson.id)
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PracticeScreen(lessonId: lesson.id),
                              ),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.sports_esports),
                    label: const Text('Practice Test'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            _NextLessonButton(currentLessonId: lesson.id),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});
  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      shape: StadiumBorder(
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
    );
  }
}

class _NextLessonButton extends StatelessWidget {
  final String currentLessonId;
  const _NextLessonButton({required this.currentLessonId});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CurriculumProgressCubit>();
    final curriculum = kAbacusCurriculum;

    // Compute next based on completed set after possibly completing current
    final next = cubit.nextLesson(curriculum);
    if (next == null) {
      return const SizedBox.shrink();
    }

    return OutlinedButton.icon(
      onPressed: () {
        cubit.startLesson(next.id);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LessonDetailScreen(lessonId: next.id),
          ),
        );
      },
      icon: const Icon(Icons.playlist_add_check),
      label: Text('Start Next: ${next.title}'),
    );
  }
}
