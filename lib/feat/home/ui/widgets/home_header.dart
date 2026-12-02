import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/localization/main_strings.dart';
import '../../../../core/notifications/app_notification_item.dart';
import '../../../../core/notifications/firebase_notification_service.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../vocabulary/logic/vocab_cubit.dart';
import '../../../vocabulary/logic/vocab_state.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.onNotificationsTap});

  final VoidCallback onNotificationsTap;

  Future<void> _editName(BuildContext context, String current) async {
    final strings = context.strings;
    final palette = context.colors;
    final cubit = context.read<HomeCubit>();
    final controller = TextEditingController(text: current);

    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
        title: Text(
          strings.nameDialogTitle,
          style: AppTextStyles.cardTitle(dialogContext),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          textInputAction: TextInputAction.done,
          style: AppTextStyles.fieldText(dialogContext),
          onSubmitted: (v) => Navigator.pop(dialogContext, v),
          decoration: InputDecoration(
            hintText: strings.nameHint,
            hintStyle: AppTextStyles.fieldHint(dialogContext),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              strings.cancel,
              style: AppTextStyles.link(
                dialogContext,
              ).copyWith(color: palette.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(strings.save, style: AppTextStyles.link(dialogContext)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) await cubit.setName(value);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final notifService = FirebaseNotificationService.instance;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final name = state.data.name.isEmpty
            ? strings.defaultName
            : state.data.name;
        final streak = state.data.streakAt(DateTime.now());

        return Padding(
          padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => _editName(context, state.data.name),
                child: Container(
                  width: 54.r,
                  height: 54.r,
                  padding: EdgeInsets.all(2.5.r),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.red, AppColors.gold],
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.card,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        AppImages.homeAvatar,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Center(
                          child: Text(
                            name.substring(0, 1).toUpperCase(),
                            style: AppTextStyles.onboardingTitle(
                              context,
                            ).copyWith(color: palette.accent, fontSize: 22.sp),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _editName(context, state.data.name),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.greeting(name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.onboardingTitle(
                          context,
                        ).copyWith(fontSize: 22.sp),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        strings.greetSub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption(
                          context,
                        ).copyWith(fontSize: 13.sp),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              if (streak > 0) ...[
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7A3D).withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: const Color(0xFFFF7A3D).withValues(alpha: .30),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        SolarIconsBold.fire,
                        size: 15.r,
                        color: const Color(0xFFFF7A3D),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        strings.n(streak),
                        style: AppTextStyles.caption(context).copyWith(
                          color: const Color(0xFFFF7A3D),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
              ],
              StreamBuilder<List<AppNotificationItem>>(
                initialData: notifService.currentInbox,
                stream: notifService.inboxStream,
                builder: (context, inboxSnap) {
                  final unreadPush = (inboxSnap.data ?? const [])
                      .where((item) => !item.read)
                      .length;
                  return BlocBuilder<VocabCubit, VocabState>(
                    buildWhen: (previous, current) =>
                        previous.entries.length != current.entries.length,
                    builder: (context, vocabState) {
                      final reminderCount = vocabState.entries
                          .where(
                            (entry) =>
                                entry.reminderEveryMinutes > 0 &&
                                entry.nextReminderAt != null,
                          )
                          .length;
                      final totalBadge = reminderCount + unreadPush;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 44.r,
                            height: 44.r,
                            decoration: BoxDecoration(
                              color: palette.card,
                              shape: BoxShape.circle,
                              border: Border.all(color: palette.border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .04),
                                  blurRadius: 10.r,
                                  offset: Offset(0, 3.h),
                                ),
                              ],
                            ),
                            child: IconButton(
                              onPressed: onNotificationsTap,
                              tooltip: strings.notificationsTitle,
                              padding: EdgeInsets.zero,
                              icon: Icon(
                                SolarIconsOutline.bell,
                                color: palette.text,
                                size: 21.r,
                              ),
                            ),
                          ),
                          if (totalBadge > 0)
                            PositionedDirectional(
                              top: -3.r,
                              end: -3.r,
                              child: Container(
                                constraints: BoxConstraints(
                                  minWidth: 19.r,
                                  minHeight: 19.r,
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 4.w),
                                decoration: BoxDecoration(
                                  color: palette.accent,
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color: palette.background,
                                    width: 1.6,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  totalBadge > 9 ? '9+' : '$totalBadge',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.w700,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
