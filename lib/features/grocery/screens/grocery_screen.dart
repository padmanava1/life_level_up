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

class _GroceryScreenState extends ConsumerState<GroceryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _addController = TextEditingController();
  final _addFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _addController.dispose();
    _addFocusNode.dispose();
    super.dispose();
  }

  String get _activeListType =>
      _tabController.index == 0 ? 'weekly' : 'monthly';

  Future<void> _submitAdd() async {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    _addController.clear();
    await ref
        .read(groceryNotifierProvider(_activeListType).notifier)
        .addItem(text);
  }

  @override
  Widget build(BuildContext context) {
    final weeklyAsync  = ref.watch(groceryNotifierProvider('weekly'));
    final monthlyAsync = ref.watch(groceryNotifierProvider('monthly'));

    return AppScaffold(
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xs, AppSpacing.md, AppSpacing.md, 0),
              child: Row(
                children: [
                  const BackButton(color: AppColors.textPrimary),
                  Text('Grocery List', style: AppTextStyles.titleLarge),
                  const Spacer(),
                  AnimatedBuilder(
                    animation: _tabController,
                    builder: (context, _) {
                      final async = _tabController.index == 0
                          ? weeklyAsync
                          : monthlyAsync;
                      final hasChecked = async.value?.hasChecked ?? false;
                      if (!hasChecked) return const SizedBox.shrink();
                      return TextButton(
                        onPressed: () => ref
                            .read(groceryNotifierProvider(_activeListType)
                                .notifier)
                            .clearChecked(),
                        child: Text(
                          'Clear checked',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.accent),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── Tab bar ──────────────────────────────────────────────
          TabBar(
            controller: _tabController,
            indicatorColor: AppColors.accent,
            labelColor: AppColors.accent,
            unselectedLabelColor: AppColors.textMuted,
            labelStyle: AppTextStyles.labelSmall,
            tabs: const [
              Tab(text: 'Weekly'),
              Tab(text: 'Monthly'),
            ],
          ),

          // ── Tab content ──────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _GroceryList(asyncValue: weeklyAsync,  listType: 'weekly'),
                _GroceryList(asyncValue: monthlyAsync, listType: 'monthly'),
              ],
            ),
          ),

          // ── Add item bar ─────────────────────────────────────────
          Container(
            color: AppColors.surface,
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.sm,
              top: AppSpacing.sm,
              bottom:
                  MediaQuery.of(context).viewInsets.bottom + AppSpacing.sm,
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

class _GroceryList extends ConsumerWidget {
  final AsyncValue<GroceryState> asyncValue;
  final String listType;

  const _GroceryList({required this.asyncValue, required this.listType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return asyncValue.when(
      loading: () => Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: List.generate(
            5,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: const LoadingShimmer(height: 56),
            ),
          ),
        ),
      ),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (state) {
        if (state.items.isEmpty) {
          return const Center(
            child: Text(
              'Your list is empty.\nAdd items below.',
              textAlign: TextAlign.center,
            ),
          );
        }
        return ListView.builder(
          itemCount: state.items.length,
          itemBuilder: (context, i) => GroceryItemTile(
            item: state.items[i],
            onToggle: () => ref
                .read(groceryNotifierProvider(listType).notifier)
                .toggleItem(state.items[i].id),
            onDelete: () => ref
                .read(groceryNotifierProvider(listType).notifier)
                .deleteItem(state.items[i].id),
          ),
        );
      },
    );
  }
}
