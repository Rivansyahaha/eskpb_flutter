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
import '../widgets/sub_page_header.dart';

/// 11 Rekomendasi Alternatif: kelas lain dari MK yang sama, tidak bentrok.
class AlternatifScreen extends StatefulWidget {
  const AlternatifScreen({super.key, required this.kelasId});

  final int kelasId;

  @override
  State<AlternatifScreen> createState() => _AlternatifScreenState();
}

class _AlternatifScreenState extends State<AlternatifScreen> {
  List<Kelas>? _list;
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
      final service = context.read<KelasService>();
      final kelas = await service.fetchById(widget.kelasId);
      final alt = await service.fetchAlternatives(kelas);
      if (!mounted) return;
      setState(() => _list = alt);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Rekomendasi Alternatif',
            subtitle: 'Kelas tanpa bentrok jadwal',
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : list == null
                    ? ErrorView(message: _error ?? 'Gagal memuat.', onRetry: _load)
                    : list.isEmpty
                        ? EmptyView(
                            icon: Icons.event_busy_outlined,
                            title: 'Belum ada kelas alternatif',
                            message:
                                'Tidak ada kelas lain untuk mata kuliah ini yang masih tersedia dan tidak bentrok.',
                            actionLabel: 'Kembali ke Kuota',
                            onAction: () => context.go('/kuota'),
                          )
                        : _List(list: list),
          ),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.list});

  final List<Kelas> list;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('Kelas yang tersedia',
            style: AppTextStyles.title.copyWith(fontSize: 22)),
        const SizedBox(height: 8),
        Text('Pilihan berikut memenuhi prasyarat dan jadwalmu.',
            style: AppTextStyles.body),
        const SizedBox(height: 14),
        for (var i = 0; i < list.length; i++) ...[
          _AltCard(kelas: list[i], best: i == 0),
          const SizedBox(height: 12),
        ],
        AppCard(
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${list.length}',
                  style: AppTextStyles.title
                      .copyWith(color: Colors.white, fontSize: 18),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kenapa kelas ini direkomendasikan?',
                        style: AppTextStyles.bodyBold),
                    const SizedBox(height: 4),
                    Text(
                      'Kelas dari mata kuliah yang sama, masih ada kursi, dan tidak bentrok dengan KRS-mu. Urut dari kursi terbanyak.',
                      style: AppTextStyles.caption,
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

class _AltCard extends StatelessWidget {
  const _AltCard({required this.kelas, required this.best});

  final Kelas kelas;
  final bool best;

  @override
  Widget build(BuildContext context) {
    final s = quotaStyle(kelas.status);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kelas.judul, style: AppTextStyles.heading),
          const SizedBox(height: 4),
          Text(
            '${kelas.kelompok ?? 'Mata Kuliah Bersama'} • ${kelas.hariLabel}, ${kelas.jamLabel}',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.validateIconTint,
              borderRadius: BorderRadius.circular(AppRadius.r8),
            ),
            child: Text(
              best ? 'PALING SESUAI' : 'TERSEDIA',
              style: AppTextStyles.captionBold.copyWith(color: AppColors.success),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sisa ${kelas.sisaKursi} kursi',
            style: AppTextStyles.captionBold.copyWith(color: s.accent),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'Pilih Kelas',
            onPressed: () => context.push('/kuota/${kelas.id}/validasi'),
          ),
        ],
      ),
    );
  }
}
