// lib/shared/widgets/animated_button.dart
//
// §3.1  AnimatedButton — tap scale 0.96x + opacity dip, spring-back ~150ms.
// §3.5  Styled against SystematicClarityTheme (pill shape, shadow, colors).
//
// Used by both Login and Signup so visual behavior stays in lockstep.

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class AnimatedButton extends StatefulWidget {
  const AnimatedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.variant = AnimatedButtonVariant.primary,
    this.icon,
    this.width = double.infinity,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final AnimatedButtonVariant variant;
  final Widget? icon;
  final double width;

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

enum AnimatedButtonVariant { primary, secondary }

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeIn, reverseCurve: Curves.easeOut),
    );
    _opacity = Tween<double>(begin: 1.0, end: 0.82).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeIn, reverseCurve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool get _interactive => widget.isEnabled && !widget.isLoading && widget.onPressed != null;

  void _onTapDown(_) {
    if (_interactive) _ctrl.forward();
  }

  void _onTapUp(_) {
    if (_interactive) _ctrl.reverse();
  }

  void _onTapCancel() {
    if (_interactive) _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final isPrimary = widget.variant == AnimatedButtonVariant.primary;

    final bg   = isPrimary ? sc.primary         : sc.surfaceContainerLowest;
    final fg   = isPrimary ? sc.onPrimary        : sc.onSurface;
    final border = isPrimary ? BorderSide.none    : BorderSide(color: sc.outlineVariant);
    final shadow = isPrimary
        ? [BoxShadow(color: sc.primary.withValues(alpha: 0.15), blurRadius: 14, offset: const Offset(0, 4))]
        : <BoxShadow>[];

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: _interactive ? widget.onPressed : null,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => Transform.scale(
          scale: _scale.value,
          child: Opacity(opacity: _opacity.value, child: child),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: widget.width,
          height: 52,
          decoration: BoxDecoration(
            color: _interactive ? bg : sc.surfaceContainer,
            borderRadius: BorderRadius.circular(26), // pill
            border: Border.fromBorderSide(border),
            boxShadow: _interactive ? shadow : [],
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(fg),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        widget.icon!,
                        const SizedBox(width: 10),
                      ],
                      Text(
                        widget.label,
                        style: sc.labelMD.copyWith(
                          color: _interactive ? fg : sc.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
