import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/otp_field.dart';
import '../data/auth_service.dart';
import 'widgets/account_created_dialog.dart';
import 'widgets/auth_email_chip.dart';
import 'widgets/auth_icon_badge.dart';
import 'widgets/auth_scaffold.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.email,
    this.fullName = '',
    this.mode = OtpVerificationMode.signup,
  });

  final String email;
  final String fullName;
  final OtpVerificationMode mode;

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
  bool _verifying = false;
  bool _resending = false;
  bool _hasError = false;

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

  Future<void> _resend() async {
    if (_resending || _verifying) return;
    HapticFeedback.lightImpact();
    final strings = context.strings;
    setState(() {
      _resending = true;
      _hasError = false;
    });
    try {
      await AuthService.instance.resendOtp(
        email: widget.email,
        mode: widget.mode,
        strings: strings,
      );
      if (!mounted) return;
      _code.clear();
      _startTimer();
      setState(() => _complete = false);
      AppSnackBar.show(context, strings.otpResent);
    } on AuthFailure catch (error) {
      if (!mounted) return;
      AppSnackBar.show(context, error.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _verify() async {
    if (!_complete || _verifying) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.mediumImpact();
    final strings = context.strings;
    setState(() {
      _verifying = true;
      _hasError = false;
    });
    try {
      await AuthService.instance.verifyOtp(
        email: widget.email,
        token: _code.text,
        mode: widget.mode,
        fullName: widget.fullName,
        strings: strings,
      );
      if (!mounted) return;
      await showAccountCreatedDialog(
        context,
        onContinue: () => Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
      );
    } on AuthFailure catch (error) {
      if (!mounted) return;
      setState(() => _hasError = true);
      AppSnackBar.show(context, error.message);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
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
            hasError: _hasError,
            onChanged: (value) => setState(() {
              _hasError = false;
              _complete = value.length == _length;
            }),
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
                        onTap: _resending ? null : _resend,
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
            isLoading: _verifying,
            onPressed: _complete ? _verify : null,
            showShadow: light,
          ),
        ),
      ],
    );
  }
}
