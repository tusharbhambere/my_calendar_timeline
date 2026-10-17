import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// A lazy row whose arrows follow the actual scroll position.
class TimelineRow extends StatefulWidget {
  const new({
    required this.itemCount,
    required this.initialIndex,
    required this.itemBuilder,
    required this.height,
    required this.margin,
    required this.previousTooltip,
    required this.nextTooltip,
    this.backIcon,
    this.forwardIcon,
    super.key,
  });

  final int itemCount;
  final int initialIndex;
  final IndexedWidgetBuilder itemBuilder;
  final double height;
  final double margin;
  final String previousTooltip;
  final String nextTooltip;
  final Widget? backIcon;
  final Widget? forwardIcon;

  @override
  State<TimelineRow> createState() => _TimelineRowState();
}

class _TimelineRowState extends State<TimelineRow> {
  final _controller = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  late int _index = widget.initialIndex;
  int _scrollRequest = 0;

  @override
  void didUpdateWidget(TimelineRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex ||
        oldWidget.itemCount != widget.itemCount) {
      final request = ++_scrollRequest;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && request == _scrollRequest) {
          _moveTo(widget.initialIndex);
        }
      });
    }
  }

  void _moveTo(int index) {
    if (!_controller.isAttached || widget.itemCount == 0) return;
    _index = index.clamp(0, widget.itemCount - 1);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpTo(index: _index);
    } else {
      unawaited(
        _controller.scrollTo(
          index: _index,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
        ),
      );
    }
  }

  int get _visibleIndex {
    final visible = _positions.itemPositions.value.where(
      (position) =>
          position.index < widget.itemCount &&
          position.itemTrailingEdge > 0.001 &&
          position.itemLeadingEdge < 1,
    );
    return visible.isEmpty
        ? _index
        : visible
              .map((position) => position.index)
              .reduce((a, b) => a < b ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showArrows = constraints.maxWidth >= 144;
        return SizedBox(
          height: widget.height,
          child: Row(
            children: [
              if (showArrows && widget.backIcon != null)
                ListenableBuilder(
                  listenable: _positions.itemPositions,
                  builder: (context, child) => IconButton(
                    tooltip: widget.previousTooltip,
                    icon: widget.backIcon!,
                    onPressed: _visibleIndex > 0
                        ? () => _moveTo(_visibleIndex - 1)
                        : null,
                  ),
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final margin = widget.margin.clamp(
                      0.0,
                      constraints.maxWidth / 2,
                    );
                    // Extend the final row without stretching its date cell
                    // or allowing scrolling into a completely empty page.
                    return ScrollablePositionedList.builder(
                      itemScrollController: _controller,
                      itemPositionsListener: _positions,
                      initialScrollIndex: widget.initialIndex,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsetsDirectional.only(start: margin)
                          .resolve(Directionality.of(context)),
                      itemCount: widget.itemCount,
                      itemBuilder: (context, index) {
                        final child = widget.itemBuilder(context, index);
                        if (index != widget.itemCount - 1) return child;
                        return ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: (constraints.maxWidth - margin).clamp(
                              0.0,
                              double.infinity,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [child],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              if (showArrows && widget.forwardIcon != null)
                ListenableBuilder(
                  listenable: _positions.itemPositions,
                  builder: (context, child) => IconButton(
                    tooltip: widget.nextTooltip,
                    icon: widget.forwardIcon!,
                    onPressed: _visibleIndex < widget.itemCount - 1
                        ? () => _moveTo(_visibleIndex + 1)
                        : null,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
