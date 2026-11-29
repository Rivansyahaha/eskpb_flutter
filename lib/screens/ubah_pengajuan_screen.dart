import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/kelas.dart';
import '../models/validasi.dart';
import '../providers/queue_provider.dart';
import '../services/kelas_service.dart';
import '../services/service_utils.dart';
import '../services/validasi_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/hero_banner.dart';
import '../widgets/kelas_card.dart';
import '../widgets/state_views.dart';
import '../widgets/status_pill.dart';
import '../widgets/sub_page_header.dart';

/// Pasangan kelas lama dan baru yang dikirim ke layar konfirmasi (06B).
class UbahArgs {
  const UbahArgs({required this.lama, required this.baru});
  final Kelas lama;
  final Kelas baru;
}

/// 06A Ubah Pengajuan: pilih kelas pengganti.
class UbahPengajuanScreen extends StatefulWidget {
  const UbahPengajuanScreen({super.key});

  @override
  State<UbahPengajuanScreen> createState() => _UbahPengajuanScreenState();
}

class _UbahPengajuanScreenState extends State<UbahPengajuanScreen> {
  Kelas? _lama;
  List<Kelas> _kandidat = [];
  int? _selectedId; // tetap tersimpan saat kembali dari 06B
  String _query = '';
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final q = context.read<QueueProvider>().status;
    final service = context.read<KelasService>();
    if (q == null) {
      setState(() {
        _loading = false;
        _error = 'Tidak ada antrean aktif.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final lama = await service.fetchById(q.kelasId);
      final list = await service.fetchReplacements(lama);
      if (!mounted) return;
      setState(() {
        _lama = lama;
        _kandidat = list;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = context.watch<QueueProvider>().status;
    final lama = _lama;
    final query = _query.trim().toLowerCase();
    final list = _kandidat
        .where((k) =>
            query.isEmpty ||
            k.namaMk.toLowerCase().contains(query) ||
            k.kode.toLowerCase().contains(query) ||
            'kelas ${k.nomor}'.contains(query))
        .toList();
    Kelas? selected;
    for (final k in _kandidat) {
      if (k.id == _selectedId) selected = k;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Ubah Pengajuan',
            subtitle: 'Pilih mata kuliah pengganti',
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : lama == null
                    ? ErrorView(message: _error ?? 'Gagal memuat.', onRetry: _load)
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Pengajuan saat ini',
                                    style: AppTextStyles.caption),
                                const SizedBox(height: 6),
                                Text(lama.judul,
                                    style: AppTextStyles.title
                                        .copyWith(fontSize: 18)),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('${lama.sks} SKS',
                                          style: AppTextStyles.micro),
                                    ),
                                    const InfoPill(text: 'Pengajuan Aktif'),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text('Nomor antrean ${q?.nomor ?? '-'}',
                                    style: AppTextStyles.caption),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          _SearchBox(onChanged: (v) => setState(() => _query = v)),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Text('Pilihan mata kuliah pengganti',
                                    style: AppTextStyles.bodyBold),
                              ),
                              Text('${list.length} kelas',
                                  style: AppTextStyles.caption),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (list.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 16),
                              child: EmptyView(
                                icon: Icons.search_off_rounded,
                                title: 'Tidak ada kelas pengganti',
                                message:
                                    'Belum ada kelas lain yang masih tersedia.',
                              ),
                            )
                          else
                            for (final k in list) ...[
                              _CandidateCard(
                                kelas: k,
                                selected: k.id == _selectedId,
                                onTap: () => setState(() => _selectedId = k.id),
                              ),
                              const SizedBox(height: 10),
                            ],
                          const SizedBox(height: 4),
                          Text(
                            'Pengajuan lama tetap aktif sampai perubahan berhasil disimpan.',
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            label: 'Lanjutkan',
                            onPressed: selected == null
                                ? null
                                : () => context.push(
                                      '/antrean/ubah/konfirmasi',
                                      extra: UbahArgs(lama: lama, baru: selected!),
                                    ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Text(
                              selected == null
                                  ? 'Pilih kelas pengganti untuk melanjutkan'
                                  : '${selected.judul} dipilih sebagai kelas pengganti',
                              style: AppTextStyles.micro,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r14),
        border: Border.all(color: AppColors.green50),
      ),
      child: TextField(
        onChanged: onChanged,
        style: AppTextStyles.bodyLarge,
        decoration: InputDecoration(
          hintText: 'Cari mata kuliah pengganti',
          hintStyle: AppTextStyles.body,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          suffixIcon: const Icon(Icons.search_rounded,
              size: 18, color: AppColors.green700),
        ),
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({
    required this.kelas,
    required this.selected,
    required this.onTap,
  });

  final Kelas kelas;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = quotaStyle(kelas.status);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r16),
        boxShadow: AppShadows.card,
        border: Border.all(
          color: selected ? AppColors.primary : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.r16),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.r16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.validateIconTint,
                        borderRadius: BorderRadius.circular(AppRadius.r12),
                      ),
                      child: const Icon(Icons.flag_outlined,
                          size: 18, color: AppColors.success),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(kelas.judul, style: AppTextStyles.bodyBold),
                          const SizedBox(height: 2),
                          Text(
                            '${kelas.sks} SKS • ${kelas.hariLabel}, ${kelas.jamLabel}',
                            style: AppTextStyles.micro,
                          ),
                        ],
                      ),
                    ),
                    QuotaBadge(status: kelas.status),
                  ],
                ),
                const SizedBox(height: 10),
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
                    Expanded(
                      child: Text(
                        'Kuota ${kelas.kuota - kelas.sisaKursi}/${kelas.kuota} • Sisa ${kelas.sisaKursi} kursi',
                        style: AppTextStyles.captionBold
                            .copyWith(color: s.accent),
                      ),
                    ),
                    SizedBox(
                      width: 104,
                      child: AppButton(
                        label: selected ? '✓  Dipilih' : 'Pilih Kelas',
                        type: selected
                            ? AppButtonType.primary
                            : AppButtonType.secondary,
                        onPressed: onTap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 06B Konfirmasi Perubahan: validasi pengganti, lalu Simpan Perubahan.
class KonfirmasiPerubahanScreen extends StatefulWidget {
  const KonfirmasiPerubahanScreen({super.key, required this.args});

  final UbahArgs args;

  @override
  State<KonfirmasiPerubahanScreen> createState() =>
      _KonfirmasiPerubahanScreenState();
}

class _KonfirmasiPerubahanScreenState extends State<KonfirmasiPerubahanScreen> {
  ValidasiResult? _result;
  String? _error;
  String? _saveError;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _validate();
  }

  Future<void> _validate() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await context.read<ValidasiService>().validasi(
            widget.args.baru.id,
            abaikanKelasId: widget.args.lama.id,
          );
      if (!mounted) return;
      setState(() => _result = r);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final queue = context.read<QueueProvider>();
    final router = GoRouter.of(context);
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await queue.changeClass(widget.args.baru.id);
      router.go('/antrean');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saveError = friendlyError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final nomor = context.watch<QueueProvider>().status?.nomor ?? '-';
    final lama = widget.args.lama;
    final baru = widget.args.baru;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Konfirmasi Perubahan',
            subtitle: 'Perbarui pengajuan mata kuliah',
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : r == null
                    ? ErrorView(message: _error ?? 'Gagal memvalidasi.', onRetry: _validate)
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          HeroBanner(
                            tone: r.lolos ? HeroTone.success : HeroTone.danger,
                            title: r.lolos
                                ? 'Validasi Pengganti Berhasil'
                                : 'Pengganti Belum Memenuhi Syarat',
                            subtitle: r.lolos ? null : r.keterangan,
                          ),
                          const SizedBox(height: 12),
                          AppCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                _BeforeAfter(
                                  label: 'Pengajuan sebelumnya',
                                  title: lama.judul,
                                  sks: lama.sks,
                                ),
                                const SizedBox(height: 12),
                                _BeforeAfter(
                                  label: 'Pengajuan pengganti',
                                  title: baru.judul,
                                  sks: baru.sks,
                                  detail: '${baru.hariLabel}, ${baru.jamLabel}',
                                  highlight: true,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text('Ringkasan pemeriksaan',
                              style: AppTextStyles.bodyBold),
                          const SizedBox(height: 8),
                          AppCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                _Check('Prasyarat mata kuliah', r.prasyaratOk),
                                _Check('Batas SKS', r.sksOk),
                                _Check('Bentrok jadwal', r.jadwalOk),
                                _Check('Ketersediaan kuota', r.kuotaOk,
                                    last: true),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          AppCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Nomor antrean',
                                          style: AppTextStyles.caption),
                                      const SizedBox(height: 2),
                                      Text(nomor,
                                          style: AppTextStyles.title
                                              .copyWith(fontSize: 22)),
                                    ],
                                  ),
                                ),
                                const InfoPill(text: 'Sedang Menunggu'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.tealTint,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.r12),
                            ),
                            child: Text(
                              'Pengajuan lama tetap aktif sampai perubahan dikonfirmasi dan disimpan. Nomor antrean tidak berubah.',
                              style: AppTextStyles.caption,
                            ),
                          ),
                          if (_saveError != null) ...[
                            const SizedBox(height: 12),
                            Text(_saveError!,
                                style: AppTextStyles.caption
                                    .copyWith(color: AppColors.danger)),
                          ],
                          const SizedBox(height: 16),
                          AppButton(
                            label: 'Simpan Perubahan',
                            loading: _saving,
                            onPressed: r.lolos ? _save : null,
                          ),
                          const SizedBox(height: 10),
                          AppButton(
                            label: 'Kembali Pilih Kelas',
                            type: AppButtonType.secondary,
                            onPressed: _saving ? null : () => context.pop(),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _BeforeAfter extends StatelessWidget {
  const _BeforeAfter({
    required this.label,
    required this.title,
    required this.sks,
    this.detail,
    this.highlight = false,
  });

  final String label;
  final String title;
  final int sks;
  final String? detail;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              const SizedBox(height: 2),
              Text(
                title,
                style: AppTextStyles.bodyBold.copyWith(
                  color: highlight ? AppColors.primary : AppColors.textStrong,
                ),
              ),
              if (detail != null) ...[
                const SizedBox(height: 2),
                Text(detail!, style: AppTextStyles.micro),
              ],
            ],
          ),
        ),
        Text('$sks SKS', style: AppTextStyles.captionBold),
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.label, this.ok, {this.last = false});

  final String label;
  final bool ok;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = ok ? AppColors.success : AppColors.danger;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
              size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: AppTextStyles.bodyBold)),
          InfoPill(
            text: ok ? 'Berhasil' : 'Gagal',
            background:
                ok ? AppColors.validateIconTint : const Color(0xFFFBE4E4),
            foreground: color,
          ),
        ],
      ),
    );
  }
}
