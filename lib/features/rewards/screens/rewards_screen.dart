import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/rewards_provider.dart';
import '../widgets/achievement_tile.dart';
import '../widgets/reward_item_tile.dart';

class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _nameController = TextEditingController();
  final _costController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _submitReward() async {
    final name = _nameController.text.trim();
    final cost = int.tryParse(_costController.text.trim()) ?? 0;
    if (name.isEmpty || cost <= 0) return;
    _nameController.clear();
    _costController.clear();
    await ref.read(rewardsNotifierProvider.notifier).addReward(name, cost);
  }

  bool get _canSubmit {
    final name = _nameController.text.trim();
    final cost = int.tryParse(_costController.text.trim()) ?? 0;
    return name.isNotEmpty && cost > 0;
  }

  @override
  Widget build(BuildContext context) {
    final rewardsAsync = ref.watch(rewardsNotifierProvider);
    final onRewardsTab = !_tabController.indexIsChanging &&
        _tabController.index == 1;

    return AppScaffold(
      body: Column(
        children: [
          Expanded(
            child: rewardsAsync.when(
              loading: () => const _RewardsLoading(),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (state) => NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverAppBar(
                    backgroundColor: AppColors.background,
                    pinned: true,
                    expandedHeight: 0,
                    elevation: 0,
                    leading: const BackButton(color: AppColors.textPrimary),
                    title: Text('Rewards', style: AppTextStyles.titleLarge),
                    bottom: TabBar(
                      controller: _tabController,
                      labelColor: AppColors.rewards,
                      unselectedLabelColor: AppColors.textMuted,
                      indicatorColor: AppColors.rewards,
                      tabs: const [
                        Tab(text: 'Achievements'),
                        Tab(text: 'Rewards'),
                      ],
                    ),
                  ),
                ],
                body: TabBarView(
                  controller: _tabController,
                  children: [
                    // Achievements tab
                    GridView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: AppSpacing.sm,
                        mainAxisSpacing: AppSpacing.sm,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: state.achievements.length,
                      itemBuilder: (context, i) =>
                          AchievementTile(achievement: state.achievements[i]),
                    ),
                    // Rewards tab
                    state.rewards.isEmpty
                        ? const Center(
                            child: Text(
                              'No rewards yet. Add one below.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: state.rewards.length,
                            itemBuilder: (context, i) {
                              final item = state.rewards[i];
                              return RewardItemTile(
                                item: item,
                                totalXp: state.totalXp,
                                onRedeem: () => ref
                                    .read(rewardsNotifierProvider.notifier)
                                    .redeemReward(item.id),
                                onDelete: () => ref
                                    .read(rewardsNotifierProvider.notifier)
                                    .deleteReward(item.id),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
          ),
          // Inline add bar — only on Rewards tab
          if (onRewardsTab)
            StatefulBuilder(
              builder: (context, setLocal) => Container(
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
                        controller: _nameController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Reward name…',
                          border: InputBorder.none,
                        ),
                        onChanged: (_) => setLocal(() {}),
                        onSubmitted: (_) => _submitReward(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: _costController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          hintText: 'XP cost',
                          border: InputBorder.none,
                        ),
                        onChanged: (_) => setLocal(() {}),
                        onSubmitted: (_) => _submitReward(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check_rounded),
                      color: _canSubmit
                          ? AppColors.rewards
                          : AppColors.textMuted,
                      onPressed: _canSubmit ? _submitReward : null,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RewardsLoading extends StatelessWidget {
  const _RewardsLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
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
    );
  }
}
