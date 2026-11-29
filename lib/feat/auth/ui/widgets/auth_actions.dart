import 'package:flutter/material.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_button.dart';

class AuthActions extends StatelessWidget {
  const AuthActions({super.key, this.onLogin, this.onCreateAccount});

  final VoidCallback? onLogin;
  final VoidCallback? onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton(label: strings.login, onPressed: onLogin ?? () {}),
        SizedBox(height: 14.h),
        AppButton(
          label: strings.createAccount,
          onPressed: onCreateAccount ?? () {},
          variant: AppButtonVariant.outlined,
        ),
      ],
    );
  }
}
