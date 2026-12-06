part of '../dashboard_screen.dart';

/// Full-width mountain-light header (glass buttons over the picture)
/// above the live date, greeting and prayer chip.
class _HeroBackdrop extends StatelessWidget {
  const _HeroBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [const _MountainHeader(), child],
    );
  }
}
