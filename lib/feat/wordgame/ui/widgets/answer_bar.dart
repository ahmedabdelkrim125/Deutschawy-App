import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../word_game_strings.dart';

class AnswerBar extends StatefulWidget {
  const AnswerBar({
    super.key,
    required this.strings,
    required this.locked,
    required this.showNext,
    required this.hintEnabled,
    required this.onSubmit,
    required this.onNext,
    required this.onHint,
    required this.resetToken,
  });

  final int resetToken;
  final AppStrings strings;
  final bool locked;
  final bool showNext;
  final bool hintEnabled;
  final ValueChanged<String> onSubmit;
  final VoidCallback onNext;
  final VoidCallback onHint;

  @override
  State<AnswerBar> createState() => _AnswerBarState();
}

class _AnswerBarState extends State<AnswerBar> {
  static const List<String> _specials = ['ä', 'ö', 'ü', 'ß'];

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void didUpdateWidget(covariant AnswerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken) {
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _insert(String char) {
    if (widget.locked) return;
    HapticFeedback.selectionClick();
    final value = _controller.value;
    final start = value.selection.start < 0
        ? value.text.length
        : value.selection.start;
    final end = value.selection.end < 0 ? value.text.length : value.selection.end;
    final text = value.text.replaceRange(start, end, char);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: start + char.length),
    );
  }

  void _submit() {
    if (widget.showNext) {
      widget.onNext();
      return;
    }
    widget.onSubmit(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final char in _specials)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: _KeyChip(label: char, onTap: () => _insert(char)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _RoundAction(
                icon: Icons.lightbulb_rounded,
                tooltip: WordGameStrings.text(widget.strings, 'hint'),
                enabled: widget.hintEnabled && !widget.locked,
                onTap: widget.onHint,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  autofocus: true,
                  readOnly: widget.locked,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.none,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  style: TextStyle(
                    fontFamily: AppTextStyles.font,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: palette.text,
                  ),
                  decoration: InputDecoration(
                    hintText: WordGameStrings.text(widget.strings, 'inputHint'),
                    hintStyle: TextStyle(
                      fontFamily: AppTextStyles.font,
                      color: palette.hint,
                    ),
                    filled: true,
                    fillColor: palette.fieldFill,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _SubmitButton(
                label: WordGameStrings.text(
                  widget.strings,
                  widget.showNext ? 'next' : 'check',
                ),
                onTap: _submit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeyChip extends StatelessWidget {
  const _KeyChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 38,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.font,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: palette.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled ? AppColors.gold.withValues(alpha: 0.2) : palette.surface,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onTap();
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Icon(
              icon,
              size: 22,
              color: enabled ? AppColors.goldDeep : palette.hint,
            ),
          ),
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: palette.primary,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.font,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: palette.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
