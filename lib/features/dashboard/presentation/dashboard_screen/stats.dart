part of '../dashboard_screen.dart';

/// Mountain-light header art (with its baked search / filter / logo icons)
/// above the live date, greeting and prayer chip.
class _HeroBackdrop extends StatelessWidget {
  const _HeroBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _MountainHeader(),
        child,
      ],
    );
  }
}
