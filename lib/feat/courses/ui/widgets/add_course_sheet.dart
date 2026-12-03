import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/course_smart_organizer.dart';
import '../../data/repo/courses_repo.dart';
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

  CourseImportPreview? _preview;
  String? _analyzedUrl;
  String? _analyzeError;
  bool _analyzing = false;
  bool _smartSplit = true;

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty || !mounted) return;
    _urlController.text = text;
    if (YoutubeCourseUrl.tryParseSmart(text) != null) {
      await _analyze();
    }
  }

  Future<void> _analyze() async {
    final url = _urlController.text.trim();
    if (YoutubeCourseUrl.tryParseSmart(url) == null) {
      _formKey.currentState?.validate();
      return;
    }
    setState(() {
      _analyzing = true;
      _analyzeError = null;
    });
    try {
      final preview = await context.read<CoursesCubit>().analyzeCourseUrl(url);
      if (!mounted) return;
      if (_nameController.text.trim().isEmpty &&
          preview.detectedTitle.isNotEmpty) {
        _nameController.text = preview.detectedTitle;
      }
      setState(() {
        _preview = preview;
        _analyzedUrl = url;
        _analyzing = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _analyzing = false;
        _analyzeError = error.toString();
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cubit = context.read<CoursesCubit>();
    final strings = CourseStrings.of(context);
    final url = _urlController.text.trim();
    final title = _nameController.text.trim();

    try {
      if (_preview != null && _analyzedUrl == url) {
        await cubit.addAnalyzedCourse(
          title: title,
          preview: _preview!,
          smartSplit: _smartSplit,
          localeCode: strings.code,
        );
      } else {
        await cubit.addCourse(
          title: title,
          url: url,
          smartSplit: _smartSplit,
          localeCode: strings.code,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      AppSnackBar.show(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = CourseStrings.of(context);
    final palette = context.colors;

    return BlocBuilder<CoursesCubit, CoursesState>(
      builder: (context, state) {
        final preview = _preview;
        final organized = preview == null
            ? null
            : CourseSmartOrganizer.organize(
                rawLessons: preview.lessons,
                localeCode: strings.code,
                playlistUrl: preview.playlistUrl,
                smartSplit: _smartSplit,
              );

        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .92,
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
                    SizedBox(height: 18.h),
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
                    SizedBox(height: 18.h),
                    _CourseTextField(
                      label: strings.youtubeUrl,
                      hint: strings.youtubeUrlHint,
                      icon: Icons.link_rounded,
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      onChanged: (value) {
                        if (_preview != null && value.trim() != _analyzedUrl) {
                          setState(() => _preview = null);
                        }
                      },
                      suffix: TextButton(
                        onPressed: _pasteFromClipboard,
                        child: Text(
                          strings.pasteLink,
                          style: AppTextStyles.caption(context).copyWith(
                            color: palette.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      validator: (value) =>
                          YoutubeCourseUrl.tryParseSmart(value ?? '') == null
                          ? strings.youtubeUrl
                          : null,
                    ),
                    SizedBox(height: 10.h),
                    OutlinedButton.icon(
                      onPressed: _analyzing || state.saving ? null : _analyze,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.accent,
                        side: BorderSide(
                          color: palette.accent.withValues(alpha: .42),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 11.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      icon: _analyzing
                          ? SkeletonPill(width: 16, height: 14, color: palette.accent.withValues(alpha: 0.35))
                          : Icon(SolarIconsOutline.stars, size: 18.r),
                      label: _analyzing
                          ? SkeletonLabel(
                              text: strings.analyzingLink,
                              color: palette.accent.withValues(alpha: 0.35),
                            )
                          : Text(strings.analyzeLink),
                    ),
                    SizedBox(height: 12.h),
                    _CourseTextField(
                      label: strings.courseNameOptional,
                      hint: strings.courseNameHint,
                      icon: SolarIconsOutline.bookBookmark,
                      controller: _nameController,
                      validator: (_) => null,
                    ),
                    if (_analyzing) ...[
                      SizedBox(height: 14.h),
                      AppSkeleton(
                        child: Container(
                          height: 112.h,
                          padding: EdgeInsets.all(14.r),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(color: palette.border),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('24 lessons · 3.5 hours'),
                              Spacer(),
                              Text('Level A1 (12)   Level A2 (12)'),
                            ],
                          ),
                        ),
                      ),
                    ] else if (organized != null && preview != null) ...[
                      SizedBox(height: 14.h),
                      _SmartPreviewCard(
                        preview: preview,
                        organized: organized,
                        smartSplit: _smartSplit,
                        strings: strings,
                        onSmartSplitChanged: (value) =>
                            setState(() => _smartSplit = value),
                      ),
                    ] else ...[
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
                    ],
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: (_analyzeError ?? state.error) == null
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
                                _analyzeError ?? state.error!,
                                style: AppTextStyles.caption(
                                  context,
                                ).copyWith(color: palette.error),
                              ),
                            ),
                    ),
                    SizedBox(height: 16.h),
                    SizedBox(
                      height: 52.h,
                      child: FilledButton(
                        onPressed: state.saving || _analyzing ? null : _save,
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
                              ? SkeletonLabel(
                                  key: const ValueKey('saving'),
                                  text: strings.importing,
                                  color: Colors.white38,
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

class _SmartPreviewCard extends StatelessWidget {
  const _SmartPreviewCard({
    required this.preview,
    required this.organized,
    required this.smartSplit,
    required this.strings,
    required this.onSmartSplitChanged,
  });

  final CourseImportPreview preview;
  final CourseOrganizationResult organized;
  final bool smartSplit;
  final CourseStrings strings;
  final ValueChanged<bool> onSmartSplitChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final totalHours = (preview.totalDurationSeconds / 3600).toStringAsFixed(1);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.success.withValues(alpha: .40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                SolarIconsBold.checkCircle,
                color: AppColors.success,
                size: 19.r,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  '${organized.lessons.length} ${strings.lessons} · $totalHours ${strings.hours}',
                  style: AppTextStyles.fieldLabel(
                    context,
                  ).copyWith(color: AppColors.success, fontSize: 13.sp),
                ),
              ),
            ],
          ),
          if (organized.lessons.length > 1) ...[
            SizedBox(height: 8.h),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: smartSplit,
              activeTrackColor: palette.accent,
              onChanged: onSmartSplitChanged,
              title: Text(
                strings.smartSplitTitle,
                style: AppTextStyles.fieldLabel(
                  context,
                ).copyWith(fontSize: 13.sp),
              ),
              subtitle: Text(
                strings.smartSplitHint,
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontSize: 11.sp),
              ),
            ),
          ],
          SizedBox(height: 6.h),
          Text(
            strings.previewStages,
            style: AppTextStyles.caption(
              context,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              for (final level in organized.levels)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: palette.border),
                  ),
                  child: Text(
                    '${level.title} (${level.lessons.length})',
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontSize: 11.sp, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ],
      ),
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
    this.onChanged,
    this.suffix,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.start,
      validator: validator,
      onChanged: onChanged,
      style: AppTextStyles.fieldText(context),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: palette.textSecondary, size: 21.r),
        suffixIcon: suffix,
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
