import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/kelas.dart';
import '../providers/kuota_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/kelas_card.dart';
import '../widgets/safe_asset_image.dart';
import '../widgets/state_views.dart';
import 'filter_sheet.dart';

class QuotaScreen extends StatefulWidget {
  const QuotaScreen({super.key});

  @override
  State<QuotaScreen> createState() => _QuotaScreenState();
}

class _QuotaScreenState extends State<QuotaScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<KuotaProvider>().load();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kuota = context.watch<KuotaProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _Header(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => kuota.load(force: true),
              child: _content(kuota),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(KuotaProvider kuota) {
    if (!kuota.loaded && kuota.loading) return const LoadingView();
    if (!kuota.loaded) {
      return _scrollable(
        ErrorView(
          message: kuota.error ?? 'Data belum tersedia.',
          onRetry: () => kuota.load(force: true),
        ),
      );
    }

    final hasil = kuota.hasil;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          kuota.urutKuota
              ? 'Urut berdasarkan kuota'
              : 'Temukan Mata Kuliah Bersama',
          style: AppTextStyles.title.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 8),
        Text(
          kuota.urutKuota
              ? 'Kelas dengan kursi paling sedikit tampil lebih dulu.'
              : 'Pilih kelas lintas departemen yang sesuai jadwalmu.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 14),
        _SearchField(controller: _search, onChanged: kuota.setQuery),
        const SizedBox(height: 12),
        _FilterChips(kuota: kuota),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                kuota.urutKuota ? 'Urutan kuota terkecil' : 'Hasil pencarian',
                style: AppTextStyles.heading,
              ),
            ),
            Text(
              kuota.urutKuota ? 'Prioritas antrean' : '${hasil.length} kelas',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (hasil.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: EmptyView(
              icon: Icons.search_off_rounded,
              title: 'Kelas tidak ditemukan',
              message: 'Coba ubah kata kunci atau atur ulang filter.',
              actionLabel: kuota.jumlahFilterAktif > 0 || kuota.query.isNotEmpty
                  ? 'Atur Ulang'
                  : null,
              onAction: () {
                _search.clear();
                kuota.setQuery('');
                kuota.resetFilters();
              },
            ),
          )
        else
          for (final k in hasil) ...[
            KelasCard(
              kelas: k,
              onTap: () => context.push('/kuota/${k.id}'),
            ),
            const SizedBox(height: 12),
          ],
        if (kuota.rekomendasi != null) ...[
          const SizedBox(height: 4),
          _RecommendationCard(
            kelas: kuota.rekomendasi!.kelas,
            persen: kuota.rekomendasi!.persen,
            onTap: () => context.push('/kuota/${kuota.rekomendasi!.kelas.id}'),
          ),
        ],
      ],
    );
  }

  Widget _scrollable(Widget child) => LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(height: c.maxHeight, child: child),
        ),
      );
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Row(
        children: [
          SafeAssetImage(
            AppAssets.itsEmblem,
            width: 40,
            height: 40,
            fallback: const Icon(Icons.school_rounded,
                size: 34, color: AppColors.green700),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kuota Mata Kuliah Bersama', style: AppTextStyles.title),
                const SizedBox(height: 2),
                Text('Kelas lintas departemen • Data real-time',
                    style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r14),
        boxShadow: AppShadows.card,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppTextStyles.bodyLarge,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Nama mata kuliah atau kode kelas',
          hintStyle: AppTextStyles.body,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, v, _) => v.text.isEmpty
                ? const Icon(Icons.search_rounded,
                    size: 18, color: AppColors.green700)
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    icon: const Icon(Icons.close_rounded,
                        size: 18, color: AppColors.green700),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.kuota});

  final KuotaProvider kuota;

  static const _statusLabel = {
    'tersedia': 'Tersedia',
    'hampir_penuh': 'Hampir penuh',
    'penuh': 'Penuh',
  };

  @override
  Widget build(BuildContext context) {
    final lain = [
      if (kuota.sks != null) 1,
      if (kuota.waktu != null) 1,
      if (kuota.urutKuota) 1,
    ].length;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: kuota.kelompok ?? 'Semua Kelompok MK',
            active: kuota.kelompok != null,
            onTap: () => showOptionSheet<String>(
              context,
              title: 'Kelompok Mata Kuliah',
              options: {for (final k in kuota.daftarKelompok) k: k},
              selected: kuota.kelompok,
              allLabel: 'Semua Kelompok MK',
              onSelected: (v) => kuota.setFilters(
                kelompok: v,
                clearKelompok: v == null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: kuota.hari == null
                ? 'Semua hari'
                : kuota.hari![0].toUpperCase() + kuota.hari!.substring(1),
            active: kuota.hari != null,
            onTap: () => showOptionSheet<String>(
              context,
              title: 'Hari',
              options: {
                'senin': 'Senin',
                'selasa': 'Selasa',
                'rabu': 'Rabu',
                'kamis': 'Kamis',
                'jumat': 'Jumat',
                'sabtu': 'Sabtu',
              },
              selected: kuota.hari,
              allLabel: 'Semua hari',
              onSelected: (v) =>
                  kuota.setFilters(hari: v, clearHari: v == null),
            ),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: _statusLabel[kuota.statusKuota] ?? 'Semua status',
            active: kuota.statusKuota != null,
            onTap: () => showOptionSheet<String>(
              context,
              title: 'Status Kuota',
              options: _statusLabel,
              selected: kuota.statusKuota,
              allLabel: 'Semua status',
              onSelected: (v) =>
                  kuota.setFilters(statusKuota: v, clearStatus: v == null),
            ),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: lain == 0 ? 'Filter lain' : 'Filter lain ($lain)',
            active: lain > 0,
            icon: Icons.tune_rounded,
            onTap: () => context.push('/kuota/filter'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.primary : AppColors.tealTint,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon,
                    size: 14,
                    color: active ? Colors.white : AppColors.primary),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: AppTextStyles.captionBold.copyWith(
                  color: active ? Colors.white : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu "Rekomendasi untukmu" di bawah daftar kelas.
class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.kelas,
    required this.persen,
    required this.onTap,
  });

  final Kelas kelas;
  final int persen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.tealTint,
      borderRadius: BorderRadius.circular(AppRadius.r16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.r16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.r16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$persen%',
                        style: AppTextStyles.title
                            .copyWith(fontSize: 20, color: Colors.white)),
                    Text('COCOK',
                        style: AppTextStyles.micro
                            .copyWith(color: AppColors.summarySubtle)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('REKOMENDASI UNTUKMU',
                        style: AppTextStyles.micro.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        )),
                    const SizedBox(height: 4),
                    Text(kelas.judul, style: AppTextStyles.heading),
                    const SizedBox(height: 4),
                    Text(
                      '${kelas.hariLabel}, ${kelas.jamLabel} • ${kelas.sks} SKS • ${quotaStyle(kelas.status).label}',
                      style: AppTextStyles.micro,
                    ),
                    const SizedBox(height: 2),
                    Text('Tidak bentrok dan sesuai sisa SKS-mu.',
                        style: AppTextStyles.micro),
                    const SizedBox(height: 6),
                    Text('Lihat kelas →', style: AppTextStyles.captionBold),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
