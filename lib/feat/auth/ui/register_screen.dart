import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_images.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../data/auth_service.dart';
import 'widgets/account_created_dialog.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_switch_prompt.dart';
import 'widgets/password_strength_bar.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.lightImpact();
    final strings = context.strings;
    final fullName = _name.text.trim();
    final email = _email.text.trim();
    setState(() => _loading = true);
    try {
      final res = await AuthService.instance.signUpWithEmail(
        fullName: fullName,
        email: email,
        password: _password.text,
        strings: strings,
      );
      if (!mounted) return;
      if (res.session != null) {
        await showAccountCreatedDialog(
          context,
          onContinue: () => Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
        );
      } else {
        Navigator.of(context).pushNamed(
          AppRoutes.otp,
          arguments: OtpScreenArgs(
            email: email,
            fullName: fullName,
            mode: OtpVerificationMode.signup,
          ),
        );
      }
    } on AuthFailure catch (error) {
      if (!mounted) return;
      AppSnackBar.show(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return AuthScaffold(
      image: AppImages.createAccount,
      imageHeight: 260,
      title: strings.registerTitle,
      subtitle: strings.registerSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              FadeSlideIn(
                index: 2,
                child: AppTextField(
                  label: strings.fullName,
                  hint: strings.fullNameHint,
                  controller: _name,
                  prefixIcon: SolarIconsOutline.user,
                  keyboardType: TextInputType.name,
                  autofillHints: const [AutofillHints.name],
                  validator: Validators.name(strings),
                ),
              ),
              SizedBox(height: 18.h),
              FadeSlideIn(
                index: 3,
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
                index: 4,
                child: Column(
                  children: [
                    AppTextField(
                      label: strings.password,
                      hint: strings.passwordHint,
                      controller: _password,
                      prefixIcon: SolarIconsOutline.lockPassword,
                      isPassword: true,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: Validators.password(strings),
                    ),
                    PasswordStrengthBar(controller: _password),
                  ],
                ),
              ),
              SizedBox(height: 18.h),
              FadeSlideIn(
                index: 5,
                child: AppTextField(
                  label: strings.confirmPassword,
                  hint: strings.confirmPasswordHint,
                  controller: _confirm,
                  prefixIcon: SolarIconsOutline.lockPassword,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: Validators.confirmPassword(_password, strings),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 26.h),
        FadeSlideIn(
          index: 6,
          child: AppButton(
            label: strings.createAccount,
            isLoading: _loading,
            onPressed: _submit,
            showShadow: Theme.of(context).brightness == Brightness.light,
          ),
        ),
        SizedBox(height: 18.h),
        FadeSlideIn(
          index: 7,
          child: AuthSwitchPrompt(
            question: strings.haveAccount,
            action: strings.login,
            onTap: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.login),
          ),
        ),
      ],
    );
  }
}
