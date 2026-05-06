import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/planner_task.dart';
import '../providers/planner_provider.dart';
import 'task_tile.dart';

class TimeBlockSection extends ConsumerStatefulWidget {
  final String block; // 'morning' | 'afternoon' | 'evening'
  final List<PlannerTask> tasks;

  const TimeBlockSection({
    super.key,
    required this.block,
    required this.tasks,
  });

  @override
  ConsumerState<TimeBlockSection> createState() => _TimeBlockSectionState();
}

class _TimeBlockSectionState extends ConsumerState<TimeBlockSection> {
  bool _isAdding = false;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _emoji => switch (widget.block) {
        'morning' => '🌅',
        'afternoon' => '☀️',
        _ => '🌙',
      };

  String get _label => switch (widget.block) {
        'morning' => 'Morning',
        'afternoon' => 'Afternoon',
        _ => 'Evening',
      };

  Future<void> _commitAdd() async {
    final title = _controller.text.trim();
    setState(() => _isAdding = false);
    _controller.clear();
    if (title.isEmpty) return;
    await ref
        .read(plannerNotifierProvider.notifier)
        .addTask(title, widget.block);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('$_emoji $_label', style: AppTextStyles.titleMedium),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppSpacing.sm),
              ),
              child: Text('${widget.tasks.length}',
                  style: AppTextStyles.labelSmall),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 20),
              color: AppColors.planner,
              onPressed: () => setState(() => _isAdding = true),
            ),
          ],
        ),
        ...widget.tasks.map((task) => TaskTile(
              task: task,
              onToggle: () => ref
                  .read(plannerNotifierProvider.notifier)
                  .toggleTask(task.id),
              onDelete: () => ref
                  .read(plannerNotifierProvider.notifier)
                  .deleteTask(task.id),
            )),
        if (_isAdding)
          Padding(
            padding: const EdgeInsets.only(
                top: AppSpacing.xs, bottom: AppSpacing.xs),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'New task...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check_rounded),
                  onPressed: _commitAdd,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              ),
              onSubmitted: (_) => _commitAdd(),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
