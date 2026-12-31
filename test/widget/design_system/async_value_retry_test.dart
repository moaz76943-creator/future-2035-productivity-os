import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/shared/widgets/async_value_view.dart';
import 'package:material_ui/material_ui.dart';

import '../widget_helpers.dart';

/// A provider that fails its first build and succeeds on the second, so a
/// retry tap can be counted exactly.
final _flakyProvider = FutureProvider.autoDispose<int>((ref) async {
  final attempt = ref.watch(_attemptsProvider);
  if (attempt == 0) throw StateError('first attempt fails');
  return attempt;
});

class _Attempts extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final _attemptsProvider = NotifierProvider<_Attempts, int>(_Attempts.new);

class _Harness extends ConsumerWidget {
  const _Harness({required this.sliver, required this.withRetry});

  final bool sliver;
  final bool withRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void retry() {
      ref.read(_attemptsProvider.notifier).bump();
      ref.invalidate(_flakyProvider);
    }

    final value = ref.watch(_flakyProvider);
    if (sliver) {
      return CustomScrollView(
        slivers: [
          SliverAsyncValueView<int>(
            value: value,
            onRetry: withRetry ? retry : null,
            data: (n) => SliverToBoxAdapter(child: Text('loaded $n')),
          ),
        ],
      );
    }
    return AsyncValueView<int>(
      value: value,
      onRetry: withRetry ? retry : null,
      data: (n) => Text('loaded $n'),
    );
  }
}

void main() {
  for (final sliver in [false, true]) {
    final kind = sliver ? 'SliverAsyncValueView' : 'AsyncValueView';

    testWidgets('$kind error offers retry and a tap reloads in place', (tester) async {
      final env = await pumpScreen(
        tester,
        Scaffold(body: _Harness(sliver: sliver, withRetry: true)),
      );
      await settle(tester);

      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('loaded 1'), findsNothing);

      await tester.tap(find.text('Try again'));
      await settle(tester);

      expect(find.text('loaded 1'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      await closeEnv(tester, env);
    });

    testWidgets('$kind error without onRetry shows no retry button', (tester) async {
      final env = await pumpScreen(
        tester,
        Scaffold(body: _Harness(sliver: sliver, withRetry: false)),
      );
      await settle(tester);

      expect(find.text('Try again'), findsNothing);
      await closeEnv(tester, env);
    });
  }
}
