import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_images.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/fade_slide_in.dart';
import 'widgets/auth_email_chip.dart';
import 'widgets/auth_icon_badge.dart';
import 'widgets/auth_scaffold.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _sent = true);
  }

  Widget _formView(AppStrings strings) {
    return Column(
      key: const ValueKey<String>('form'),
      children: [
        Form(
          key: _formKey,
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
              onSubmitted: (_) => _submit(),
              validator: Validators.email(strings),
            ),
          ),
        ),
        SizedBox(height: 26.h),
        FadeSlideIn(
          index: 3,
          child: AppButton(
            label: strings.sendLink,
            onPressed: _submit,
            showShadow: Theme.of(context).brightness == Brightness.light,
          ),
        ),
      ],
    );
  }

  Widget _sentView(AppStrings strings) {
    return Column(
      key: const ValueKey<String>('sent'),
      children: [
        const AuthIconBadge(icon: Icons.mark_email_read_rounded),
        SizedBox(height: 20.h),
        AuthEmailChip(email: _email.text.trim()),
        SizedBox(height: 26.h),
        AppButton(
          label: strings.backToLogin,
          onPressed: () => Navigator.of(context).maybePop(),
          showShadow: Theme.of(context).brightness == Brightness.light,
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
      title: _sent ? strings.checkEmailTitle : strings.forgetTitle,
      subtitle: _sent ? strings.checkEmailSubtitle : strings.forgetSubtitle,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          switchInCurve: Curves.easeOutCubic,
          child: _sent ? _sentView(strings) : _formView(strings),
        ),
      ],
    );
  }
}
