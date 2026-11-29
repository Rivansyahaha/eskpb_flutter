import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/account.dart';
import '../providers/queue_provider.dart';
import '../services/service_utils.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/hero_banner.dart';
import '../widgets/sub_page_header.dart';
import '../utils/format.dart';

/// 14 Konfirmasi Pembatalan -> RPC batalkan_antrean -> 19.
class BatalkanAntreanScreen extends StatefulWidget {
  const BatalkanAntreanScreen({super.key});

  @override
  State<BatalkanAntreanScreen> createState() => _BatalkanAntreanScreenState();
}

class _BatalkanAntreanScreenState extends State<BatalkanAntreanScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _cancel() async {
    final queue = context.read<QueueProvider>();
    final router = GoRouter.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await queue.cancel();
      router.go('/antrean/dibatalkan', extra: result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nomor = context.watch<QueueProvider>().status?.nomor ?? 'ini';
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Batalkan Antrean',
            subtitle: 'Konfirmasi tindakan',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                HeroBanner(
                  tone: HeroTone.danger,
                  title: 'Batalkan antrean $nomor?',
                  subtitle:
                      'Posisi antrean tidak dapat dipulihkan setelah dibatalkan.',
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dampak pembatalan', style: AppTextStyles.bodyBold),
                      const SizedBox(height: 8),
                      for (final t in [
                        'Nomor $nomor akan dilepas',
                        'Kamu perlu mengambil nomor baru',
                        'Riwayat pembatalan tetap tersimpan',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('•  $t', style: AppTextStyles.caption),
                        ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.danger)),
                ],
                const SizedBox(height: 16),
                AppButton(
                  label: 'Ya, Batalkan Antrean',
                  loading: _busy,
                  onPressed: _cancel,
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Kembali ke Status',
                  type: AppButtonType.secondary,
                  onPressed: _busy ? null : () => context.pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 19 Antrean Dibatalkan.
class AntreanDibatalkanScreen extends StatelessWidget {
  const AntreanDibatalkanScreen({super.key, required this.result});

  final CancelResult result;

  @override
  Widget build(BuildContext context) {
    final waktu = result.dibatalkanAt == null
        ? '-'
        : formatTanggalWaktu(result.dibatalkanAt!);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Status Antrean',
            subtitle: 'Pembatalan berhasil',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                HeroBanner(
                  tone: HeroTone.success,
                  title: 'Antrean telah dibatalkan',
                  subtitle: 'Nomor ${result.nomor} sudah dilepas dari sistem.',
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    children: [
                      _Row('Nomor antrean', result.nomor),
                      _Row('Layanan', 'Validasi ${result.judulKelas}'),
                      _Row('Waktu pembatalan', waktu),
                      _Row('Status', 'Dibatalkan oleh mahasiswa', last: true),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Kembali ke Beranda',
                  onPressed: () => context.go('/beranda'),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Lihat Riwayat',
                  type: AppButtonType.secondary,
                  onPressed: () => context.go('/profil/riwayat'),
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
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
