import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/queue_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/sub_page_header.dart';

/// 37 Info Loket SKPB. Jam dan lokasi loket tetap (tidak ada di database);
/// jumlah antrean dan estimasi dari antrean aktif pengguna.
class InfoLoketScreen extends StatelessWidget {
  const InfoLoketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final q = context.watch<QueueProvider>().status;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Info Loket SKPB',
            subtitle: 'Layanan akademik Mata Kuliah Bersama',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Informasi loket layanan',
                    style: AppTextStyles.title.copyWith(fontSize: 22)),
                const SizedBox(height: 8),
                Text(
                  'Datang sesuai giliran jika sistem meminta verifikasi langsung.',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Loket Akademik SKPB',
                          style: AppTextStyles.title.copyWith(fontSize: 17)),
                      const SizedBox(height: 12),
                      const _Row('Jam layanan', 'Senin–Jumat, 08.00–15.00'),
                      const _Row('Lokasi', 'Gedung Rektorat Lt. 1'),
                      _Row(
                        'Antrean aktif',
                        q == null ? '-' : '${q.sisaSebelum} mahasiswa di depanmu',
                      ),
                      _Row(
                        'Estimasi',
                        q == null ? '-' : '± ${q.estimasiMenit} menit',
                        last: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.quotaIconTint,
                    borderRadius: BorderRadius.circular(AppRadius.r14),
                    border: Border.all(color: const Color(0xFFC9E3FA)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Catatan layanan',
                          style: AppTextStyles.bodyBold
                              .copyWith(color: AppColors.info)),
                      const SizedBox(height: 6),
                      Text(
                        'Bawa KTM dan screenshot hasil validasi jika diminta petugas akademik.',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Kembali ke Antrean',
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/antrean'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.green50)),
      ),
      child: Row(
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right, style: AppTextStyles.bodyBold),
          ),
        ],
      ),
    );
  }
}
