import 'package:material_ui/material_ui.dart';
import '../theme/deep_focus_visuals.dart';

/// خلفية التطبيق الحريرية الموحدة
class DeepFocusMeshScaffold extends StatelessWidget {
  const DeepFocusMeshScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: DeepFocusVisuals.canvasLight,
        image: DecorationImage(
          image: AssetImage(DeepFocusAssets.appMeshBg),
          filterQuality: FilterQuality.high,
          isAntiAlias: true,
          fit: BoxFit.cover,
        ),
      ),
      child: child,
    );
  }
}

/// بطاقة زجاجية جاهزة متوافقة مع RTL/LTR
class DeepFocusGlassCard extends StatelessWidget {
  const DeepFocusGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = DeepFocusVisuals.cardRadius,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: DeepFocusVisuals.glassCard(radius: radius),
      child: child,
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: card,
      ),
    );
  }
}

/// عرض أي أيقونة 3D جاهزة بحجم موحد وبدون أخطاء إن فُقدت
class DeepFocusAssetIcon extends StatelessWidget {
  const DeepFocusAssetIcon({
    super.key,
    required this.assetPath,
    this.size = 44,
    this.fallbackIcon = Icons.auto_awesome_rounded,
  });

  final String assetPath;
  final double size;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(
        fallbackIcon,
        size: size * 0.7,
        color: DeepFocusVisuals.tealPrimary,
      ),
    );
  }
}

/// Unifies buttons, chips and segmented filters to the calm teal (#0D7A7E).
class DeepFocusTealScope extends StatelessWidget {
  const DeepFocusTealScope({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const teal = DeepFocusVisuals.tealPrimary;
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: teal,
          foregroundColor: Colors.white,
        ),
        chipTheme: theme.chipTheme.copyWith(
          selectedColor: teal,
          checkmarkColor: Colors.white,
          // Plain styles, one per state, because a chip reads
          // labelStyle as it stands and takes secondaryLabelStyle
          // when selected. The WidgetStateTextStyle that used to sit
          // here was never resolved, so an unselected chip got a
          // style with no font and no colour in it: the seeded
          // preview's level chips came out as white boxes on a pale
          // pill, in Arabic and English alike, while the selected
          // chip read perfectly.
          labelStyle: theme.textTheme.labelLarge,
          secondaryLabelStyle: theme.textTheme.labelLarge?.copyWith(color: Colors.white),
        ),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? teal : null,
            ),
            foregroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? Colors.white : null,
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}
