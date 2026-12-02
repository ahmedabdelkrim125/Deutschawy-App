import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/main_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/vocab_entry.dart';
import '../../logic/vocab_cubit.dart';
import '../vocabulary_strings.dart';

enum ReminderUnit { minutes, hours, days }

class ReminderSelector extends StatefulWidget {
  const ReminderSelector({
    super.key,
    required this.initialMinutes,
    required this.onChanged,
  });

  final int initialMinutes;
  final ValueChanged<int> onChanged;

  @override
  State<ReminderSelector> createState() => _ReminderSelectorState();
}

class _ReminderSelectorState extends State<ReminderSelector> {
  static const List<int> _presets = [0, 3, 10, 1440, 2880, 4320, 10080];

  late int _minutes;
  late bool _customMode;
  late ReminderUnit _unit;
  late int _customValue;
  late final TextEditingController _valueController;

  @override
  void initState() {
    super.initState();
    _minutes = widget.initialMinutes;
    _customMode = _minutes > 0 && !_presets.contains(_minutes);
    final decomposed = _decompose(_minutes > 0 ? _minutes : 15);
    _unit = decomposed.$1;
    _customValue = decomposed.$2;
    _valueController = TextEditingController(text: '$_customValue');
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  (ReminderUnit, int) _decompose(int minutes) {
    if (minutes % 1440 == 0 && minutes >= 1440) {
      return (ReminderUnit.days, (minutes ~/ 1440).clamp(1, 365));
    }
    if (minutes % 60 == 0 && minutes >= 60) {
      return (ReminderUnit.hours, (minutes ~/ 60).clamp(1, 720));
    }
    return (ReminderUnit.minutes, minutes.clamp(1, 999));
  }

  int _toMinutes(ReminderUnit unit, int value) {
    final safe = value.clamp(1, 999);
    return switch (unit) {
      ReminderUnit.minutes => safe,
      ReminderUnit.hours => safe * 60,
      ReminderUnit.days => safe * 1440,
    };
  }

  void _selectPreset(int minutes) {
    setState(() {
      _customMode = false;
      _minutes = minutes;
    });
    widget.onChanged(minutes);
  }

  void _enableCustom() {
    final next = _toMinutes(_unit, _customValue);
    setState(() {
      _customMode = true;
      _minutes = next;
    });
    widget.onChanged(next);
  }

  void _updateCustom({ReminderUnit? unit, int? value}) {
    final nextUnit = unit ?? _unit;
    final nextValue = (value ?? _customValue).clamp(1, 999);
    final total = _toMinutes(nextUnit, nextValue);
    setState(() {
      _customMode = true;
      _unit = nextUnit;
      _customValue = nextValue;
      _minutes = total;
      if (_valueController.text != '$nextValue') {
        _valueController.text = '$nextValue';
        _valueController.selection = TextSelection.collapsed(
          offset: _valueController.text.length,
        );
      }
    });
    widget.onChanged(total);
  }

  String _presetLabel(int minutes, AppStrings strings) {
    String tr(String key) => VocabularyStrings.text(strings, key);
    return switch (minutes) {
      0 => tr('none'),
      3 => tr('threeMinutes'),
      10 => tr('tenMinutes'),
      1440 => tr('oneDay'),
      2880 => tr('twoDays'),
      4320 => tr('threeDays'),
      10080 => tr('week'),
      _ => strings.notificationIntervalMinutes(minutes),
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    String tr(String key) => VocabularyStrings.text(strings, key);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 6.h,
          children: [
            for (final preset in _presets)
              _ReminderChip(
                label: _presetLabel(preset, strings),
                selected: !_customMode && _minutes == preset,
                onTap: () => _selectPreset(preset),
              ),
            _ReminderChip(
              label: tr('custom'),
              icon: SolarIconsOutline.clockCircle,
              selected: _customMode,
              onTap: _enableCustom,
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: !_customMode
              ? const SizedBox.shrink()
              : Container(
                  margin: EdgeInsets.only(top: 12.h),
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(
                      color: palette.accent.withValues(alpha: .35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        tr('customIntervalTitle'),
                        style: AppTextStyles.caption(context).copyWith(
                          fontWeight: FontWeight.w700,
                          color: palette.text,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Text(
                            tr('every'),
                            style: AppTextStyles.fieldLabel(context),
                          ),
                          SizedBox(width: 10.w),
                          _StepperButton(
                            icon: Icons.remove_rounded,
                            onTap: () => _updateCustom(
                              value: (_customValue - 1).clamp(1, 999),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          SizedBox(
                            width: 68.w,
                            child: TextField(
                              controller: _valueController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              onChanged: (raw) {
                                final parsed = int.tryParse(raw);
                                if (parsed != null && parsed >= 1) {
                                  _updateCustom(value: parsed);
                                }
                              },
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 10.h,
                                  horizontal: 8.w,
                                ),
                                filled: true,
                                fillColor: palette.card,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          _StepperButton(
                            icon: Icons.add_rounded,
                            onTap: () => _updateCustom(
                              value: (_customValue + 1).clamp(1, 999),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Wrap(
                        spacing: 8.w,
                        children: [
                          _ReminderChip(
                            label: tr('unitMinutes'),
                            selected: _unit == ReminderUnit.minutes,
                            onTap: () =>
                                _updateCustom(unit: ReminderUnit.minutes),
                          ),
                          _ReminderChip(
                            label: tr('unitHours'),
                            selected: _unit == ReminderUnit.hours,
                            onTap: () =>
                                _updateCustom(unit: ReminderUnit.hours),
                          ),
                          _ReminderChip(
                            label: tr('unitDays'),
                            selected: _unit == ReminderUnit.days,
                            onTap: () => _updateCustom(unit: ReminderUnit.days),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accent.withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              SolarIconsBold.bell,
                              size: 16.r,
                              color: palette.accent,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                strings.notificationIntervalMinutes(_minutes),
                                style: AppTextStyles.caption(context).copyWith(
                                  color: palette.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: SizedBox(
          width: 38.r,
          height: 38.r,
          child: Icon(icon, size: 20.r, color: palette.text),
        ),
      ),
    );
  }
}

class _ReminderChip extends StatelessWidget {
  const _ReminderChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return ChoiceChip(
      avatar: icon == null
          ? null
          : Icon(
              icon,
              size: 15.r,
              color: selected ? palette.accent : palette.textSecondary,
            ),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: palette.accent.withValues(alpha: .13),
      backgroundColor: palette.card,
      side: BorderSide(color: selected ? palette.accent : palette.border),
      labelStyle: AppTextStyles.caption(context).copyWith(
        color: selected ? palette.accent : palette.text,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      showCheckmark: false,
    );
  }
}

class ReminderEditSheet extends StatefulWidget {
  const ReminderEditSheet({super.key, required this.entry});

  final VocabEntry entry;

  @override
  State<ReminderEditSheet> createState() => _ReminderEditSheetState();
}

class _ReminderEditSheetState extends State<ReminderEditSheet> {
  late int _minutes = widget.entry.reminderEveryMinutes;
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await context.read<VocabCubit>().updateReminder(
        widget.entry,
        _minutes,
        context.strings.code,
      );
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    String tr(String key) => VocabularyStrings.text(strings, key);

    return Padding(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 20.h,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24.h,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('editReminder'),
                        style: AppTextStyles.cardTitle(context),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        widget.entry.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption(context),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(SolarIconsOutline.closeCircle),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ReminderSelector(
              initialMinutes: _minutes,
              onChanged: (value) => _minutes = value,
            ),
            SizedBox(height: 20.h),
            SizedBox(
              height: 50.h,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                ),
                child: _saving
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(tr('save')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
