// lib/features/profile/presentation/widgets/resizable_divider.dart
// Extracted from old user_info_screen_redesign.dart — behavior preserved exactly.

import 'package:flutter/material.dart';

class ResizableDivider extends StatefulWidget {
  final double width;
  final VoidCallback? onDragStart;
  final ValueChanged<double>? onDragUpdate;
  final VoidCallback? onDragEnd;

  const ResizableDivider({
    super.key,
    this.width = 4.0,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
  });

  @override
  State<ResizableDivider> createState() => _ResizableDividerState();
}

class _ResizableDividerState extends State<ResizableDivider> {
  bool _isHovering = false;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onHorizontalDragStart: (_) {
          setState(() => _isDragging = true);
          widget.onDragStart?.call();
        },
        onHorizontalDragUpdate: (d) => widget.onDragUpdate?.call(d.delta.dx),
        onHorizontalDragEnd: (_) {
          setState(() => _isDragging = false);
          widget.onDragEnd?.call();
        },
        child: Container(
          width: widget.width,
          color: (_isDragging || _isHovering)
              ? cs.primary.withValues(alpha: 0.2)
              : Colors.transparent,
          child: Center(
            child: (_isHovering || _isDragging)
                ? Icon(Icons.drag_indicator, size: 16, color: cs.primary)
                : Container(width: 1, color: Theme.of(context).dividerColor),
          ),
        ),
      ),
    );
  }
}