import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_level_up/features/dashboard/providers/dashboard_provider.dart';
import 'package:life_level_up/features/habits/providers/habits_state.dart';

class FakeDashboardNotifier extends AutoDisposeAsyncNotifier<DashboardState> {
  final DashboardState fakeState;

  FakeDashboardNotifier(this.fakeState);

  @override
  Future<DashboardState> build() async => fakeState;
}

class FakeHabitsNotifier extends AutoDisposeAsyncNotifier<HabitsState> {
  final HabitsState fakeState;

  FakeHabitsNotifier(this.fakeState);

  @override
  Future<HabitsState> build() async => fakeState;
}
