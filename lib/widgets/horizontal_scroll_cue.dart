import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Horizontally scrollable row with subtle edge fades and tappable left/right
/// chevron indicators whenever more items are off-screen in that direction.
class HorizontalScrollCue extends StatefulWidget {
  const HorizontalScrollCue({
    super.key,
    required this.child,
    this.height = AppLayout.minTap,
    this.scrollKey,
    this.fadeColor,
  });

  final Widget child;
  final double height;
  final Key? scrollKey;

  /// Background color used for the edge gradient fade; defaults to `tokens.surface`.
  final Color? fadeColor;

  @override
  State<HorizontalScrollCue> createState() => _HorizontalScrollCueState();
}

class _HorizontalScrollCueState extends State<HorizontalScrollCue> {
  static const _edgeThreshold = 4.0;
  static const _stepDelta = 140.0;

  final ScrollController _controller = ScrollController();
  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncFromController);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromController());
  }

  @override
  void didUpdateWidget(covariant HorizontalScrollCue oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromController());
  }

  @override
  void dispose() {
    _controller.removeListener(_syncFromController);
    _controller.dispose();
    super.dispose();
  }

  void _syncFromController() {
    if (!mounted || !_controller.hasClients) return;
    _syncMetrics(_controller.position);
  }

  void _syncMetrics(ScrollMetrics metrics) {
    if (!mounted) return;
    final left = metrics.pixels > _edgeThreshold;
    final right =
        metrics.maxScrollExtent > _edgeThreshold &&
        metrics.pixels < metrics.maxScrollExtent - _edgeThreshold;
    if (left != _canScrollLeft || right != _canScrollRight) {
      setState(() {
        _canScrollLeft = left;
        _canScrollRight = right;
      });
    }
  }

  void _scrollBy(double delta) {
    if (!_controller.hasClients) return;
    final pos = _controller.position;
    final target = (pos.pixels + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final fade = widget.fadeColor ?? tokens.surface;

    return SizedBox(
      height: widget.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          NotificationListener<ScrollMetricsNotification>(
            onNotification: (n) {
              _syncMetrics(n.metrics);
              return false;
            },
            child: SingleChildScrollView(
              key: widget.scrollKey,
              controller: _controller,
              scrollDirection: Axis.horizontal,
              child: widget.child,
            ),
          ),
          if (_canScrollLeft)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: _ScrollArrowEdge(
                key: const ValueKey('scroll-cue-left'),
                isLeft: true,
                fadeColor: fade,
                onTap: () => _scrollBy(-_stepDelta),
              ),
            ),
          if (_canScrollRight)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: _ScrollArrowEdge(
                key: const ValueKey('scroll-cue-right'),
                isLeft: false,
                fadeColor: fade,
                onTap: () => _scrollBy(_stepDelta),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScrollArrowEdge extends StatelessWidget {
  const _ScrollArrowEdge({
    super.key,
    required this.isLeft,
    required this.fadeColor,
    required this.onTap,
  });

  final bool isLeft;
  final Color fadeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Container(
      width: 34,
      alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: isLeft ? Alignment.centerLeft : Alignment.centerRight,
          end: isLeft ? Alignment.centerRight : Alignment.centerLeft,
          colors: [
            fadeColor,
            fadeColor.withValues(alpha: 0.92),
            fadeColor.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: Material(
        color: tokens.surface,
        elevation: 1.5,
        shadowColor: tokens.shadowColor,
        shape: CircleBorder(
          side: BorderSide(color: tokens.borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 24,
            height: 24,
            child: Icon(
              isLeft
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              size: 18,
              color: tokens.ink,
            ),
          ),
        ),
      ),
    );
  }
}
