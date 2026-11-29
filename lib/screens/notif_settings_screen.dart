import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/account.dart';
import '../services/account_service.dart';
import '../services/service_utils.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/hero_banner.dart';
import '../widgets/state_views.dart';
import '../widgets/sub_page_header.dart';

/// 16 Pengaturan Notifikasi -> 42 Tersimpan.
class NotifSettingsScreen extends StatefulWidget {
  const NotifSettingsScreen({super.key});

  @override
  State<NotifSettingsScreen> createState() => _NotifSettingsScreenState();
}

class _NotifSettingsScreenState extends State<NotifSettingsScreen> {
  bool _giliran = true;
  bool _estimasi = true;
  bool _ringkasan = false;
  bool _suara = true;
  bool _loading = true;
  bool _saving = false;
  bool _saved = false;
  String? _error;
  String? _saveError;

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
      final s = await context.read<AccountService>().fetchPengaturan();
      if (!mounted) return;
      setState(() {
        _giliran = s.giliranDekat;
        _estimasi = s.perubahanEstimasi;
        _ringkasan = s.ringkasanMingguan;
        _suara = s.suara;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final service = context.read<AccountService>();
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await service.savePengaturan(NotifSettings(
        giliranDekat: _giliran,
        perubahanEstimasi: _estimasi,
        ringkasanMingguan: _ringkasan,
        suara: _suara,
      ));
      if (!mounted) return;
      setState(() => _saved = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saveError = friendlyError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SubPageHeader(
            title: _saved ? 'Pengaturan Tersimpan' : 'Pengaturan Notifikasi',
            subtitle: _saved ? 'Notifikasi antrean' : 'Atur pengingat layanan',
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : _error != null
                    ? ErrorView(message: _error!, onRetry: _load)
                    : _saved
                        ? ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              const HeroBanner(
                                tone: HeroTone.success,
                                title: 'Pengaturan berhasil disimpan',
                                subtitle:
                                    'Preferensi notifikasi antrean sudah diperbarui.',
                              ),
                              const SizedBox(height: 16),
                              AppButton(
                                label: 'Kembali ke Profil',
                                onPressed: () => context.go('/profil'),
                              ),
                            ],
                          )
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              Text('Notifikasi antrean',
                                  style:
                                      AppTextStyles.title.copyWith(fontSize: 22)),
                              const SizedBox(height: 8),
                              Text('Pilih informasi yang ingin kamu terima.',
                                  style: AppTextStyles.body),
                              const SizedBox(height: 14),
                              AppCard(
                                child: Column(
                                  children: [
                                    _Toggle(
                                      title: 'Giliran semakin dekat',
                                      subtitle: 'Pengingat 5 menit sebelum giliran',
                                      value: _giliran,
                                      onChanged: (v) =>
                                          setState(() => _giliran = v),
                                    ),
                                    _Toggle(
                                      title: 'Perubahan estimasi waktu',
                                      subtitle: 'Saat estimasi antrean berubah',
                                      value: _estimasi,
                                      onChanged: (v) =>
                                          setState(() => _estimasi = v),
                                    ),
                                    _Toggle(
                                      title: 'Ringkasan riwayat',
                                      subtitle: 'Ringkasan aktivitas mingguan',
                                      value: _ringkasan,
                                      onChanged: (v) =>
                                          setState(() => _ringkasan = v),
                                    ),
                                    _Toggle(
                                      title: 'Suara notifikasi',
                                      subtitle: 'Bunyikan suara saat giliran tiba',
                                      value: _suara,
                                      last: true,
                                      onChanged: (v) =>
                                          setState(() => _suara = v),
                                    ),
                                  ],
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
                                label: 'Simpan Pengaturan',
                                loading: _saving,
                                onPressed: _save,
                              ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.last = false,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyBold),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.micro),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
            activeThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
