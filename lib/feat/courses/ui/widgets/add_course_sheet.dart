import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/youtube_course_url.dart';
import '../../logic/courses_cubit.dart';
import '../../logic/courses_state.dart';
import '../course_strings.dart';

class AddCourseSheet extends StatefulWidget {
  const AddCourseSheet({super.key});

  @override
  State<AddCourseSheet> createState() => _AddCourseSheetState();
}

class _AddCourseSheetState extends State<AddCourseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    try {
      await context.read<CoursesCubit>().addCourse(
        title: _nameController.text.trim(),
        url: _urlController.text.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = CourseStrings.of(context);
    final palette = context.colors;

    return BlocBuilder<CoursesCubit, CoursesState>(
      builder: (context, state) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .9,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20.w,
              12.h,
              20.w,
              MediaQuery.viewInsetsOf(context).bottom + 20.h,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 42.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: palette.border,
                          borderRadius: BorderRadius.circular(9.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      children: [
                        Container(
                          width: 48.r,
                          height: 48.r,
                          decoration: BoxDecoration(
                            color: palette.accent.withValues(alpha: .10),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Icon(
                            SolarIconsBold.videoLibrary,
                            color: palette.accent,
                            size: 25.r,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.addTitle,
                                style: AppTextStyles.cardTitle(context),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                strings.addSubtitle,
                                style: AppTextStyles.caption(context),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: strings.cancel,
                          onPressed: state.saving
                              ? null
                              : () => Navigator.of(context).pop(),
                          icon: Icon(
                            SolarIconsOutline.closeCircle,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 22.h),
                    _CourseTextField(
                      label: strings.courseName,
                      hint: strings.courseNameHint,
                      icon: SolarIconsOutline.bookBookmark,
                      controller: _nameController,
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? strings.courseName
                          : null,
                    ),
                    SizedBox(height: 14.h),
                    _CourseTextField(
                      label: strings.youtubeUrl,
                      hint: strings.youtubeUrlHint,
                      icon: SolarIconsOutline.videoLibrary,
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      validator: (value) =>
                          YoutubeCourseUrl.tryParse(value ?? '') == null
                          ? strings.youtubeUrl
                          : null,
                    ),
                    SizedBox(height: 10.h),
                    Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: palette.accent.withValues(alpha: .07),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            SolarIconsOutline.infoCircle,
                            color: palette.accent,
                            size: 18.r,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              strings.youtubeHint,
                              style: AppTextStyles.caption(
                                context,
                              ).copyWith(color: palette.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: state.error == null
                          ? const SizedBox.shrink()
                          : Container(
                              width: double.infinity,
                              margin: EdgeInsets.only(top: 12.h),
                              padding: EdgeInsets.all(12.r),
                              decoration: BoxDecoration(
                                color: palette.error.withValues(alpha: .08),
                                borderRadius: BorderRadius.circular(14.r),
                                border: Border.all(
                                  color: palette.error.withValues(alpha: .18),
                                ),
                              ),
                              child: Text(
                                state.error!,
                                style: AppTextStyles.caption(
                                  context,
                                ).copyWith(color: palette.error),
                              ),
                            ),
                    ),
                    SizedBox(height: 18.h),
                    SizedBox(
                      height: 52.h,
                      child: FilledButton(
                        onPressed: state.saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: state.saving
                              ? Row(
                                  key: const ValueKey('saving'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 19.r,
                                      height: 19.r,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Text(strings.importing),
                                  ],
                                )
                              : Row(
                                  key: const ValueKey('save'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      SolarIconsBold.addCircle,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(strings.save),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: state.saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(strings.cancel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CourseTextField extends StatelessWidget {
  const _CourseTextField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    required this.validator,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.start,
      validator: validator,
      style: AppTextStyles.fieldText(context),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: palette.textSecondary, size: 21.r),
        filled: true,
        fillColor: palette.fieldFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17.r),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17.r),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17.r),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
      ),
    );
  }
}
