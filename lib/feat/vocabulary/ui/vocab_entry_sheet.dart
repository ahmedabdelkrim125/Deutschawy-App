import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../data/models/vocab_entry.dart';
import '../logic/vocab_cubit.dart';
import 'vocabulary_strings.dart';

class VocabEntrySheet extends StatefulWidget {
  const VocabEntrySheet({super.key});

  @override
  State<VocabEntrySheet> createState() => _VocabEntrySheetState();
}

class _VocabEntrySheetState extends State<VocabEntrySheet> {
  final _textController = TextEditingController();
  VocabularyKind _kind = VocabularyKind.word;
  VocabularyLanguage _language = VocabularyLanguage.german;
  String _level = 'A1';
  int _reminderDays = 1;
  bool _saving = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_textController.text.trim().isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final saved = await context.read<VocabCubit>().add(
        text: _textController.text,
        level: _level,
        kind: _kind,
        sourceLanguage: _language,
        reminderEveryDays: _reminderDays,
        localeCode: context.strings.code,
      );
      if (saved && mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _languageLabel(VocabularyLanguage language) => switch (language) {
    VocabularyLanguage.arabic => 'العربية',
    VocabularyLanguage.german => 'Deutsch',
    VocabularyLanguage.english => 'English',
  };

  String _reminderLabel(int days, String Function(String) tr) => switch (days) {
    1 => tr('oneDay'),
    3 => tr('threeDays'),
    7 => tr('week'),
    _ => tr('none'),
  };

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
                  child: Text(
                    tr('add'),
                    style: AppTextStyles.cardTitle(context),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(SolarIconsOutline.closeCircle),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            TextField(
              controller: _textController,
              autofocus: true,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: tr('textHint'),
                filled: true,
                fillColor: palette.fieldFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(tr('level'), style: AppTextStyles.fieldLabel(context)),
            SizedBox(height: 7.h),
            DropdownButtonFormField<String>(
              initialValue: _level,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const ['A1', 'A2', 'B1', 'B2', 'C1'].map((level) {
                return DropdownMenuItem(value: level, child: Text(level));
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _level = value);
              },
            ),
            SizedBox(height: 14.h),
            Text(
              tr('sourceLanguage'),
              style: AppTextStyles.fieldLabel(context),
            ),
            SizedBox(height: 7.h),
            DropdownButtonFormField<VocabularyLanguage>(
              initialValue: _language,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: VocabularyLanguage.values.map((language) {
                return DropdownMenuItem(
                  value: language,
                  child: Text(_languageLabel(language)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _language = value);
              },
            ),
            SizedBox(height: 14.h),
            Text(tr('word'), style: AppTextStyles.fieldLabel(context)),
            Wrap(
              spacing: 8.w,
              children: [
                _choice(
                  label: tr('word'),
                  selected: _kind == VocabularyKind.word,
                  onTap: () => setState(() => _kind = VocabularyKind.word),
                ),
                _choice(
                  label: tr('phrase'),
                  selected: _kind == VocabularyKind.dailyPhrase,
                  onTap: () =>
                      setState(() => _kind = VocabularyKind.dailyPhrase),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Text(tr('reminder'), style: AppTextStyles.fieldLabel(context)),
            Wrap(
              spacing: 8.w,
              children: [
                for (final days in [0, 1, 3, 7])
                  _choice(
                    label: _reminderLabel(days, tr),
                    selected: _reminderDays == days,
                    onTap: () => setState(() => _reminderDays = days),
                  ),
              ],
            ),
            SizedBox(height: 20.h),
            SizedBox(
              height: 52.h,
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

  Widget _choice({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final palette = context.colors;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: palette.accent.withValues(alpha: .13),
      side: BorderSide(color: selected ? palette.accent : palette.border),
      showCheckmark: false,
    );
  }
}
