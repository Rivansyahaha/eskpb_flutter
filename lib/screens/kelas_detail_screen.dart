import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/kelas.dart';
import '../services/kelas_service.dart';
import '../services/service_utils.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/kelas_card.dart';
import '../widgets/state_views.dart';
import '../widgets/safe_asset_image.dart';
import '../widgets/status_pill.dart';
import '../widgets/sub_page_header.dart';

class KelasDetailScreen extends StatefulWidget {
  const KelasDetailScreen({super.key, required this.kelasId});

  final int kelasId;

  @override
  State<KelasDetailScreen> createState() => _KelasDetailScreenState();
}

class _KelasDetailScreenState extends State<KelasDetailScreen> {
  Kelas? _kelas;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final k = await context.read<KelasService>().fetchById(widget.kelasId);
      if (!mounted) return;
      setState(() => _kelas = k);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = _kelas;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SubPageHeader(
            title: 'Detail Kelas',
            subtitle: 'Mata Kuliah Bersama • Lintas Departemen',
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : k == null
                    ? ErrorView(
                        message: _error ?? 'Kelas tidak ditemukan.',
                        onRetry: _load,
                      )
                    : _Body(kelas: k),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.kelas});

  final Kelas kelas;

  @override
  Widget build(BuildContext context) {
    final s = quotaStyle(kelas.status);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(kelas.namaMk, style: AppTextStyles.title.copyWith(fontSize: 24)),
        const SizedBox(height: 10),
        Row(
          children: [
            InfoPill(text: 'KELAS ${kelas.nomor}'),
            const SizedBox(width: 8),
            QuotaBadge(status: kelas.status, upper: true),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.r16),
            gradient: AppGradients.insight,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MATA KULIAH BERSAMA',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.summaryLabel,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('${kelas.sks} SKS', style: AppTextStyles.headline),
                    const SizedBox(height: 12),
                    Text(
                      'Kelompok ${kelas.kelompok ?? '-'} • Lintas Departemen ITS',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.summarySubtle),
                    ),
                  ],
                ),
              ),
              InfoPill(
                text: 'Sisa ${kelas.sisaKursi} kursi',
                background: s.tint,
                foreground: s.accent,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Jadwal',
                value: '${kelas.hariLabel}, ${kelas.rentangJam}',
              ),
              _InfoRow(
                icon: Icons.meeting_room_outlined,
                label: 'Ruangan',
                value: kelas.lokasi.isEmpty
                    ? '-'
                    : [kelas.gedung, kelas.ruangan]
                        .whereType<String>()
                        .join(' • '),
              ),
              _InfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Dosen',
                value: kelas.dosen ?? '-',
              ),
              _InfoRow(
                icon: Icons.school_outlined,
                label: 'Prasyarat',
                value: (kelas.prasyarat ?? '').isEmpty
                    ? 'Tidak ada'
                    : kelas.prasyarat!,
                last: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.quotaIconTint,
            borderRadius: BorderRadius.circular(AppRadius.r12),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  size: 16, color: AppColors.info),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Validasi memeriksa prasyarat, batas SKS, bentrok jadwal, dan kuota terbaru.',
                  style: AppTextStyles.caption,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppButton(
          label: 'Validasi Kelayakan',
          onPressed: () => context.push('/kuota/${kelas.id}/validasi'),
        ),
        const SizedBox(height: 12),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.r16),
            boxShadow: AppShadows.card,
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 150,
                child: SafeAssetImage(
                  AppAssets.campus,
                  fit: BoxFit.cover,
                  fallback: const SizedBox.shrink(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOKASI PERKULIAHAN',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      kelas.lokasi.isEmpty ? 'Belum ditentukan' : kelas.lokasi,
                      style: AppTextStyles.title.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text('Kampus ITS Sukolilo', style: AppTextStyles.caption),
                    const SizedBox(height: 12),
                    Material(
                      color: AppColors.tealTint,
                      borderRadius: BorderRadius.circular(AppRadius.r12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.r12),
                        onTap: () => _showDirections(context, kelas),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Buka petunjuk',
                                  style: AppTextStyles.captionBold),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward_rounded,
                                  size: 14, color: AppColors.primary),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.tealTint,
              borderRadius: BorderRadius.circular(AppRadius.r12),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.caption),
                const SizedBox(height: 2),
                Text(value, style: AppTextStyles.bodyBold),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _showDirections(BuildContext context, Kelas kelas) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Petunjuk menuju kelas', style: AppTextStyles.title),
            const SizedBox(height: 12),
            Text(
              kelas.lokasi.isEmpty ? 'Lokasi belum ditentukan.' : kelas.lokasi,
              style: AppTextStyles.heading,
            ),
            const SizedBox(height: 6),
            Text(
              'Kampus ITS Sukolilo. Datang 10 menit sebelum ${kelas.hariLabel} ${kelas.jamLabel} dan cek papan pengumuman gedung bila ruangan berubah.',
              style: AppTextStyles.bodyLarge.copyWith(height: 1.5),
            ),
            const SizedBox(height: 16),
            AppButton(label: 'Mengerti', onPressed: () => Navigator.pop(ctx)),
          ],
        ),
      ),
    ),
  );
}
