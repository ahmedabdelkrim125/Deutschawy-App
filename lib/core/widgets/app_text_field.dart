import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';

import '../const/app_text_styles.dart';
import '../theme/app_palette.dart';
import '../utils/responsive_extension.dart';

class AppTextField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final IconData? prefixIcon;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final AutovalidateMode? autovalidateMode;
  final int? maxLength;
  final int maxLines;
  final bool enabled;

  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.focusNode,
    this.prefixIcon,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
    this.autofillHints,
    this.autovalidateMode,
    this.maxLength,
    this.maxLines = 1,
    this.enabled = true,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final bool _ownsNode = widget.focusNode == null;
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  late bool _obscure = widget.isPassword;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (_focused == _focusNode.hasFocus) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    if (_ownsNode) _focusNode.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final iconColor = _focused ? palette.accent : palette.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: AppTextStyles.fieldLabel(
            context,
          ).copyWith(color: _focused ? palette.accent : palette.text),
          child: Text(widget.label),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          obscureText: _obscure,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          inputFormatters: widget.inputFormatters,
          autofillHints: widget.autofillHints,
          autovalidateMode: widget.autovalidateMode,
          maxLength: widget.maxLength,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          enabled: widget.enabled,
          style: AppTextStyles.fieldText(context),
          cursorColor: palette.accent,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTextStyles.fieldHint(context),
            counterText: '',
            filled: true,
            fillColor: _focused ? palette.card : palette.fieldFill,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 16.h,
            ),
            prefixIcon: widget.prefixIcon == null
                ? null
                : _animatedIcon(widget.prefixIcon!, iconColor),
            suffixIcon: widget.isPassword ? _eyeButton(iconColor) : null,
            border: _border(palette.border),
            enabledBorder: _border(palette.border),
            disabledBorder: _border(palette.border),
            focusedBorder: _border(palette.accent, 1.6),
            errorBorder: _border(palette.error),
            focusedErrorBorder: _border(palette.error, 1.6),
            errorStyle: AppTextStyles.fieldError(context),
          ),
        ),
      ],
    );
  }

  Widget _animatedIcon(IconData icon, Color color) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: const Duration(milliseconds: 200),
      builder: (context, animated, child) {
        return AnimatedScale(
          scale: _focused ? 1.12 : 1,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          child: Icon(icon, color: animated, size: 22.r),
        );
      },
    );
  }

  Widget _eyeButton(Color color) {
    return IconButton(
      onPressed: () => setState(() => _obscure = !_obscure),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) {
          return ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Icon(
          _obscure ? SolarIconsOutline.eye : SolarIconsOutline.eyeClosed,
          key: ValueKey<bool>(_obscure),
          color: color,
          size: 22.r,
        ),
      ),
    );
  }
}
