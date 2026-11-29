import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/otp_field.dart';
import 'widgets/account_created_dialog.dart';
import 'widgets/auth_email_chip.dart';
import 'widgets/auth_icon_badge.dart';
import 'widgets/auth_scaffold.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.email});

  final String email;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _length = 6;
  static const int _resendSeconds = 60;

  final TextEditingController _code = TextEditingController();
  Timer? _timer;
  int _remaining = _resendSeconds;
  bool _complete = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _remaining = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) timer.cancel();
    });
  }

  void _resend() {
    HapticFeedback.lightImpact();
    _code.clear();
    _startTimer();
    setState(() => _complete = false);
  }

  void _verify() {
    if (!_complete) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.mediumImpact();
    showAccountCreatedDialog(
      context,
      onContinue: () => Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
    );
  }

  String get _clock {
    final minutes = (_remaining ~/ 60).toString();
    final seconds = (_remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final light = Theme.of(context).brightness == Brightness.light;

    return AuthScaffold(
      title: strings.otpTitle,
      subtitle: strings.otpSubtitle,
      children: [
        FadeSlideIn(
          index: 2,
          child: const AuthIconBadge(icon: Icons.mark_email_unread_rounded),
        ),
        SizedBox(height: 20.h),
        FadeSlideIn(index: 3, child: AuthEmailChip(email: widget.email)),
        SizedBox(height: 26.h),
        FadeSlideIn(
          index: 4,
          child: OtpField(
            length: _length,
            controller: _code,
            onChanged: (value) =>
                setState(() => _complete = value.length == _length),
            onCompleted: (_) => _verify(),
          ),
        ),
        SizedBox(height: 22.h),
        FadeSlideIn(
          index: 5,
          child: Column(
            children: [
              Text(strings.didntGetCode, style: AppTextStyles.caption(context)),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _remaining > 0
                    ? Padding(
                        key: const ValueKey<String>('timer'),
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        child: Text(
                          '${strings.resendIn} $_clock',
                          style: AppTextStyles.caption(context).copyWith(
                            color: palette.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : InkWell(
                        key: const ValueKey<String>('resend'),
                        onTap: _resend,
                        borderRadius: BorderRadius.circular(8.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 10.h,
                          ),
                          child: Text(
                            strings.resend,
                            style: AppTextStyles.link(context),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        FadeSlideIn(
          index: 6,
          child: AppButton(
            label: strings.verify,
            onPressed: _complete ? _verify : null,
            showShadow: light,
          ),
        ),
      ],
    );
  }
}
