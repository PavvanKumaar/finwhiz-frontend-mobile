// lib/shared/widgets/animated_input_field.dart
//
// §3.2  AnimatedInputField — animated border color + subtle shadow on focus.
// §3.5  Styled against SystematicClarityTheme (rounded, icon-left, focus states).
//
// Used by both Login and Signup for visual consistency.

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class AnimatedInputField extends StatefulWidget {
  const AnimatedInputField({
    super.key,
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.onEditingComplete,
    this.suffixIcon,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLength,
    this.verified = false,
    this.errorText,
    this.focusNode,
  });

  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final Widget? suffixIcon;
  final bool readOnly;
  final bool autofocus;
  final int? maxLength;

  /// When true, paints a green checkmark badge on the right.
  final bool verified;

  final String? errorText;
  final FocusNode? focusNode;

  @override
  State<AnimatedInputField> createState() => _AnimatedInputFieldState();
}

class _AnimatedInputFieldState extends State<AnimatedInputField>
    with SingleTickerProviderStateMixin {
  late FocusNode _focus;
  late AnimationController _ctrl;
  late Animation<double> _shadowAnim;
  bool _focused = false;
  bool _obscuring = false;

  @override
  void initState() {
    super.initState();
    _focus = widget.focusNode ?? FocusNode();
    _obscuring = widget.obscureText;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _shadowAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _focus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() => _focused = _focus.hasFocus);
    if (_focus.hasFocus) {
      _ctrl.forward();
    } else {
      _ctrl.reverse();
      // Trigger OTP send / other blur callbacks
      widget.onEditingComplete?.call();
    }
  }

  @override
  void dispose() {
    if (widget.focusNode == null) _focus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final borderColor = hasError
        ? sc.error
        : _focused
            ? sc.primary
            : sc.outlineVariant;

    return AnimatedBuilder(
      animation: _shadowAnim,
      builder: (_, child) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: sc.primary.withValues(alpha: 0.10 * _shadowAnim.value),
              blurRadius: 8 * _shadowAnim.value,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: sc.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: _focused ? 1.5 : 1.0),
            ),
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              obscureText: _obscuring,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              readOnly: widget.readOnly,
              autofocus: widget.autofocus,
              maxLength: widget.maxLength,
              onSubmitted: widget.onSubmitted,
              onChanged: widget.onChanged,
              style: sc.bodyMD.copyWith(color: sc.onSurface),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: sc.bodySM.copyWith(
                  color: sc.onSurfaceVariant.withValues(alpha: 0.7),
                ),
                prefixIcon: Icon(
                  widget.prefixIcon,
                  color: _focused ? sc.primary : sc.onSurfaceVariant,
                  size: 20,
                ),
                suffixIcon: _buildSuffix(sc),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 15,
                ),
                counterText: '',
                filled: false,
              ),
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: 4),
            Text(
              widget.errorText!,
              style: sc.bodySM.copyWith(color: sc.error),
            ),
          ],
        ],
      ),
    );
  }

  Widget? _buildSuffix(SystematicClarityTheme sc) {
    if (widget.verified) {
      return Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Icon(Icons.verified_rounded, color: sc.success, size: 20),
      );
    }
    if (widget.obscureText) {
      return GestureDetector(
        onTap: () => setState(() => _obscuring = !_obscuring),
        child: Icon(
          _obscuring ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: sc.onSurfaceVariant,
          size: 20,
        ),
      );
    }
    return widget.suffixIcon;
  }
}
