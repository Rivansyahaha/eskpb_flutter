import 'package:flutter/material.dart';

import '../models/kelas.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import 'status_pill.dart';

/// Warna aksen per status kuota.
({Color accent, Color tint, String label}) quotaStyle(QuotaStatus s) =>
    switch (s) {
      QuotaStatus.tersedia => (
          accent: AppColors.success,
          tint: const Color(0xFFE5FAF0),
          label: 'Tersedia',
        ),
      QuotaStatus.hampirPenuh => (
          accent: AppColors.queueText,
          tint: AppColors.queueTint,
          label: 'Hampir penuh',
        ),
      QuotaStatus.penuh => (
          accent: AppColors.danger,
          tint: const Color(0xFFFBE4E4),
          label: 'Penuh',
        ),
    };

/// Ikon dan warna kartu menurut kelompok mata kuliah.
({IconData icon, Color tint, Color color}) kelasIconStyle(Kelas k) {
  final g = (k.kelompok ?? '').toLowerCase();
  if (g.contains('kebangsaan')) {
    return (
      icon: Icons.flag_outlined,
      tint: AppColors.validateIconTint,
      color: AppColors.success,
    );
  }
  if (g.contains('bahasa')) {
    return (
      icon: Icons.translate_rounded,
      tint: AppColors.queueIconTint,
      color: AppColors.queueText,
    );
  }
  if (g.contains('komputasi')) {
    return (
      icon: Icons.computer_rounded,
      tint: AppColors.quotaIconTint,
      color: AppColors.info,
    );
  }
  return (
    icon: Icons.calculate_outlined,
    tint: AppColors.quotaIconTint,
    color: AppColors.info,
  );
}

/// Pil status kuota berwarna (hijau, oranye, merah).
class QuotaBadge extends StatelessWidget {
  const QuotaBadge({super.key, required this.status, this.upper = false});

  final QuotaStatus status;
  final bool upper;

  @override
  Widget build(BuildContext context) {
    final s = quotaStyle(status);
    return InfoPill(
      text: upper ? s.label.toUpperCase() : s.label,
      background: s.tint,
      foreground: s.accent,
    );
  }
}

/// Kartu kelas di daftar Kuota.
class KelasCard extends StatelessWidget {
  const KelasCard({super.key, required this.kelas, required this.onTap});

  final Kelas kelas;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = quotaStyle(kelas.status);
    final ik = kelasIconStyle(kelas);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.r16),
        boxShadow: AppShadows.card,
        gradient: LinearGradient(
          colors: [Colors.white, Colors.white, s.tint.withValues(alpha: 0.6)],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: s.accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: ik.tint,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.r12),
                              ),
                              child: Icon(ik.icon, size: 20, color: ik.color),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(kelas.judul, style: AppTextStyles.heading),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${kelas.kelompok ?? 'Mata Kuliah Bersama'} • ${kelas.hariLabel}, ${kelas.jamLabel}',
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ),
                            QuotaBadge(status: kelas.status),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: LinearProgressIndicator(
                            value: kelas.terpakai,
                            minHeight: 5,
                            backgroundColor: AppColors.green50,
                            color: s.accent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              'Sisa ${kelas.sisaKursi} kursi',
                              style: AppTextStyles.captionBold
                                  .copyWith(color: s.accent),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Lihat detail ›',
                              style: AppTextStyles.captionBold,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
