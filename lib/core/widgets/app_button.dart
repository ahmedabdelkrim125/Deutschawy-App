import 'package:flutter/material.dart';

import '../const/app_text_styles.dart';
import '../theme/app_palette.dart';
import '../utils/responsive_extension.dart';

enum AppButtonVariant { filled, outlined, soft, text }

enum AppButtonIconPlacement { edge, inline }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final Widget? leading;
  final AppButtonIconPlacement iconPlacement;
  final double? iconSize;
  final double? width;
  final double? height;
  final double? radius;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? foregroundColor;
  final Color? borderColor;
  final double? borderWidth;
  final TextStyle? textStyle;
  final bool? showShadow;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.leading,
    this.iconPlacement = AppButtonIconPlacement.edge,
    this.iconSize,
    this.width,
    this.height,
    this.radius,
    this.padding,
    this.backgroundColor,
    this.gradient,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth,
    this.textStyle,
    this.showShadow,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  _ButtonColors _colors(AppPalette palette) {
    switch (widget.variant) {
      case AppButtonVariant.filled:
        return _ButtonColors(
          background: widget.backgroundColor ?? palette.primary,
          foreground: widget.foregroundColor ?? palette.onPrimary,
          border: widget.borderColor,
        );
      case AppButtonVariant.outlined:
        return _ButtonColors(
          background: widget.backgroundColor ?? Colors.transparent,
          foreground: widget.foregroundColor ?? palette.primary,
          border: widget.borderColor ?? palette.primary,
        );
      case AppButtonVariant.soft:
        return _ButtonColors(
          background:
              widget.backgroundColor ?? palette.accent.withValues(alpha: 0.12),
          foreground: widget.foregroundColor ?? palette.link,
          border: widget.borderColor,
        );
      case AppButtonVariant.text:
        return _ButtonColors(
          background: widget.backgroundColor ?? Colors.transparent,
          foreground: widget.foregroundColor ?? palette.link,
          border: widget.borderColor,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final colors = _colors(palette);
    final radius = BorderRadius.circular(widget.radius ?? 18.r);
    final shadow =
        widget.showShadow ?? widget.variant == AppButtonVariant.filled;
    final shadowColor = widget.backgroundColor ?? palette.primary;

    return AnimatedScale(
      scale: _pressed && _enabled ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: widget.onPressed == null && !widget.isLoading ? 0.5 : 1,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: widget.width ?? double.infinity,
          height: widget.height ?? 58.h,
          decoration: BoxDecoration(
            color: widget.gradient == null ? colors.background : null,
            gradient: widget.gradient,
            borderRadius: radius,
            border: colors.border == null
                ? null
                : Border.all(
                    color: colors.border!,
                    width: widget.borderWidth ?? 1.5,
                  ),
            boxShadow: shadow
                ? [
                    BoxShadow(
                      color: shadowColor.withValues(alpha: 0.28),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: radius,
              onTap: _enabled ? widget.onPressed : null,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              child: Padding(
                padding:
                    widget.padding ?? EdgeInsets.symmetric(horizontal: 20.w),
                child: _content(colors.foreground),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(Color foreground) {
    if (widget.isLoading) {
      return Center(
        child: SizedBox(
          width: 24.r,
          height: 24.r,
          child: CircularProgressIndicator(strokeWidth: 2.4, color: foreground),
        ),
      );
    }

    final iconSize = widget.iconSize ?? 26.r;
    final leading =
        widget.leading ??
        (widget.leadingIcon == null
            ? null
            : Icon(widget.leadingIcon, color: foreground, size: iconSize));
    final icon = widget.trailingIcon == null
        ? null
        : Icon(widget.trailingIcon, color: foreground, size: iconSize);
    final inlineIcon = widget.iconPlacement == AppButtonIconPlacement.inline;

    final label = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading, SizedBox(width: 10.w)],
          Text(
            widget.label,
            maxLines: 1,
            style: (widget.textStyle ?? AppTextStyles.buttonLabel(context))
                .copyWith(color: foreground),
          ),
          if (icon != null && inlineIcon) ...[SizedBox(width: 10.w), icon],
        ],
      ),
    );

    final switcher = AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.5),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(key: ValueKey<String>(widget.label), child: label),
    );

    if (icon == null || inlineIcon) return Center(child: switcher);

    return Stack(
      children: [
        Center(child: switcher),
        PositionedDirectional(
          end: 0,
          top: 0,
          bottom: 0,
          child: Center(child: icon),
        ),
      ],
    );
  }
}

class _ButtonColors {
  final Color background;
  final Color foreground;
  final Color? border;

  const _ButtonColors({
    required this.background,
    required this.foreground,
    this.border,
  });
}
