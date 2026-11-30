import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/models/course_model.dart';
import '../../logic/home_cubit.dart';
import '../widgets/home_ui.dart';

class AddCourseSheet extends StatefulWidget {
  const AddCourseSheet({super.key});

  @override
  State<AddCourseSheet> createState() => _AddCourseSheetState();
}

class _AddCourseSheetState extends State<AddCourseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _lectures = TextEditingController();
  final _hours = TextEditingController();
  CourseKind _kind = CourseKind.course;

  @override
  void dispose() {
    _name.dispose();
    _lectures.dispose();
    _hours.dispose();
    super.dispose();
  }

  /// Accepts Arabic-Indic digits and the Arabic decimal separator too.
  String _normalize(String text) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final c in text.trim().split('')) {
      final i = arabic.indexOf(c);
      if (i != -1) {
        buffer.write(i);
      } else if (c == '٫' || c == ',') {
        buffer.write('.');
      } else {
        buffer.write(c);
      }
    }
    return buffer.toString();
  }

  String? _positive(String? value) {
    final parsed = double.tryParse(_normalize(value ?? ''));
    if (parsed == null || parsed <= 0) return context.strings.invalidNumber;
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final strings = context.strings;
    final cubit = context.read<HomeCubit>();
    final navigator = Navigator.of(context);
    final rootContext = navigator.context;

    await cubit.addCourse(
      title: _name.text,
      kind: _kind,
      lectures: double.parse(_normalize(_lectures.text)).round().clamp(1, 9999),
      hours: double.parse(_normalize(_hours.text)),
    );
    navigator.pop();
    if (rootContext.mounted) homeToast(rootContext, strings.courseAdded);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.addCourseTitle, style: AppTextStyles.cardTitle(context)),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _KindChip(
                  label: strings.kindCourse,
                  icon: Icons.menu_book_rounded,
                  selected: _kind == CourseKind.course,
                  onTap: () => setState(() => _kind = CourseKind.course),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _KindChip(
                  label: strings.kindYoutube,
                  icon: Icons.ondemand_video_rounded,
                  selected: _kind == CourseKind.youtube,
                  onTap: () => setState(() => _kind = CourseKind.youtube),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          AppTextField(
            label: strings.courseName,
            hint: strings.courseNameHint,
            controller: _name,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? strings.fieldRequired : null,
          ),
          SizedBox(height: 14.h),
          AppTextField(
            label: strings.lecturesCount,
            hint: strings.n(20),
            controller: _lectures,
            keyboardType: TextInputType.number,
            validator: _positive,
          ),
          SizedBox(height: 14.h),
          AppTextField(
            label: strings.totalHours,
            hint: strings.n(10),
            controller: _hours,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            validator: _positive,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.,٫]')),
            ],
          ),
          SizedBox(height: 20.h),
          HomeButton(label: strings.save, onTap: _save),
        ],
      ),
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected
            ? palette.accent.withValues(alpha: 0.12)
            : palette.fieldFill,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: selected ? palette.accent : palette.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20.r,
                color: selected ? palette.accent : palette.textSecondary,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.fieldLabel(
                    context,
                  ).copyWith(color: selected ? palette.accent : palette.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
