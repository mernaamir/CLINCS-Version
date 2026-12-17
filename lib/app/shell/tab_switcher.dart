import 'package:flutter/widgets.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';

/// Holds the four tab branches and animates the switch (plan §9): the old
/// tab fades out in 90 ms, then the new one fades in and grows from 0.97 in
/// 210 ms. Every branch stays alive, so each tab keeps its stack and scroll.
/// Reduced motion switches at once.
class TabSwitcher extends StatefulWidget {
  const TabSwitcher({
    required this.currentIndex,
    required this.children,
    super.key,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<TabSwitcher> createState() => _TabSwitcherState();
}

class _TabSwitcherState extends State<TabSwitcher>
    with SingleTickerProviderStateMixin {
  static final _total = AppMotion.tabOut + AppMotion.tabIn;
  static final _outShare =
      AppMotion.tabOut.inMicroseconds / _total.inMicroseconds;

  late final _controller = AnimationController(
    vsync: this,
    duration: _total,
    value: 1,
  )..addListener(_onTick);

  late int _shown = widget.currentIndex;

  @override
  void didUpdateWidget(TabSwitcher old) {
    super.didUpdateWidget(old);
    if (widget.currentIndex == _shown) return;
    if (AppMotion.of(context, _total) == Duration.zero) {
      _controller.value = 1;
      _shown = widget.currentIndex;
    } else {
      _controller.forward(from: 0);
    }
  }

  void _onTick() {
    if (_controller.value >= _outShare && _shown != widget.currentIndex) {
      setState(() => _shown = widget.currentIndex);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      final t = _controller.value;
      final double opacity;
      final double scale;
      if (t < _outShare) {
        opacity = 1 - AppMotion.standard.transform(t / _outShare);
        scale = 1;
      } else {
        final p = AppMotion.standard.transform(
          (t - _outShare) / (1 - _outShare),
        );
        opacity = p;
        scale = AppMotion.tabInScale + (1 - AppMotion.tabInScale) * p;
      }
      return Opacity(
        opacity: opacity,
        child: Transform.scale(scale: scale, child: child),
      );
    },
    child: IndexedStack(
      index: _shown,
      sizing: StackFit.expand,
      children: [
        for (final (index, branch) in widget.children.indexed)
          TickerMode(enabled: index == _shown, child: branch),
      ],
    ),
  );
}
