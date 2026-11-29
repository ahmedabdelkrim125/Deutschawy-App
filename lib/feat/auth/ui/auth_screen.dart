import 'package:flutter/material.dart';

import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import 'widgets/auth_actions.dart';
import 'widgets/auth_header.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AdaptiveContentWrapper(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            child: Column(
              children: [
                Row(
                  children: [
                    const Spacer(),
                    const LanguageButton(),
                    SizedBox(width: 10.w),
                    const ThemeToggleButton(),
                  ],
                ),
                const Spacer(),
                const AuthHeader(),
                const Spacer(),
                const AuthActions(),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
