import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/kuota_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';
import 'filter_sheet.dart';

/// 08 Filter Kelas ("Atur preferensi").
class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late final KuotaProvider _kuota = context.read<KuotaProvider>();
  late String? _kelompok = _kuota.kelompok;
  late String? _hari = _kuota.hari;
  late String? _status = _kuota.statusKuota;
  late int? _sks = _kuota.sks;
  late String? _waktu = _kuota.waktu;
  late bool _urut = _kuota.urutKuota;

  static const _statusLabel = {
    'tersedia': 'Tersedia',
    'hampir_penuh': 'Hampir penuh',
    'penuh': 'Penuh',
  };
  static const _hariLabel = {
    'senin': 'Senin',
    'selasa': 'Selasa',
    'rabu': 'Rabu',
    'kamis': 'Kamis',
    'jumat': 'Jumat',
    'sabtu': 'Sabtu',
  };

  void _apply() {
    _kuota.setFilters(
      kelompok: _kelompok,
      clearKelompok: _kelompok == null,
      hari: _hari,
      clearHari: _hari == null,
      statusKuota: _status,
      clearStatus: _status == null,
      sks: _sks,
      clearSks: _sks == null,
      waktu: _waktu,
      clearWaktu: _waktu == null,
      urutKuota: _urut,
    );
    context.pop();
  }

  void _reset() => setState(() {
        _kelompok = _hari = _status = _waktu = null;
        _sks = null;
        _urut = false;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _Header(onBack: () => context.pop()),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Atur preferensi',
                    style: AppTextStyles.title.copyWith(fontSize: 22)),
                const SizedBox(height: 8),
                Text(
                  'Cari kelas Mata Kuliah Bersama yang tersedia untuk seluruh departemen.',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 14),
                _DropdownField(
                  label: 'Kelompok Mata Kuliah Bersama',
                  value: _kelompok ?? 'Semua Kelompok MK',
                  onTap: () => showOptionSheet<String>(
                    context,
                    title: 'Kelompok Mata Kuliah',
                    options: {for (final k in _kuota.daftarKelompok) k: k},
                    selected: _kelompok,
                    allLabel: 'Semua Kelompok MK',
                    onSelected: (v) => setState(() => _kelompok = v),
                  ),
                ),
                _DropdownField(
                  label: 'Hari kuliah',
                  value: _hariLabel[_hari] ?? 'Semua hari',
                  onTap: () => showOptionSheet<String>(
                    context,
                    title: 'Hari kuliah',
                    options: _hariLabel,
                    selected: _hari,
                    allLabel: 'Semua hari',
                    onSelected: (v) => setState(() => _hari = v),
                  ),
                ),
                _DropdownField(
                  label: 'Status kuota',
                  value: _statusLabel[_status] ?? 'Semua status',
                  onTap: () => showOptionSheet<String>(
                    context,
                    title: 'Status kuota',
                    options: _statusLabel,
                    selected: _status,
                    allLabel: 'Semua status',
                    onSelected: (v) => setState(() => _status = v),
                  ),
                ),
                _DropdownField(
                  label: 'Jumlah SKS',
                  value: _sks == null ? 'Semua SKS' : '$_sks SKS',
                  onTap: () => showOptionSheet<int>(
                    context,
                    title: 'Jumlah SKS',
                    options: {for (final s in _kuota.daftarSks) s: '$s SKS'},
                    selected: _sks,
                    allLabel: 'Semua SKS',
                    onSelected: (v) => setState(() => _sks = v),
                  ),
                ),
                Text('Waktu perkuliahan',
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textStrong,
                    )),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final w in const {
                      'pagi': 'Pagi',
                      'siang': 'Siang',
                      'sore': 'Sore',
                    }.entries)
                      _Choice(
                        label: w.value,
                        selected: _waktu == w.key,
                        onTap: () => setState(
                          () => _waktu = _waktu == w.key ? null : w.key,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                  title: Text('Urutkan berdasarkan kuota terkecil',
                      style: AppTextStyles.bodyLarge),
                  value: _urut,
                  onChanged: (v) => setState(() => _urut = v),
                ),
                const SizedBox(height: 12),
                AppButton(label: 'Terapkan Filter', onPressed: _apply),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Atur Ulang',
                  type: AppButtonType.secondary,
                  onPressed: _reset,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 12,
        16,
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
          Material(
            color: AppColors.tealTint,
            borderRadius: BorderRadius.circular(AppRadius.r12),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.r12),
              onTap: onBack,
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Filter Kelas', style: AppTextStyles.title),
                const SizedBox(height: 2),
                Text('Persempit hasil pencarian', style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textStrong,
              )),
          const SizedBox(height: 6),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.r14),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.r14),
              onTap: onTap,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.r14),
                  border: Border.all(color: AppColors.green50),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(value, style: AppTextStyles.bodyLarge)),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.tealTint,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            label,
            style: AppTextStyles.captionBold
                .copyWith(color: selected ? Colors.white : AppColors.primary),
          ),
        ),
      ),
    );
  }
}
