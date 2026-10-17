import 'package:material_ui/material_ui.dart';

/// A year button, or a non-interactive year label when [small] is true.
class YearItem extends StatelessWidget {
  const new({
    required this.name,
    required this.onTap,
    this.isSelected = false,
    this.small = true,
    this.color,
    this.shrink = false,
    super.key,
  });
  final String name;
  final VoidCallback onTap;
  final bool isSelected;
  final Color? color;
  final bool small;
  final bool shrink;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? Theme.of(context).colorScheme.onSurface;
    final label = Container(
      constraints: small
          ? null
          : const BoxConstraints(minWidth: 48, minHeight: 48),
      alignment: Alignment.center,
      decoration: isSelected || small
          ? BoxDecoration(
              border: Border.all(color: foreground),
              borderRadius: BorderRadius.circular(4),
            )
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Text(
        name.toUpperCase(),
        style: TextStyle(
          fontSize: shrink
              ? 9
              : small
              ? 12
              : 20,
          color: foreground,
          height: 1.2,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    if (small) return label;
    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(onTap: onTap, child: label),
        ),
      ),
    );
  }
}
