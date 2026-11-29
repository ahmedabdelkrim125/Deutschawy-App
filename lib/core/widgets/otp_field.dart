import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../const/app_text_styles.dart';
import '../theme/app_palette.dart';
import '../utils/responsive_extension.dart';

class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.onChanged,
    this.onCompleted,
    this.hasError = false,
    this.autofocus = true,
  });

  final int length;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool hasError;
  final bool autofocus;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField>
    with SingleTickerProviderStateMixin {
  late final bool _ownsController = widget.controller == null;
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late final AnimationController _blink;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _controller.addListener(_refresh);
    _focusNode.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _onChanged(String value) {
    HapticFeedback.selectionClick();
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _focusNode.removeListener(_refresh);
    _focusNode.dispose();
    _blink.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final text = _controller.text;
    final activeIndex = text.length < widget.length
        ? text.length
        : widget.length - 1;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Row(
            spacing: 8.w,
            children: [
              for (var i = 0; i < widget.length; i++)
                Expanded(
                  child: _box(
                    context: context,
                    palette: palette,
                    idleFill: palette.fieldFill,
                    digit: i < text.length ? text[i] : null,
                    active: _focusNode.hasFocus && i == activeIndex,
                    index: i,
                  ),
                ),
            ],
          ),
          Positioned.fill(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              expands: true,
              maxLines: null,
              minLines: null,
              showCursor: false,
              enableInteractiveSelection: false,
              style: const TextStyle(color: Colors.transparent),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                counterText: '',
              ),
              onChanged: _onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _box({
    required BuildContext context,
    required AppPalette palette,
    required Color idleFill,
    required String? digit,
    required bool active,
    required int index,
  }) {
    final filled = digit != null;
    final borderColor = widget.hasError
        ? palette.error
        : active
        ? palette.accent
        : filled
        ? palette.text.withValues(alpha: 0.25)
        : palette.border;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      height: 58.h,
      decoration: BoxDecoration(
        color: active || filled ? palette.card : idleFill,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: borderColor, width: active ? 1.6 : 1),
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, animation) {
            return ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: filled
              ? Text(
                  digit,
                  key: ValueKey<String>('$index-$digit'),
                  style: AppTextStyles.cardTitle(
                    context,
                  ).copyWith(fontSize: 24.sp),
                )
              : active
              ? FadeTransition(
                  key: ValueKey<String>('cursor-$index'),
                  opacity: _blink,
                  child: Container(
                    width: 2,
                    height: 24.h,
                    color: palette.accent,
                  ),
                )
              : SizedBox.shrink(key: ValueKey<String>('empty-$index')),
        ),
      ),
    );
  }
}
