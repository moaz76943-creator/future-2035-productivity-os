import 'package:material_ui/material_ui.dart';

import 'glass_section_header.dart';

/// Language-section title: a compact snowy-glass pill ([GlassSectionHeader])
/// at the reading start (the right in RTL), nothing else beside it.
class GlassTitleBar extends StatelessWidget {
  const GlassTitleBar({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: GlassSectionHeader(title: title, trailing: trailing),
    );
  }
}
