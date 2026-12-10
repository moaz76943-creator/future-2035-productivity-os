import 'package:material_ui/material_ui.dart';

/// A row of round colour swatches; the selected one gets a ring.
class Swatches extends StatelessWidget {
  const Swatches({
    super.key,
    required this.colors,
    required this.selected,
    required this.onPick,
    required this.ring,
  });

  final List<int> colors;
  final int selected;
  final ValueChanged<int> onPick;
  final Color ring;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 8,
    children: [
      for (final c in colors)
        InkResponse(
          onTap: () => onPick(c),
          radius: 24,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color(c),
              border: Border.all(color: c == selected ? ring : ring.withValues(alpha: 0.25), width: c == selected ? 2.5 : 1),
            ),
            child: c == selected ? Icon(Icons.check_rounded, size: 18, color: ring) : null,
          ),
        ),
    ],
  );
}

/// A slider through hues; [lightness] and [saturation] fix the tone so the
/// result is a pale page tint or a deep text colour.
class HueSlider extends StatefulWidget {
  const HueSlider({
    super.key,
    required this.label,
    required this.lightness,
    required this.saturation,
    required this.onPicked,
  });

  final String label;
  final double lightness;
  final double saturation;
  final ValueChanged<Color> onPicked;

  @override
  State<HueSlider> createState() => _HueSliderState();
}

class _HueSliderState extends State<HueSlider> {
  double _hue = 200;

  @override
  Widget build(BuildContext context) {
    final color = HSLColor.fromAHSL(1, _hue, widget.saturation, widget.lightness).toColor();
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: Colors.grey.shade400),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(widget.label, maxLines: 2, overflow: TextOverflow.ellipsis)),
        SizedBox(
          width: 170,
          child: Slider(
            value: _hue,
            max: 360,
            onChanged: (h) {
              setState(() => _hue = h);
              widget.onPicked(HSLColor.fromAHSL(1, h, widget.saturation, widget.lightness).toColor());
            },
          ),
        ),
      ],
    );
  }
}
