import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/extensions/duration_extensions.dart';
import '../../../core/theme/app_colors.dart';

/// Timer button widget - Hero action for dashboard
/// 
/// Features:
/// - Scale feedback on press
/// - Pulsing glow when active
/// - Animated icon transitions
/// - Progress ring during active session
class TimerButton extends StatefulWidget {
  final bool isActive;
  final Duration duration;
  final VoidCallback onTap;

  const TimerButton({
    super.key,
    required this.isActive,
    required this.duration,
    required this.onTap,
  });

  @override
  State<TimerButton> createState() => _TimerButtonState();
}

class _TimerButtonState extends State<TimerButton>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    HapticFeedback.lightImpact();
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    widget.onTap();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Pulsing glow effect (active only)
              if (widget.isActive) const _PulseGlow(),

              // Main button circle
              _ButtonCircle(
                isActive: widget.isActive,
                duration: widget.duration,
              ),

              // Progress ring (active only)
              if (widget.isActive)
                _ProgressRing(duration: widget.duration),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pulsing glow effect behind the button
class _PulseGlow extends StatefulWidget {
  const _PulseGlow();

  @override
  State<_PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<_PulseGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withValues(alpha: 0.1 * _controller.value),
          ),
          child: Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(
                  alpha: 0.15 * _controller.value),
            ),
          ),
        );
      },
    );
  }
}

/// Main button circle with content
class _ButtonCircle extends StatelessWidget {
  final bool isActive;
  final Duration duration;

  const _ButtonCircle({
    required this.isActive,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        gradient: isActive ? AppGradients.primary : null,
        color: isActive ? null : colorScheme.surface,
        shape: BoxShape.circle,
        border: isActive 
            ? null 
            : Border.all(
                color: colorScheme.outlineVariant,
                width: 2,
              ),
        boxShadow: [
          if (isActive)
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 30,
              spreadRadius: 4,
              offset: const Offset(0, 8),
            )
          else
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon with animated transition
          _AnimatedIcon(isActive: isActive),
          const SizedBox(height: 12),

          // Action label
          Text(
            isActive ? 'Durdur' : 'Başlat',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: isActive ? Colors.white : colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),

          // Duration display
          Text(
            duration.formattedDigital,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: isActive ? Colors.white : colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated icon with scale transition
class _AnimatedIcon extends StatelessWidget {
  final bool isActive;

  const _AnimatedIcon({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      child: isActive
          ? Icon(
              PhosphorIcons.stopCircle(PhosphorIconsStyle.fill),
              key: const ValueKey('stop'),
              size: 52,
              color: Colors.white,
            )
          : Icon(
              PhosphorIcons.playCircle(PhosphorIconsStyle.fill),
              key: const ValueKey('play'),
              size: 52,
              color: AppColors.primary,
            ),
    );
  }
}

/// Progress ring around the button
class _ProgressRing extends StatefulWidget {
  final Duration duration;

  const _ProgressRing({required this.duration});

  @override
  State<_ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<_ProgressRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 60),
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(_ProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset animation when seconds change (approximately)
    if (widget.duration.inSeconds != oldWidget.duration.inSeconds) {
      final progress = (widget.duration.inSeconds % 60) / 60;
      _controller.value = progress;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 200,
      height: 200,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CircularProgressIndicator(
            value: _controller.value,
            strokeWidth: 4,
            strokeCap: StrokeCap.round,
            valueColor: AlwaysStoppedAnimation<Color>(
              colorScheme.primary.withValues(alpha: 0.3),
            ),
            backgroundColor: Colors.transparent,
          );
        },
      ),
    );
  }
}

/// Progress card widget (reused in dashboard)
class ProgressCard extends StatelessWidget {
  final Duration totalWearTime;
  final Duration targetDuration;
  final double compliancePercentage;

  const ProgressCard({
    super.key,
    required this.totalWearTime,
    required this.targetDuration,
    required this.compliancePercentage,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isGoalAchieved = compliancePercentage >= 1.0;
    final remaining = targetDuration - totalWearTime;

    return Semantics(
      label: 'Günlük ilerleme',
      value: '${(compliancePercentage * 100).toInt()}% tamamlandı',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colorScheme.primary.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: -4,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isGoalAchieved ? 'Hedef Tamamlandı!' : 'Hedefe Kalan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isGoalAchieved
                        ? AppColors.successContainer
                        : colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(compliancePercentage * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isGoalAchieved
                          ? AppColors.onSuccessContainer
                          : colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              isGoalAchieved
                  ? totalWearTime.formattedLong
                  : remaining.isNegative
                      ? '0 dk'
                      : remaining.formattedLong,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: compliancePercentage.clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isGoalAchieved ? AppColors.success : colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Info card widget (reused in dashboard)
class InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  const InfoCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: label,
      value: value,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: color ?? colorScheme.primary,
              size: 24,
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Status indicator widget (reused in dashboard)
class StatusIndicator extends StatelessWidget {
  final bool isActive;

  const StatusIndicator({
    super.key,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: isActive ? 'Plak takılı' : 'Plak çıkarıldı',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.successContainer
              : colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.success : colorScheme.outlineVariant,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.success
                    : colorScheme.onSurfaceVariant,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isActive ? 'Plak Takılı' : 'Plak Çıkarıldı',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? AppColors.onSuccessContainer
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
