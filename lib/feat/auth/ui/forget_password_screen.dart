import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_images.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/otp_field.dart';
import '../data/auth_service.dart';
import 'widgets/auth_email_chip.dart';
import 'widgets/auth_icon_badge.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/password_strength_bar.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  static const int _otpLength = 6;
  static const int _resendSeconds = 60;

  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _resetFormKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _otp = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  Timer? _timer;
  int _remaining = _resendSeconds;
  bool _sent = false;
  bool _loading = false;
  bool _otpError = false;

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _otp.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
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

  Future<void> _sendCode() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    if (!_emailFormKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.lightImpact();
    final strings = context.strings;
    setState(() => _loading = true);
    try {
      await AuthService.instance.sendPasswordResetOtp(
        email: _email.text.trim(),
        strings: strings,
      );
      if (!mounted) return;
      _startTimer();
      setState(() {
        _sent = true;
        _otpError = false;
      });
    } on AuthFailure catch (error) {
      if (!mounted) return;
      AppSnackBar.show(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resendCode() async {
    if (_loading) return;
    final strings = context.strings;
    setState(() => _loading = true);
    try {
      await AuthService.instance.sendPasswordResetOtp(
        email: _email.text.trim(),
        strings: strings,
      );
      if (!mounted) return;
      _otp.clear();
      _startTimer();
      setState(() => _otpError = false);
      AppSnackBar.show(context, strings.otpResent);
    } on AuthFailure catch (error) {
      if (!mounted) return;
      AppSnackBar.show(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitReset() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    final strings = context.strings;
    if (_otp.text.trim().length != _otpLength) {
      setState(() => _otpError = true);
      AppSnackBar.show(context, strings.otpInvalidOrExpired);
      return;
    }
    if (!_resetFormKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _loading = true;
      _otpError = false;
    });
    try {
      await AuthService.instance.verifyRecoveryAndSetPassword(
        email: _email.text.trim(),
        token: _otp.text.trim(),
        newPassword: _newPassword.text,
        strings: strings,
      );
      if (!mounted) return;
      AppSnackBar.show(context, strings.passwordUpdated);
      Navigator.of(context).maybePop();
    } on AuthFailure catch (error) {
      if (!mounted) return;
      setState(() => _otpError = true);
      AppSnackBar.show(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String get _clock {
    final minutes = (_remaining ~/ 60).toString();
    final seconds = (_remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Widget _formView(AppStrings strings) {
    return Column(
      key: const ValueKey<String>('form'),
      children: [
        Form(
          key: _emailFormKey,
          child: FadeSlideIn(
            index: 2,
            child: AppTextField(
              label: strings.email,
              hint: strings.emailHint,
              controller: _email,
              prefixIcon: SolarIconsOutline.letter,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => _sendCode(),
              validator: Validators.email(strings),
            ),
          ),
        ),
        SizedBox(height: 26.h),
        FadeSlideIn(
          index: 3,
          child: AppButton(
            label: strings.sendCode,
            isLoading: _loading,
            onPressed: _sendCode,
            showShadow: Theme.of(context).brightness == Brightness.light,
          ),
        ),
      ],
    );
  }

  Widget _resetView(AppStrings strings) {
    final palette = context.colors;
    return Column(
      key: const ValueKey<String>('reset'),
      children: [
        const AuthIconBadge(icon: Icons.mark_email_read_rounded),
        SizedBox(height: 16.h),
        AuthEmailChip(email: _email.text.trim()),
        SizedBox(height: 22.h),
        OtpField(
          length: _otpLength,
          controller: _otp,
          hasError: _otpError,
          onChanged: (_) {
            if (_otpError) setState(() => _otpError = false);
          },
        ),
        SizedBox(height: 12.h),
        _remaining > 0
            ? Text(
                '${strings.resendIn} $_clock',
                style: AppTextStyles.caption(context).copyWith(
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              )
            : TextButton(
                onPressed: _loading ? null : _resendCode,
                child: Text(strings.resend, style: AppTextStyles.link(context)),
              ),
        SizedBox(height: 14.h),
        Form(
          key: _resetFormKey,
          child: Column(
            children: [
              AppTextField(
                label: strings.newPassword,
                hint: strings.newPasswordHint,
                controller: _newPassword,
                prefixIcon: SolarIconsOutline.lockPassword,
                isPassword: true,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password(strings),
              ),
              PasswordStrengthBar(controller: _newPassword),
              SizedBox(height: 16.h),
              AppTextField(
                label: strings.confirmPassword,
                hint: strings.confirmPasswordHint,
                controller: _confirmPassword,
                prefixIcon: SolarIconsOutline.lockPassword,
                isPassword: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submitReset(),
                validator: Validators.confirmPassword(_newPassword, strings),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
        AppButton(
          label: strings.updatePassword,
          isLoading: _loading,
          onPressed: _submitReset,
          showShadow: Theme.of(context).brightness == Brightness.light,
        ),
        SizedBox(height: 10.h),
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(strings.backToLogin, style: AppTextStyles.link(context)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return AuthScaffold(
      image: _sent ? null : AppImages.forgetPassword,
      imageHeight: 260,
      title: _sent ? strings.resetPasswordTitle : strings.forgetTitle,
      subtitle: _sent ? strings.resetPasswordSubtitle : strings.forgetSubtitle,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          switchInCurve: Curves.easeOutCubic,
          child: _sent ? _resetView(strings) : _formView(strings),
        ),
      ],
    );
  }
}
