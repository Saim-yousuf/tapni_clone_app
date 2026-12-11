import 'package:flutter/material.dart';

class ScrollRevealBar extends StatefulWidget {
  const ScrollRevealBar({
    super.key,
    required this.child,
    required this.barBuilder,
    this.from = 40,
    this.to = 150,
  });

  final Widget child;
  final Widget Function(BuildContext context, double progress) barBuilder;
  final double from;
  final double to;

  @override
  State<ScrollRevealBar> createState() => _ScrollRevealBarState();
}

class _ScrollRevealBarState extends State<ScrollRevealBar> {
  final ValueNotifier<double> _progress = ValueNotifier(0);

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _progress.value =
          ((notification.metrics.pixels - widget.from) /
                  (widget.to - widget.from))
              .clamp(0.0, 1.0);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, value, _) => widget.barBuilder(context, value),
          ),
        ),
      ],
    );
  }
}
