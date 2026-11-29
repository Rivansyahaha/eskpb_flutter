import 'package:flutter/material.dart';

import '../providers/kuota_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';

/// Bottom sheet pilihan tunggal (kelompok MK, hari, status kuota).
/// [onSelected] dipanggil dengan null kalau memilih "semua".
Future<void> showOptionSheet<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required T? selected,
  required String allLabel,
  required ValueChanged<T?> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r20)),
    ),
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(title, style: AppTextStyles.title),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  _OptionTile(
                    label: allLabel,
                    selected: selected == null,
                    onTap: () {
                      onSelected(null);
                      Navigator.pop(ctx);
                    },
                  ),
                  for (final e in options.entries)
                    _OptionTile(
                      label: e.value,
                      selected: selected == e.key,
                      onTap: () {
                        onSelected(e.key);
                        Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(
        label,
        style: AppTextStyles.bodyLarge.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          color: selected ? AppColors.primary : AppColors.textStrong,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: AppColors.primary)
          : null,
    );
  }
}

/// Sheet "Filter Kelas": jumlah SKS, waktu, dan urutan kuota.
Future<void> showMoreFilterSheet(BuildContext context, KuotaProvider kuota) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r20)),
    ),
    builder: (ctx) => _MoreFilterSheet(kuota: kuota),
  );
}

class _MoreFilterSheet extends StatefulWidget {
  const _MoreFilterSheet({required this.kuota});

  final KuotaProvider kuota;

  @override
  State<_MoreFilterSheet> createState() => _MoreFilterSheetState();
}

class _MoreFilterSheetState extends State<_MoreFilterSheet> {
  late int? _sks = widget.kuota.sks;
  late String? _waktu = widget.kuota.waktu;
  late bool _urut = widget.kuota.urutKuota;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter Kelas', style: AppTextStyles.title),
            const SizedBox(height: 16),
            Text('Jumlah SKS', style: AppTextStyles.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Choice(
                  label: 'Semua',
                  selected: _sks == null,
                  onTap: () => setState(() => _sks = null),
                ),
                for (final s in widget.kuota.daftarSks)
                  _Choice(
                    label: '$s SKS',
                    selected: _sks == s,
                    onTap: () => setState(() => _sks = s),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Waktu', style: AppTextStyles.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Choice(
                  label: 'Semua',
                  selected: _waktu == null,
                  onTap: () => setState(() => _waktu = null),
                ),
                for (final w in const {
                  'pagi': 'Pagi (sebelum 11.00)',
                  'siang': 'Siang (11.00–15.00)',
                  'sore': 'Sore (setelah 15.00)',
                }.entries)
                  _Choice(
                    label: w.value,
                    selected: _waktu == w.key,
                    onTap: () => setState(() => _waktu = w.key),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primary,
              title: Text('Urutkan berdasarkan kuota terkecil',
                  style: AppTextStyles.bodyLarge),
              value: _urut,
              onChanged: (v) => setState(() => _urut = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Atur Ulang',
                    type: AppButtonType.secondary,
                    onPressed: () {
                      widget.kuota.resetFilters();
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Terapkan',
                    onPressed: () {
                      widget.kuota.setFilters(
                        sks: _sks,
                        clearSks: _sks == null,
                        waktu: _waktu,
                        clearWaktu: _waktu == null,
                        urutKuota: _urut,
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: AppTextStyles.captionBold.copyWith(
              color: selected ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
