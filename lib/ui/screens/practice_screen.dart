import 'package:abacus_v3/ui/screens/lesson_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/abacus_board.dart';
import '../../data/lessons/lesson_data.dart';
import '../../data/models/lesson.dart';
import '../../data/models/problem.dart';
import '../../logic/cubit/abacus/abacus_controller.dart';
import '../../logic/cubit/curiculum_progress/curriculum_progress_cubit.dart';
import '../../data/lessons/lessons_registry.dart';

class PracticeScreen extends StatefulWidget {
  final String lessonId;
  const PracticeScreen({super.key, required this.lessonId});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  static const targetStreak = 5;
  late List<Problem> _problems;
  int _index = 0;
  int _streak = 0;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _problems = LessonPracticeRegistry.generate(widget.lessonId, count: 24);
  }

  @override
  Widget build(BuildContext context) {
    final lesson = kAbacusCurriculum.lessonById(widget.lessonId)!;
    final p = _problems[_index % _problems.length];

    // Ensure rod count is enough
    final neededRods = _suggestRodsForAnswer(p.answer());
    CubitAbacusController(context).ensureRods(neededRods);

    return Scaffold(
      appBar: AppBar(title: Text('Practice · ${lesson.title}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text(lesson.id)),
                Chip(label: Text('Need $targetStreak in a row')),
                Chip(label: Text('Streak: $_streak')),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                p.prompt(),
                style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(child: Center(child: AbacusBoard())),

            SizedBox(
              height: 32,
              child: _feedback != null
                  ? Text(_feedback!, textAlign: TextAlign.center)
                  : null,
            ),

            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _onClear,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Clear'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _onCheck(context),
                    icon: const Icon(Icons.check),
                    label: const Text('Check'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _suggestRodsForAnswer(int val) {
    final abs = val.abs();
    if (abs < 10) return 2;
    if (abs < 100) return 3;
    if (abs < 1000) return 4;
    if (abs < 10000) return 5;
    return 6;
  }

  void _onClear() {
    CubitAbacusController(context).clear();
    setState(() => _feedback = null);
  }

  void _onCheck(BuildContext context) {
    final entered = _digitsToInt(
      CubitAbacusController(context).readDigitsLsf(),
    );
    final answer = _problems[_index % _problems.length].answer();
    final correct = entered == answer;

    setState(() {
      if (correct) {
        _streak += 1;
        _feedback = '✅ Correct! $entered';
        _index += 1;
        CubitAbacusController(context).clear();
      } else {
        _streak = 0;
        _feedback = '❌ $entered is not correct. Try again!';
      }
    });

    if (_streak >= targetStreak) {
      context.read<CurriculumProgressCubit>().markCompleted(widget.lessonId);
      final next = context.read<CurriculumProgressCubit>().nextLesson(
        kAbacusCurriculum,
      );
      _showPassDialog(context, next);
    }
  }

  void _showPassDialog(BuildContext context, Lesson? next) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Great job!'),
        content: const Text('You passed this lesson.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Stay'),
          ),
          if (next != null)
            FilledButton(
              onPressed: () {
                Navigator.pop(context); // dialog
                Navigator.pop(context); // back to lesson
                context.read<CurriculumProgressCubit>().startLesson(next.id);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonDetailScreen(lessonId: next.id),
                  ),
                );
              },
              child: Text('Next: ${next.title}'),
            ),
        ],
      ),
    );
  }
}

int _digitsToInt(List<int> digitsLsf) {
  int v = 0;
  for (int i = digitsLsf.length - 1; i >= 0; i--) {
    v = v * 10 + digitsLsf[i];
  }
  return v;
}
