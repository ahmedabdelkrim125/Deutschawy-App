import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../vocabulary/data/vocab_answer_checker.dart';

class DiffText extends StatelessWidget {
  const DiffText({
    super.key,
    required this.chars,
    required this.baseColor,
    required this.fontSize,
    required this.isExpected,
  });

  final List<DiffChar> chars;
  final Color baseColor;
  final double fontSize;
  final bool isExpected;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontFamily: AppTextStyles.font,
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      color: baseColor,
    );
    return Text.rich(
      TextSpan(
        children: [
          for (final item in chars)
            TextSpan(text: item.char, style: _styleFor(item.kind, base)),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
  }

  TextStyle _styleFor(DiffKind kind, TextStyle base) {
    switch (kind) {
      case DiffKind.equal:
        return base;
      case DiffKind.wrong:
      case DiffKind.missing:
        return base.copyWith(
          color: isExpected ? AppColors.success : AppColors.error,
          decoration: TextDecoration.underline,
          decorationColor: isExpected ? AppColors.success : AppColors.error,
        );
      case DiffKind.extra:
        return base.copyWith(
          color: AppColors.error,
          decoration: TextDecoration.lineThrough,
          decorationColor: AppColors.error,
        );
    }
  }
}
