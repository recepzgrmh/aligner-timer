import 'package:flutter/material.dart';

/// Fade and slide transition for page content
/// 
/// Used for smooth transitions between onboarding steps
/// or when content appears on screen.
class FadeSlideTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final Offset slideBegin;
  final double delayPercent;

  const FadeSlideTransition({
    super.key,
    required this.child,
    required this.animation,
    this.slideBegin = const Offset(0, 0.1),
    this.delayPercent = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final delayedAnimation = CurvedAnimation(
      parent: animation,
      curve: Interval(
        delayPercent,
        1.0,
        curve: Curves.easeOut,
      ),
    );

    return FadeTransition(
      opacity: delayedAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: slideBegin,
          end: Offset.zero,
        ).animate(delayedAnimation),
        child: child,
      ),
    );
  }
}

/// Staggered list animation wrapper
/// 
/// Animates list items with staggered delays for a polished feel.
class StaggeredList extends StatelessWidget {
  final List<Widget> children;
  final Animation<double> animation;
  final double staggerPercent;
  final Axis direction;
  final CrossAxisAlignment crossAxisAlignment;

  const StaggeredList({
    super.key,
    required this.children,
    required this.animation,
    this.staggerPercent = 0.1,
    this.direction = Axis.vertical,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final itemCount = children.length;

    List<Widget> animatedChildren = [];
    for (int i = 0; i < itemCount; i++) {
      final start = (i * staggerPercent).clamp(0.0, 0.9);
      final end = (start + 0.4).clamp(0.0, 1.0);
      
      final itemAnimation = CurvedAnimation(
        parent: animation,
        curve: Interval(
          start,
          end,
          curve: Curves.easeOut,
        ),
      );

      animatedChildren.add(
        FadeTransition(
          opacity: itemAnimation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: direction == Axis.vertical 
                  ? const Offset(0, 0.2) 
                  : const Offset(0.1, 0),
              end: Offset.zero,
            ).animate(itemAnimation),
            child: children[i],
          ),
        ),
      );
    }

    if (direction == Axis.vertical) {
      return Column(
        crossAxisAlignment: crossAxisAlignment,
        children: animatedChildren,
      );
    } else {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: animatedChildren,
      );
    }
  }
}

/// Page transition animation wrapper
/// 
/// Wraps content with enter animation when page loads.
class AnimatedPageWrapper extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;

  const AnimatedPageWrapper({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 400),
    this.delay = Duration.zero,
  });

  @override
  State<AnimatedPageWrapper> createState() => _AnimatedPageWrapperState();
}

class _AnimatedPageWrapperState extends State<AnimatedPageWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    
    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeSlideTransition(
      animation: _animation,
      child: widget.child,
    );
  }
}
