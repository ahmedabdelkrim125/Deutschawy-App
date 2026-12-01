import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../logic/home_cubit.dart';

/// Floating message that sits above the glass tab bar.
void homeToast(BuildContext context, String message) {
  final palette = context.colors;
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.text,
        elevation: 0,
        margin: EdgeInsets.fromLTRB(24.w, 0, 24.w, 112.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        duration: const Duration(milliseconds: 2200),
        content: Text(
          message,
          style: AppTextStyles.menuItem(
            context,
          ).copyWith(color: palette.background),
        ),
      ),
    );
}

/// Bottom sheet that keeps access to the [HomeCubit].
Future<T?> showHomeSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  HomeCubit? cubit,
}) {
  final homeCubit = cubit ?? context.read<HomeCubit>();
  final palette = context.colors;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: palette.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
    ),
    builder: (sheetContext) {
      return BlocProvider<HomeCubit>.value(
        value: homeCubit,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              22.w,
              12.h,
              22.w,
              22.h + MediaQuery.paddingOf(sheetContext).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Grabber(),
                SizedBox(height: 16.h),
                Builder(builder: builder),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: context.colors.border,
          borderRadius: BorderRadius.circular(100.r),
        ),
      ),
    );
  }
}

/// Solid pill button used inside cards and sheets.
class HomeButton extends StatelessWidget {
  const HomeButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.filled = true,
    this.danger = false,
    this.pill = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool filled;
  final bool danger;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final enabled = onTap != null;
    final base = danger ? palette.error : palette.primary;
    final bg = filled ? base : palette.fieldFill;
    final fg = filled
        ? (danger ? Colors.white : palette.onPrimary)
        : palette.text;
    final radius = BorderRadius.circular(pill ? 100.r : 18.r);

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: bg,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: filled
                ? null
                : BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(color: palette.border),
                  ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20.r, color: fg),
                  SizedBox(width: 8.w),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.buttonLabel(
                      context,
                    ).copyWith(color: fg, fontSize: 15.sp),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small pill (e.g. "+ Add course").
class HomePill extends StatelessWidget {
  const HomePill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Material(
      color: palette.fieldFill,
      shape: StadiumBorder(side: BorderSide(color: palette.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16.r, color: palette.text),
                SizedBox(width: 4.w),
              ],
              Text(
                label,
                style: AppTextStyles.caption(context).copyWith(
                  fontSize: 12.sp,
                  color: palette.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
