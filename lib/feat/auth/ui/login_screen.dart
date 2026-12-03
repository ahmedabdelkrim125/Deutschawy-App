import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_images.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../data/auth_service.dart';
import 'widgets/auth_loading_dialog.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_switch_prompt.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.lightImpact();
    FocusManager.instance.primaryFocus?.unfocus();
    final strings = context.strings;
    final email = _email.text.trim();
    setState(() => _loading = true);
    var dialogOpen = true;
    showAuthLoadingDialog(context).whenComplete(() => dialogOpen = false);
    void closeDialog() {
      if (dialogOpen && mounted) {
        dialogOpen = false;
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    try {
      await AuthService.instance.signInWithEmail(
        email: email,
        password: _password.text,
        strings: strings,
      );
      closeDialog();
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    } on AuthFailure catch (error) {
      closeDialog();
      if (!mounted) return;
      AppSnackBar.show(context, error.message);
      if (error.isEmailNotConfirmed) {
        try {
          await AuthService.instance.resendOtp(
            email: email,
            mode: OtpVerificationMode.signup,
            strings: strings,
          );
        } catch (_) {}
        if (!mounted) return;
        Navigator.of(context).pushNamed(
          AppRoutes.otp,
          arguments: OtpScreenArgs(
            email: email,
            mode: OtpVerificationMode.signup,
          ),
        );
      }
    } catch (_) {
      closeDialog();
      if (mounted) AppSnackBar.show(context, strings.authGenericError);
    } finally {
      closeDialog();
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return AuthScaffold(
      image: AppImages.logo,
      imageHeight: 120,
      title: strings.loginTitle,
      subtitle: strings.loginSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              FadeSlideIn(
                index: 2,
                child: AppTextField(
                  label: strings.email,
                  hint: strings.emailHint,
                  controller: _email,
                  prefixIcon: SolarIconsOutline.letter,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.email(strings),
                ),
              ),
              SizedBox(height: 18.h),
              FadeSlideIn(
                index: 3,
                child: AppTextField(
                  label: strings.password,
                  hint: strings.passwordHint,
                  controller: _password,
                  prefixIcon: SolarIconsOutline.lockPassword,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _submit(),
                  validator: Validators.notEmpty(strings),
                ),
              ),
            ],
          ),
        ),
        FadeSlideIn(
          index: 4,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: InkWell(
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.forgetPassword),
              borderRadius: BorderRadius.circular(8.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 4.w),
                child: Text(
                  strings.forgotPassword,
                  style: AppTextStyles.link(context),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        FadeSlideIn(
          index: 5,
          child: AppButton(
            label: strings.login,
            isLoading: _loading,
            onPressed: _submit,
            showShadow: Theme.of(context).brightness == Brightness.light,
          ),
        ),
        SizedBox(height: 18.h),
        FadeSlideIn(
          index: 6,
          child: AuthSwitchPrompt(
            question: strings.noAccount,
            action: strings.createAccount,
            onTap: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.register),
          ),
        ),
      ],
    );
  }
}
