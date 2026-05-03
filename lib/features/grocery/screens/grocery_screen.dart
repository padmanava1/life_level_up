import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/grocery_provider.dart';
import '../widgets/grocery_item_tile.dart';

class GroceryScreen extends ConsumerStatefulWidget {
  const GroceryScreen({super.key});

  @override
  ConsumerState<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends ConsumerState<GroceryScreen> {
  final _addController = TextEditingController();
  final _addFocusNode = FocusNode();

  @override
  void dispose() {
    _addController.dispose();
    _addFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitAdd() async {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    _addController.clear();
    await ref.read(groceryNotifierProvider.notifier).addItem(text);
  }

  @override
  Widget build(BuildContext context) {
    final groceryAsync = ref.watch(groceryNotifierProvider);

    return AppScaffold(
      body: Column(
        children: [
          Expanded(
            child: groceryAsync.when(
              loading: () => const _GroceryLoading(),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (state) => CustomScrollView(
                slivers: [
                  SliverAppBar(
                    backgroundColor: AppColors.background,
                    pinned: true,
                    expandedHeight: 0,
                    elevation: 0,
                    leading: const BackButton(color: AppColors.textPrimary),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Grocery List', style: AppTextStyles.titleLarge),
                        Text(
                          '${state.totalCount} item${state.totalCount == 1 ? '' : 's'}'
                          '${state.checkedCount > 0 ? ', ${state.checkedCount} checked' : ''}',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    actions: [
                      if (state.hasChecked)
                        TextButton(
                          onPressed: () => ref
                              .read(groceryNotifierProvider.notifier)
                              .clearChecked(),
                          child: Text(
                            'Clear checked',
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.accent),
                          ),
                        ),
                    ],
                  ),
                  if (state.items.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'Your list is empty.\nAdd items below.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => GroceryItemTile(
                          item: state.items[i],
                          onToggle: () => ref
                              .read(groceryNotifierProvider.notifier)
                              .toggleItem(state.items[i].id),
                          onDelete: () => ref
                              .read(groceryNotifierProvider.notifier)
                              .deleteItem(state.items[i].id),
                        ),
                        childCount: state.items.length,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            color: AppColors.surface,
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.sm,
              top: AppSpacing.sm,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _addController,
                    focusNode: _addFocusNode,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Add item…',
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _submitAdd(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.check_rounded),
                  color: AppColors.accent,
                  onPressed: _submitAdd,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroceryLoading extends StatelessWidget {
  const _GroceryLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          5,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: const LoadingShimmer(height: 48),
          ),
        ),
      ),
    );
  }
}
