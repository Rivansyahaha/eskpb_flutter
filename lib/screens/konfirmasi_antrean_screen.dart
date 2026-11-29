import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/kelas.dart';
import '../providers/queue_provider.dart';
import '../services/kelas_service.dart';
import '../services/queue_service.dart';
import '../services/service_utils.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/state_views.dart';
import '../widgets/status_pill.dart';
import '../widgets/sub_page_header.dart';

/// 12 Konfirmasi Antrean -> RPC ambil_antrean -> layar Status Antrean.
class KonfirmasiAntreanScreen extends StatefulWidget {
  const KonfirmasiAntreanScreen({super.key, required this.kelasId});

  final int kelasId;

  @override
  State<KonfirmasiAntreanScreen> createState() =>
      _KonfirmasiAntreanScreenState();
}

class _KonfirmasiAntreanScreenState extends State<KonfirmasiAntreanScreen> {
  Kelas? _kelas;
  String? _loadError;
  String? _submitError;
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final k = await context.read<KelasService>().fetchById(widget.kelasId);
      if (!mounted) return;
      setState(() => _kelas = k);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadError = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _ambil() async {
    final queueService = context.read<QueueService>();
    final queue = context.read<QueueProvider>();
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    try {
      final nomor = await queueService.ambil(widget.kelasId);
      await queue.load(force: true);
      messenger.showSnackBar(
        SnackBar(content: Text('Nomor antrean $nomor berhasil diambil')),
      );
      router.go('/antrean');
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitError = friendlyError(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = _kelas;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Ambil Antrean Digital',
            subtitle: 'Konfirmasi layanan Mata Kuliah Bersama',
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : k == null
                    ? ErrorView(
                        message: _loadError ?? 'Gagal memuat.',
                        onRetry: _load,
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: [
                          Text('Konfirmasi antrean',
                              style: AppTextStyles.title.copyWith(fontSize: 22)),
                          const SizedBox(height: 8),
                          Text(
                            'Pastikan detail layanan berikut sudah benar.',
                            style: AppTextStyles.body,
                          ),
                          const SizedBox(height: 14),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const InfoPill(
                                      text: 'VALIDASI KELAS',
                                      background: AppColors.validateIconTint,
                                      foreground: AppColors.success,
                                    ),
                                    const Spacer(),
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.quotaIconTint,
                                        borderRadius: BorderRadius.circular(
                                            AppRadius.r12),
                                      ),
                                      child: const Icon(
                                          Icons.playlist_add_check_rounded,
                                          size: 20,
                                          color: AppColors.info),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(k.judul,
                                    style: AppTextStyles.title
                                        .copyWith(fontSize: 18)),
                                const SizedBox(height: 4),
                                Text(
                                  '${k.hariLabel}, ${k.rentangJam} • ${k.sks} SKS',
                                  style: AppTextStyles.micro,
                                ),
                                if (k.lokasi.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(k.lokasi, style: AppTextStyles.micro),
                                ],
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.tealTint,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.r12),
                                  ),
                                  child: Text(
                                    'Layanan Mata Kuliah Bersama ITS • Sisa ${k.sisaKursi} kursi',
                                    style: AppTextStyles.caption,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          AppCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Sebelum mengambil nomor',
                                    style: AppTextStyles.bodyBold),
                                const SizedBox(height: 8),
                                for (final t in const [
                                  'Aktifkan notifikasi giliran',
                                  'Tetap dekat ketika antrean hampir tiba',
                                  'Nomor hangus jika tidak hadir',
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.check_rounded,
                                            size: 14,
                                            color: AppColors.success),
                                        const SizedBox(width: 8),
                                        Text(t, style: AppTextStyles.caption),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (_submitError != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBE4E4),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.r12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      size: 16, color: AppColors.danger),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _submitError!,
                                      style: AppTextStyles.caption
                                          .copyWith(color: AppColors.danger),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          AppButton(
                            label: 'Ambil Nomor Antrean',
                            loading: _submitting,
                            onPressed: _ambil,
                          ),
                          const SizedBox(height: 10),
                          AppButton(
                            label: 'Kembali',
                            type: AppButtonType.secondary,
                            onPressed: _submitting ? null : () => context.pop(),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
