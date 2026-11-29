import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/queue_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/hero_banner.dart';
import '../widgets/state_views.dart';
import '../widgets/status_pill.dart';
import '../widgets/sub_page_header.dart';

/// 13 Notifikasi Giliran (dari tabel notifikasi, tipe giliran_dekat).
class GiliranScreen extends StatelessWidget {
  const GiliranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final queue = context.watch<QueueProvider>();
    final q = queue.status;
    final notif = queue.giliran;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SubPageHeader(
            title: 'Notifikasi Giliran',
            subtitle: q == null ? null : 'Antrean ${q.nomor}',
          ),
          Expanded(
            child: q == null
                ? EmptyView(
                    icon: Icons.notifications_none_rounded,
                    title: 'Tidak ada notifikasi',
                    message: 'Belum ada antrean aktif.',
                    actionLabel: 'Ke Antrean',
                    onAction: () => context.go('/antrean'),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      HeroBanner(
                        tone: HeroTone.warning,
                        title: notif?.judul ?? 'Giliranmu sebentar lagi',
                        subtitle: notif?.isi ??
                            'Bersiap menuju layanan Mata Kuliah Bersama ITS.',
                      ),
                      const SizedBox(height: 12),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(q.nomor,
                                style: AppTextStyles.display
                                    .copyWith(fontSize: 32)),
                            const SizedBox(height: 6),
                            Text(
                              'Sekitar ${q.estimasiMenit} menit lagi  •  Layanan Mata Kuliah Bersama',
                              style: AppTextStyles.caption,
                            ),
                            const SizedBox(height: 10),
                            InfoPill(
                              text: '${q.sisaSebelum} ANTREAN SEBELUMMU',
                              background: AppColors.queueTint,
                              foreground: AppColors.queueText,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Lihat Status Antrean',
                        onPressed: () async {
                          await queue.markGiliranRead();
                          if (context.mounted) context.go('/antrean');
                        },
                      ),
                      const SizedBox(height: 10),
                      AppButton(
                        label: 'Saya Mengerti',
                        type: AppButtonType.secondary,
                        onPressed: () async {
                          await queue.markGiliranRead();
                          if (context.mounted) context.go('/antrean');
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
