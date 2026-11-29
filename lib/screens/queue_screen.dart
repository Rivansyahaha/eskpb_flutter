import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/queue_status.dart';
import '../providers/queue_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/state_views.dart';
import '../widgets/status_pill.dart';

/// 06 Status Antrean (+ 06C setelah Ubah Pengajuan, 38 Update Posisi).
class QueueScreen extends StatefulWidget {
  const QueueScreen({super.key});

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<QueueProvider>().load(force: true);
    });
  }

  Future<void> _refresh(QueueProvider queue) async {
    await queue.load(force: true);
    if (!mounted || queue.error != null) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.white,
          content: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    size: 18, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Status antrean diperbarui',
                        style: AppTextStyles.bodyBold),
                    Text('Data terbaru berhasil disinkronkan.',
                        style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }

  void _showFlashIfAny(QueueProvider queue) {
    if (queue.flash == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final msg = queue.takeFlash();
      if (msg == null) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFFE5FAF0),
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline_rounded,
                    size: 18, color: AppColors.success),
                const SizedBox(width: 8),
                Text(msg,
                    style: AppTextStyles.bodyBold
                        .copyWith(color: AppColors.success)),
              ],
            ),
          ),
        );
    });
  }

  @override
  Widget build(BuildContext context) {
    final queue = context.watch<QueueProvider>();
    final q = queue.status;
    _showFlashIfAny(queue);

    Widget body;
    if (q == null && queue.loading) {
      body = const LoadingView();
    } else if (q == null && queue.error != null) {
      body = ErrorView(
        message: queue.error!,
        onRetry: () => queue.load(force: true),
      );
    } else if (q == null) {
      body = EmptyView(
        icon: Icons.confirmation_number_outlined,
        title: 'Belum ada antrean aktif',
        message: 'Cek kuota dan validasi kelas, lalu ambil nomor antrean.',
        actionLabel: 'Cek Kuota',
        onAction: () => context.go('/kuota'),
      );
    } else {
      body = _Body(
        status: q,
        giliran: queue.giliran != null,
        refreshing: queue.loading,
        onRefresh: () => _refresh(queue),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 12,
              20,
              14,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFAFFFFFF), Color(0xF5EDFAFA)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x1A002E38),
                  blurRadius: 16,
                  spreadRadius: -5,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Antrean Digital', style: AppTextStyles.title),
                const SizedBox(height: 2),
                Text('Layanan Mata Kuliah Bersama ITS',
                    style: AppTextStyles.caption),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.status,
    required this.giliran,
    required this.refreshing,
    required this.onRefresh,
  });

  final QueueStatus status;
  final bool giliran;
  final bool refreshing;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (giliran) ...[
            Material(
              color: AppColors.queueTint,
              borderRadius: BorderRadius.circular(AppRadius.r14),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.r14),
                onTap: () => context.push('/antrean/giliran'),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active_rounded,
                          color: AppColors.queueText),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('Giliranmu sebentar lagi. Lihat detail.',
                            style: AppTextStyles.bodyBold),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: AppColors.queueText),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.r20),
              gradient: const LinearGradient(
                colors: [AppColors.green800, AppColors.green500],
              ),
            ),
            child: Column(
              children: [
                Text(
                  'NOMOR ANTREAN KAMU',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.summaryLabel,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  status.nomor,
                  style: AppTextStyles.display.copyWith(
                    fontSize: 44,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                InfoPill(
                  text: status.dipanggil ? 'GILIRANMU' : 'SEDANG MENUNGGU',
                  background: AppColors.queueTint,
                  foreground: AppColors.queueText,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${status.sedangDilayani} / ${status.urutan}',
                          style: AppTextStyles.title.copyWith(fontSize: 18)),
                      const SizedBox(height: 4),
                      Text('Posisi sekarang', style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('± ${status.estimasiMenit} menit',
                          style: AppTextStyles.title.copyWith(fontSize: 18)),
                      const SizedBox(height: 4),
                      Text('Estimasi waktu', style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pengajuan Mata Kuliah', style: AppTextStyles.bodyBold),
                const SizedBox(height: 10),
                Text(status.judulKelas,
                    style: AppTextStyles.title.copyWith(fontSize: 18)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text('${status.sks} SKS',
                          style: AppTextStyles.caption),
                    ),
                    const InfoPill(text: 'Status Pengajuan Aktif'),
                  ],
                ),
                if (!status.dipanggil) ...[
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Ubah Pengajuan',
                    type: AppButtonType.secondary,
                    onPressed: () => context.push('/antrean/ubah'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Perjalanan antrean',
                          style: AppTextStyles.bodyBold),
                    ),
                    Text('${status.persen}%', style: AppTextStyles.captionBold),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: (status.persen / 100).clamp(0, 1),
                    minHeight: 6,
                    backgroundColor: AppColors.green50,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${status.sisaSebelum} antrean lagi sebelum giliranmu',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: AppColors.queueTint,
            borderRadius: BorderRadius.circular(AppRadius.r12),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.r12),
              onTap: () => context.push('/antrean/loket'),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Tetap dekat dengan loket',
                          style: AppTextStyles.bodyBold),
                      const SizedBox(height: 2),
                      Text('Notifikasi dikirim sekitar 5 menit sebelum giliran.',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
                    const Icon(Icons.notifications_none_rounded,
                        color: AppColors.queueText),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Perbarui Status',
            loading: refreshing,
            onPressed: onRefresh,
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'Batalkan Antrean',
            type: AppButtonType.secondary,
            onPressed: () => context.push('/antrean/batal'),
          ),
        ],
      ),
    );
  }
}
