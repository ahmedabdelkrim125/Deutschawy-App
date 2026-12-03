import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../data/models/word_category.dart';
import '../word_game_strings.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.strings,
    required this.learned,
    required this.mastered,
    required this.total,
    required this.onTap,
  });

  final WordCategory category;
  final AppStrings strings;
  final int learned;
  final int mastered;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final learnedFraction = total == 0 ? 0.0 : learned / total;
    final masteredFraction = total == 0 ? 0.0 : mastered / total;

    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(category.emoji, style: const TextStyle(fontSize: 34)),
              Text(
                category.name(strings.code),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTextStyles.font,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                  color: palette.text,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Stack(
                      children: [
                        LinearProgressIndicator(
                          value: learnedFraction,
                          minHeight: 7,
                          backgroundColor: palette.border,
                          valueColor: AlwaysStoppedAnimation(
                            AppColors.gold.withValues(alpha: 0.55),
                          ),
                        ),
                        LinearProgressIndicator(
                          value: masteredFraction,
                          minHeight: 7,
                          backgroundColor: Colors.transparent,
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    WordGameStrings.ofPair(strings, learned, total),
                    style: TextStyle(
                      fontFamily: AppTextStyles.font,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
