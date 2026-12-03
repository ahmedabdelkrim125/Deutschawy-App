import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../data/models/word_card.dart';

Color articleColor(String article) => switch (article) {
  'der' => AppColors.info,
  'die' => AppColors.red,
  _ => AppColors.success,
};

String hintMask(String german, int level) {
  final parts = <String>[];
  for (var i = 0; i < german.length; i++) {
    final char = german[i];
    if (char == ' ') {
      parts.add(' ');
    } else {
      parts.add(i < level ? char : '_');
    }
  }
  return parts.join(' ');
}

class GermanWordText extends StatelessWidget {
  const GermanWordText({
    super.key,
    required this.word,
    required this.fontSize,
    required this.color,
    this.colorArticle = true,
  });

  final WordCard word;
  final double fontSize;
  final Color color;
  final bool colorArticle;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontFamily: AppTextStyles.font,
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      height: 1.25,
      color: color,
    );
    final article = word.article;
    return Text.rich(
      TextSpan(
        children: [
          if (article != null) ...[
            TextSpan(
              text: article,
              style: base.copyWith(
                color: colorArticle ? articleColor(article) : color,
              ),
            ),
            TextSpan(text: ' ', style: base),
          ],
          TextSpan(text: word.bare, style: base),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
  }
}
