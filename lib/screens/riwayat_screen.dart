import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/account.dart';
import '../services/account_service.dart';
import '../services/kelas_service.dart';
import '../services/service_utils.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../utils/format.dart';
import '../widgets/app_card.dart';
import '../widgets/state_views.dart';
import '../widgets/status_pill.dart';
import '../widgets/sub_page_header.dart';

enum _Filter { semua, berhasil, dibatalkan, gagal }

/// 15 Riwayat Layanan (+ 39 selesai, 40 gagal sebagai status).
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  List<RiwayatItem> _items = [];
  _Filter _filter = _Filter.semua;
  String? _error;
  String _semester = '';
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
      final account = context.read<AccountService>();
      final kelas = context.read<KelasService>();
      final items = await account.fetchRiwayat();
      var semester = '';
      try {
        semester = 'Semester ${(await kelas.activeSemester()).nama.split(' ').first}';
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _items = items;
        _semester = semester;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<RiwayatItem> get _filtered => switch (_filter) {
        _Filter.semua => _items,
        _Filter.berhasil =>
          _items.where((i) => i.kategori == RiwayatKategori.berhasil).toList(),
        _Filter.dibatalkan =>
          _items.where((i) => i.kategori == RiwayatKategori.dibatalkan).toList(),
        _Filter.gagal =>
          _items.where((i) => i.kategori == RiwayatKategori.gagal).toList(),
      };

  String get _judul => switch (_filter) {
        _Filter.semua => 'Aktivitas terbaru',
        _Filter.berhasil => 'Riwayat selesai',
        _Filter.dibatalkan => 'Riwayat dibatalkan',
        _Filter.gagal => 'Riwayat gagal',
      };

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    final berhasil =
        _items.where((i) => i.kategori == RiwayatKategori.berhasil).length;
    final batal =
        _items.where((i) => i.kategori == RiwayatKategori.dibatalkan).length;
    final gagal =
        _items.where((i) => i.kategori == RiwayatKategori.gagal).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Riwayat Layanan',
            subtitle: 'Riwayat Mata Kuliah Bersama',
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : _error != null
                    ? ErrorView(message: _error!, onRetry: _load)
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          children: [
                            Text(_judul,
                                style:
                                    AppTextStyles.title.copyWith(fontSize: 22)),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              children: [
                                _Chip('Semua', _filter == _Filter.semua,
                                    () => setState(() => _filter = _Filter.semua)),
                                _Chip('Berhasil', _filter == _Filter.berhasil,
                                    () => setState(() => _filter = _Filter.berhasil)),
                                _Chip(
                                    'Dibatalkan',
                                    _filter == _Filter.dibatalkan,
                                    () => setState(
                                        () => _filter = _Filter.dibatalkan)),
                                _Chip('Gagal', _filter == _Filter.gagal,
                                    () => setState(() => _filter = _Filter.gagal)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (list.isEmpty)
                              const Padding(
                                padding: EdgeInsets.only(top: 16),
                                child: EmptyView(
                                  icon: Icons.history_rounded,
                                  title: 'Belum ada riwayat',
                                  message:
                                      'Aktivitas validasi dan antreanmu akan muncul di sini.',
                                ),
                              )
                            else
                              for (final i in list) ...[
                                _ItemCard(item: i),
                                const SizedBox(height: 10),
                              ],
                            const SizedBox(height: 6),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('RINGKASAN AKTIVITAS',
                                      style: AppTextStyles.caption.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      )),
                                  const SizedBox(height: 6),
                                  Text(_semester.isEmpty ? 'Semester ini' : _semester,
                                      style: AppTextStyles.title
                                          .copyWith(fontSize: 18)),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      _Stat('${_items.length}', 'Layanan',
                                          AppColors.quotaIconTint, AppColors.info),
                                      const SizedBox(width: 10),
                                      _Stat('$berhasil', 'Berhasil',
                                          AppColors.validateIconTint,
                                          AppColors.success),
                                      const SizedBox(width: 10),
                                      _filter == _Filter.gagal
                                          ? _Stat('$gagal', 'Gagal',
                                              const Color(0xFFFBE4E4),
                                              AppColors.danger)
                                          : _Stat('$batal', 'Dibatalkan',
                                              const Color(0xFFFBE4E4),
                                              AppColors.danger),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.active, this.onTap);

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.primary : AppColors.tealTint,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: AppTextStyles.captionBold
                .copyWith(color: active ? Colors.white : AppColors.primary),
          ),
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item});

  final RiwayatItem item;

  @override
  Widget build(BuildContext context) {
    final (String label, Color fg, Color bg, IconData icon) =
        switch (item.kategori) {
      RiwayatKategori.berhasil => (
          'Berhasil',
          AppColors.success,
          AppColors.validateIconTint,
          Icons.check_circle_outline_rounded,
        ),
      RiwayatKategori.berjalan => (
          'Sedang berjalan',
          AppColors.queueText,
          AppColors.queueTint,
          Icons.hourglass_top_rounded,
        ),
      RiwayatKategori.dibatalkan => (
          'Dibatalkan',
          AppColors.danger,
          const Color(0xFFFBE4E4),
          Icons.cancel_outlined,
        ),
      RiwayatKategori.gagal => (
          'Gagal',
          AppColors.danger,
          const Color(0xFFFBE4E4),
          Icons.error_outline_rounded,
        ),
    };
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatTanggal(item.createdAt), style: AppTextStyles.micro),
                const SizedBox(height: 6),
                Text(item.judul, style: AppTextStyles.bodyBold),
                const SizedBox(height: 2),
                Text(item.subjudul, style: AppTextStyles.micro),
                const SizedBox(height: 8),
                InfoPill(text: label, background: bg, foreground: fg),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadius.r12),
            ),
            child: Icon(icon, size: 20, color: fg),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, this.bg, this.fg);

  final String value;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.r12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: AppTextStyles.title.copyWith(fontSize: 20, color: fg)),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.micro.copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}
