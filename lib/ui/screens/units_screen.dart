import 'package:abacus_v3/data/lessons/lesson_data.dart';
import 'package:abacus_v3/ui/screens/unit_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/unit.dart';
import '../../logic/cubit/curiculum_progress/curriculum_progress_cubit.dart';
import '../widgets/start_next_lesson_fab.dart';

class UnitsScreen extends StatelessWidget {
  const UnitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final curriculum = kAbacusCurriculum;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Abacus Curriculum'),
        actions: [
          IconButton(
            tooltip: 'Reset Progress',
            onPressed: () => _confirmReset(context),
            icon: const Icon(Icons.restore),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: curriculum.units.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final unit = List.from(curriculum.units)
            ..sort((a, b) => a.order.compareTo(b.order));
          final u = unit[index];
          return _UnitCard(unit: u);
        },
      ),
      floatingActionButton: const StartNextLessonFab(),
    );
  }

  void _confirmReset(BuildContext context) async {
    final cubit = context.read<CurriculumProgressCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text('This will clear completed lessons.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) cubit.resetAll();
  }
}

class _UnitCard extends StatelessWidget {
  final Unit unit;
  const _UnitCard({required this.unit});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CurriculumProgressCubit>();
    final progress = cubit.unitProgress(unit);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => UnitScreen(unitId: unit.id)),
      ),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.menu_book,
                size: 36,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unit.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 6),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}% completed',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
