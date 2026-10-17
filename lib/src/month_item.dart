import 'package:material_ui/material_ui.dart';

/// A month button with selection semantics and keyboard activation.
class MonthItem extends StatelessWidget {
  const new({
    required this.name,
    required this.onTap,
    this.isSelected = false,
    this.color,
    this.activeColor,
    this.shrink = false,
    this.semanticLabel,
    super.key,
  });
  final String name;
  final VoidCallback onTap;
  final bool isSelected;
  final Color? color;
  final Color? activeColor;
  final bool shrink;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isSelected,
    label: semanticLabel ?? name,
    onTap: onTap,
    child: ExcludeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: isSelected
                ? BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color:
                            activeColor ??
                            Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                    ),
                  )
                : null,
            child: Text(
              name.toUpperCase(),
              style: TextStyle(
                fontSize: shrink ? 10 : 14,
                color: isSelected
                    ? activeColor ?? Theme.of(context).colorScheme.primary
                    : color ?? Theme.of(context).colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
