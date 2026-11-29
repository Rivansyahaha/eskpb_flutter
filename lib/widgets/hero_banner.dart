import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';

enum HeroTone { success, danger, warning }

/// Banner besar berikon lingkaran bercincin (hasil validasi, batal, dll).
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    super.key,
    required this.tone,
    required this.title,
    this.subtitle,
    this.icon,
  });

  final HeroTone tone;
  final String title;
  final String? subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (Color solid, List<Color> gradient, IconData defaultIcon) =
        switch (tone) {
      HeroTone.success => (
          AppColors.success,
          const [Color(0xFFE9F8F0), Color(0xFFD3F0E1)],
          Icons.check_rounded,
        ),
      HeroTone.danger => (
          AppColors.danger,
          const [Color(0xFFFDEEEE), Color(0xFFF8D9D9)],
          Icons.close_rounded,
        ),
      HeroTone.warning => (
          AppColors.queueText,
          const [Color(0xFFFFF6E6), Color(0xFFFFE9C2)],
          Icons.notifications_rounded,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.r20),
        gradient: LinearGradient(colors: gradient),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: solid.withValues(alpha: 0.18)),
                ),
              ),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: solid.withValues(alpha: 0.28)),
                ),
              ),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: solid, shape: BoxShape.circle),
                child: Icon(icon ?? defaultIcon, color: Colors.white, size: 32),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.title.copyWith(fontSize: 20),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption,
            ),
          ],
        ],
      ),
    );
  }
}
