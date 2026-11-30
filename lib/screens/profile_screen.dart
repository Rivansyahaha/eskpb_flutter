import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../utils/format.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/state_views.dart';

/// 07 Profil.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfileProvider>().load();
    });
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari e-SKPB?'),
        content: const Text('Kamu perlu masuk lagi untuk memakai layanan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) await context.read<AuthProvider>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final p = provider.profile;

    Widget body;
    if (p == null && provider.loading) {
      body = const LoadingView();
    } else if (p == null) {
      body = ErrorView(
        message: provider.error ?? 'Data belum tersedia.',
        onRetry: () => provider.load(force: true),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () => provider.load(force: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            _Header(
              nama: p.nama.isEmpty ? p.email.split('@').first : p.nama,
              prodi: p.programStudi,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Transform.translate(
                offset: const Offset(0, -16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      child: Column(
                        children: [
                          _InfoRow('NRP', p.nrp ?? '-'),
                          _InfoRow('Email ITS', p.email),
                          _InfoRow('Status Akademik', provider.statusLine),
                          _InfoRow('Program Studi', p.programStudi ?? '-',
                              last: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Pengaturan akun', style: AppTextStyles.heading),
                    const SizedBox(height: 12),
                    AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          _MenuTile(
                            icon: Icons.edit_outlined,
                            tint: AppColors.quotaIconTint,
                            color: AppColors.info,
                            title: 'Edit profil',
                            subtitle: 'Perbarui informasi akun',
                            onTap: () => context.push('/profil/edit'),
                          ),
                          _MenuTile(
                            icon: Icons.notifications_none_rounded,
                            tint: AppColors.queueIconTint,
                            color: AppColors.queueText,
                            title: 'Notifikasi',
                            subtitle: 'Atur pengingat antrean',
                            onTap: () => context.push('/profil/notifikasi'),
                          ),
                          _MenuTile(
                            icon: Icons.history_rounded,
                            tint: AppColors.validateIconTint,
                            color: AppColors.success,
                            title: 'Riwayat layanan',
                            subtitle: 'Lihat aktivitas sebelumnya',
                            onTap: () => context.push('/profil/riwayat'),
                          ),
                          _MenuTile(
                            icon: Icons.help_outline_rounded,
                            tint: AppColors.validateIconTint,
                            color: AppColors.success,
                            title: 'Bantuan',
                            subtitle: 'Pusat bantuan e-SKPB',
                            onTap: () => context.push('/profil/bantuan'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Keluar',
                      type: AppButtonType.secondary,
                      onPressed: _logout,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(backgroundColor: AppColors.background, body: body);
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.nama, required this.prodi});

  final String nama;
  final String? prodi;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/login_header.jpg', fit: BoxFit.cover),
          const ColoredBox(color: Color(0xB8002E3B)),
          SafeArea(
            bottom: false,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'PROFIL MAHASISWA',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.summaryLabel,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    inisial(nama),
                    style: AppTextStyles.title
                        .copyWith(fontSize: 22, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 10),
                Text(nama, style: AppTextStyles.headline.copyWith(fontSize: 20)),
                const SizedBox(height: 4),
                Text(
                  prodi == null ? 'Mahasiswa ITS' : 'Mahasiswa $prodi',
                  style: AppTextStyles.body.copyWith(color: AppColors.summarySubtle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right, style: AppTextStyles.bodyBold),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.tint,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(AppRadius.r12),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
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
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
