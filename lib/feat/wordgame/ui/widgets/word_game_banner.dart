import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../word_game_strings.dart';

class WordGameBanner extends StatelessWidget {
  const WordGameBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () {
          HapticFeedback.mediumImpact();
          onTap();
        },
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [AppColors.ink, Color(0xFF3A1F1C), AppColors.red],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.red.withValues(alpha: 0.28),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              const Text('🃏', style: TextStyle(fontSize: 44)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      WordGameStrings.text(strings, 'bannerTitle'),
                      style: const TextStyle(
                        fontFamily: AppTextStyles.font,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      WordGameStrings.text(strings, 'bannerSub'),
                      style: const TextStyle(
                        fontFamily: AppTextStyles.font,
                        fontSize: 12.5,
                        height: 1.5,
                        color: Color(0xFFE6E0D6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.gold,
                child: Icon(Icons.play_arrow_rounded, color: AppColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
