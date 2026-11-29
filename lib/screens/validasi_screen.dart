import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/kelas.dart';
import '../models/validasi.dart';
import '../services/kelas_service.dart';
import '../services/profile_service.dart';
import '../services/service_utils.dart';
import '../services/validasi_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/hero_banner.dart';
import '../widgets/state_views.dart';
import '../widgets/status_pill.dart';
import '../widgets/sub_page_header.dart';

enum _Phase { intro, processing, result }

const _steps = [
  ('Prasyarat', 'Memeriksa mata kuliah prasyarat'),
  ('Batas SKS', 'Menghitung total SKS semester ini'),
  ('Bentrok jadwal', 'Membandingkan dengan KRS-mu'),
  ('Status kuota', 'Memeriksa kursi yang tersedia'),
];

/// Alur 04 Validasi -> 09 Proses -> 05 Berhasil / 10 Gagal.
class ValidasiScreen extends StatefulWidget {
  const ValidasiScreen({super.key, required this.kelasId});

  final int kelasId;

  @override
  State<ValidasiScreen> createState() => _ValidasiScreenState();
}

class _ValidasiScreenState extends State<ValidasiScreen> {
  Kelas? _kelas;
  int? _batasSks;
  ValidasiResult? _result;
  String? _error;
  bool _loadingKelas = true;
  _Phase _phase = _Phase.intro;
  int _step = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadKelas();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadKelas() async {
    setState(() {
      _loadingKelas = true;
      _error = null;
    });
    try {
      final kelasService = context.read<KelasService>();
      final profileService = context.read<ProfileService>();
      final k = await kelasService.fetchById(widget.kelasId);
      try {
        _batasSks = (await profileService.fetchMyProfile()).batasSks;
      } catch (_) {}
      if (!mounted) return;
      setState(() => _kelas = k);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loadingKelas = false);
    }
  }

  Future<void> _start() async {
    final validasi = context.read<ValidasiService>();
    final profile = context.read<ProfileService>();
    setState(() {
      _phase = _Phase.processing;
      _step = 0;
      _error = null;
    });

    // Animasi progres per pemeriksaan (minimal ~2 detik).
    _timer?.cancel();
    final animasi = Completer<void>();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (t) {
      if (!mounted) return t.cancel();
      setState(() => _step = (_step + 1).clamp(0, _steps.length));
      if (_step >= _steps.length) {
        t.cancel();
        animasi.complete();
      }
    });

    try {
      final hasil = await validasi.validasi(widget.kelasId);
      // Batas SKS hanya pelengkap tampilan; abaikan kalau gagal.
      try {
        _batasSks = (await profile.fetchMyProfile()).batasSks;
      } catch (_) {}
      await animasi.future;
      if (!mounted) return;
      setState(() {
        _result = hasil;
        _phase = _Phase.result;
      });
    } catch (e) {
      _timer?.cancel();
      if (!mounted) return;
      setState(() {
        _error = friendlyError(e);
        _phase = _Phase.intro;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = _kelas;
    final title = _phase == _Phase.result ? 'Hasil Validasi' : 'Validasi Kelayakan';
    final subtitle = switch (_phase) {
      _Phase.intro => k?.judul ?? 'Periksa kelayakan kelas',
      _Phase.processing => 'Pemeriksaan sedang berjalan',
      _Phase.result => k?.judul ?? '',
    };

    return PopScope(
      canPop: _phase != _Phase.processing,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            SubPageHeader(title: title, subtitle: subtitle),
            Expanded(
              child: _loadingKelas
                  ? const LoadingView()
                  : k == null
                      ? ErrorView(
                          message: _error ?? 'Kelas tidak ditemukan.',
                          onRetry: _loadKelas,
                        )
                      : switch (_phase) {
                          _Phase.intro => _Intro(
                              kelas: k,
                              batasSks: _batasSks,
                              error: _error,
                              onStart: _start,
                            ),
                          _Phase.processing => _Processing(step: _step),
                          _Phase.result => _Result(
                              kelas: k,
                              result: _result!,
                              batasSks: _batasSks,
                            ),
                        },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 04 Intro

class _Intro extends StatelessWidget {
  const _Intro({
    required this.kelas,
    required this.batasSks,
    required this.error,
    required this.onStart,
  });

  final Kelas kelas;
  final int? batasSks;
  final String? error;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        Icons.check_circle_outline_rounded,
        AppColors.validateIconTint,
        AppColors.success,
        'Prasyarat mata kuliah',
        (kelas.prasyarat ?? '').isEmpty
            ? 'Tidak ada prasyarat'
            : 'Memeriksa ${kelas.prasyarat}',
      ),
      (
        Icons.check_circle_outline_rounded,
        AppColors.validateIconTint,
        AppColors.success,
        'Batas SKS semester',
        batasSks == null
            ? 'Dihitung dari KRS-mu'
            : 'Maksimum $batasSks SKS per semester',
      ),
      (
        Icons.schedule_rounded,
        AppColors.quotaIconTint,
        AppColors.info,
        'Bentrok jadwal',
        'Dibandingkan dengan KRS aktif',
      ),
      (
        Icons.sync_rounded,
        AppColors.queueIconTint,
        AppColors.queueText,
        'Status kuota',
        'Data kursi secara real-time',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('Siap untuk divalidasi',
            style: AppTextStyles.title.copyWith(fontSize: 22)),
        const SizedBox(height: 8),
        Text('Periksa ringkasan sebelum sistem menjalankan pemeriksaan.',
            style: AppTextStyles.body),
        const SizedBox(height: 14),
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(kelas.judul, style: AppTextStyles.heading),
                    const SizedBox(height: 6),
                    Text(
                      'Lintas Departemen ITS • ${kelas.sks} SKS • ${kelas.hariLabel}, ${kelas.jamLabel}',
                      style: AppTextStyles.micro,
                    ),
                  ],
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.tealTint,
                  borderRadius: BorderRadius.circular(AppRadius.r12),
                ),
                child: const Icon(Icons.menu_book_rounded,
                    size: 20, color: AppColors.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Yang akan diperiksa', style: AppTextStyles.bodyBold),
        const SizedBox(height: 10),
        AppCard(
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding:
                      EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 14),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: items[i].$2,
                          borderRadius: BorderRadius.circular(AppRadius.r12),
                        ),
                        child: Icon(items[i].$1, size: 18, color: items[i].$3),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(items[i].$4, style: AppTextStyles.bodyBold),
                            const SizedBox(height: 2),
                            Text(items[i].$5, style: AppTextStyles.micro),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _Banner(
          icon: Icons.verified_user_outlined,
          text: 'Data berasal dari rekam akademik ITS dan tidak mengubah KRS.',
          color: AppColors.primary,
          background: AppColors.tealTint,
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          _Banner(
            icon: Icons.error_outline_rounded,
            text: error!,
            color: AppColors.danger,
            background: const Color(0xFFFBE4E4),
          ),
        ],
        const SizedBox(height: 16),
        AppButton(label: 'Mulai Validasi', onPressed: onStart),
      ],
    );
  }
}

