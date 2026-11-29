import 'package:flutter/widgets.dart';

import '../localization/app_strings.dart';

class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[\w.+\-]+@([\w\-]+\.)+[\w\-]{2,}$');

  static String? _empty(String? value, AppStrings strings) {
    if (value == null || value.trim().isEmpty) return strings.fieldRequired;
    return null;
  }

  static FormFieldValidator<String> notEmpty(AppStrings strings) {
    return (value) => _empty(value, strings);
  }

  static FormFieldValidator<String> name(AppStrings strings) {
    return (value) {
      final empty = _empty(value, strings);
      if (empty != null) return empty;
      return value!.trim().length >= 2 ? null : strings.invalidName;
    };
  }

  static FormFieldValidator<String> email(AppStrings strings) {
    return (value) {
      final empty = _empty(value, strings);
      if (empty != null) return empty;
      return _email.hasMatch(value!.trim()) ? null : strings.invalidEmail;
    };
  }

  static FormFieldValidator<String> password(AppStrings strings) {
    return (value) {
      final empty = _empty(value, strings);
      if (empty != null) return empty;
      return value!.length >= 8 ? null : strings.passwordTooShort;
    };
  }

  static FormFieldValidator<String> confirmPassword(
    TextEditingController password,
    AppStrings strings,
  ) {
    return (value) {
      final empty = _empty(value, strings);
      if (empty != null) return empty;
      return value == password.text ? null : strings.passwordsMismatch;
    };
  }
}