// ------------------------------------------------------------ 09 Processing

class _Processing extends StatelessWidget {
  const _Processing({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final persen = (step / _steps.length * 100).round();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.r20),
            gradient: const LinearGradient(
              colors: [Color(0xFFE8F3FF), Color(0xFFC9E3FA)],
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.info,
                  shape: BoxShape.circle,
                ),
                child: Text('$persen%',
                    style: AppTextStyles.title
                        .copyWith(color: Colors.white, fontSize: 18)),
              ),
              const SizedBox(height: 16),
              Text('Memeriksa data akademik',
                  style: AppTextStyles.title.copyWith(fontSize: 18)),
              const SizedBox(height: 8),
              Text('Jangan tutup halaman selama proses berlangsung.',
                  style: AppTextStyles.caption, textAlign: TextAlign.center),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              for (var i = 0; i < _steps.length; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: i == _steps.length - 1 ? 0 : 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_steps[i].$1, style: AppTextStyles.bodyBold),
                            const SizedBox(height: 2),
                            Text(
                              i < step
                                  ? 'Selesai diperiksa'
                                  : i == step
                                      ? 'Sedang dibandingkan'
                                      : 'Menunggu pemeriksaan',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      if (i < step)
                        const InfoPill(
                          text: 'SELESAI',
                          background: AppColors.validateIconTint,
                          foreground: AppColors.success,
                        )
                      else if (i == step)
                        const InfoPill(
                          text: 'PROSES',
                          background: AppColors.quotaIconTint,
                          foreground: AppColors.info,
                        )
                      else
                        const InfoPill(
                          text: 'MENUNGGU',
                          background: AppColors.green50,
                          foreground: AppColors.textMuted,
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

// ------------------------------------------------------------ 05 / 10 Hasil

class _Result extends StatelessWidget {
  const _Result({
    required this.kelas,
    required this.result,
    required this.batasSks,
  });

  final Kelas kelas;
  final ValidasiResult result;
  final int? batasSks;

  @override
  Widget build(BuildContext context) {
    final lolos = result.lolos;
    final sksSetelah = result.sksSetelah;

    if (!lolos) {
      final alasan = result.alasanGagal;
      final (String label, String judul, String sub, String helper, String cta) =
          switch (alasan) {
        'prasyarat' => (
            'PRASYARAT',
            'Prasyarat belum terpenuhi',
            'Ada mata kuliah prasyarat yang belum lulus.',
            'Ambil atau selesaikan prasyarat sebelum memilih kelas ini.',
            'Cari Kelas Lain',
          ),
        'batas_sks' => (
            'BATAS SKS',
            'Batas SKS tidak mencukupi',
            'Total SKS melebihi batas semester.',
            'Kurangi beban SKS atau pilih kelas lain yang sesuai.',
            'Atur Beban SKS',
          ),
        'kuota_penuh' => (
            'KUOTA PENUH',
            'Kuota kelas sudah penuh',
            'Tidak ada kursi tersisa untuk kelas ini.',
            'Pilih kelas alternatif yang masih tersedia.',
            'Cari Kelas Alternatif',
          ),
        'bentrok_jadwal' => (
            'BENTROK JADWAL',
            'Belum memenuhi syarat',
            'Ditemukan kendala yang perlu diselesaikan.',
            'Pilih kelas lain yang jadwalnya tidak bertabrakan.',
            'Lihat Rekomendasi Alternatif',
          ),
        _ => (
            'TIDAK LOLOS',
            'Belum memenuhi syarat',
            'Ditemukan kendala yang perlu diselesaikan.',
            'Pilih kelas lain yang sesuai.',
            'Lihat Rekomendasi Alternatif',
          ),
      };
      final keterangan = (result.keterangan ?? '').isEmpty
          ? 'Ada pemeriksaan yang belum terpenuhi.'
          : result.keterangan!;
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          HeroBanner(tone: HeroTone.danger, title: judul, subtitle: sub),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoPill(
                  text: label,
                  background: const Color(0xFFFBE4E4),
                  foreground: AppColors.danger,
                ),
                const SizedBox(height: 10),
                Text(keterangan, style: AppTextStyles.bodyBold),
                const SizedBox(height: 6),
                Text(
                  alasan == 'bentrok_jadwal'
                      ? '${kelas.kelompok ?? 'Mata Kuliah Bersama'} • ${kelas.hariLabel}, ${kelas.jamLabel}'
                      : helper,
                  style: alasan == 'bentrok_jadwal'
                      ? AppTextStyles.micro
                      : AppTextStyles.caption.copyWith(color: AppColors.info),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: cta,
            onPressed: () => alasan == 'batas_sks' || alasan == 'prasyarat'
                ? context.go('/kuota')
                : context.push('/kuota/${kelas.id}/alternatif'),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'Kembali ke Detail',
            type: AppButtonType.secondary,
            onPressed: () => context.pop(),
          ),
        ],
      );
    }

    final rows = [
      _CheckRow(
        title: 'Prasyarat',
        ok: result.prasyaratOk,
        detail: result.prasyaratOk
            ? ((kelas.prasyarat ?? '').isEmpty
                ? 'Tidak ada prasyarat'
                : '${kelas.prasyarat} telah lulus')
            : 'Belum lulus ${(kelas.prasyarat ?? '').isEmpty ? 'prasyarat' : kelas.prasyarat}',
      ),
      _CheckRow(
        title: 'Batas SKS',
        ok: result.sksOk,
        detail: sksSetelah == null
            ? (result.sksOk ? 'Dalam batas SKS' : 'Melebihi batas SKS')
            : batasSks == null
                ? '$sksSetelah SKS setelah mengambil kelas ini'
                : result.sksOk
                    ? '$sksSetelah dari maksimum $batasSks SKS'
                    : '$sksSetelah SKS, melebihi batas $batasSks SKS',
      ),
      _CheckRow(
        title: 'Bentrok jadwal',
        ok: result.jadwalOk,
        detail: result.jadwalOk
            ? 'Tidak ditemukan bentrok'
            : (result.alasanGagal == 'bentrok_jadwal' &&
                    (result.keterangan ?? '').isNotEmpty
                ? result.keterangan!
                : 'Jadwal bertabrakan dengan kelas lain'),
      ),
      _CheckRow(
        title: 'Kuota kelas',
        ok: result.kuotaOk,
        detail: result.kuotaOk
            ? 'Tersisa ${kelas.sisaKursi} kursi'
            : 'Kuota kelas sudah penuh',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const HeroBanner(
          tone: HeroTone.success,
          title: 'Kamu memenuhi syarat',
          subtitle:
              'Kelas lintas departemen aman diambil berdasarkan data akademik terbaru.',
        ),
        const SizedBox(height: 16),
        Text('Ringkasan pemeriksaan', style: AppTextStyles.heading),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                rows[i],
                if (i != rows.length - 1) const SizedBox(height: 14),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (lolos) ...[
          const _Banner(
            icon: Icons.info_outline_rounded,
            text: 'Lanjutkan ke antrean digital untuk menyelesaikan pengambilan kelas.',
            color: AppColors.primary,
            background: AppColors.tealTint,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Ambil Antrean Digital',
            onPressed: () => context.push('/kuota/${kelas.id}/konfirmasi'),
          ),
        ] else ...[
          AppButton(
            label: 'Lihat Rekomendasi Alternatif',
            onPressed: () => context.push('/kuota/${kelas.id}/alternatif'),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'Kembali ke Detail Kelas',
            type: AppButtonType.secondary,
            onPressed: () => context.pop(),
          ),
        ],
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.title, required this.ok, required this.detail});

  final String title;
  final bool ok;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final color = ok ? AppColors.success : AppColors.danger;
    return Row(
      children: [
        Icon(
          ok ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
          size: 20,
          color: color,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.bodyBold),
              const SizedBox(height: 2),
              Text(detail, style: AppTextStyles.caption),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InfoPill(
          text: ok ? 'AMAN' : 'GAGAL',
          background: ok ? AppColors.validateIconTint : const Color(0xFFFBE4E4),
          foreground: color,
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.text,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.r12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: AppTextStyles.caption.copyWith(
                  color: color == AppColors.primary
                      ? AppColors.textBody
                      : color,
                )),
          ),
        ],
      ),
    );
  }
}
