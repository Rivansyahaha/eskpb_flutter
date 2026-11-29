import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/account.dart';
import '../services/account_service.dart';
import '../services/service_utils.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/state_views.dart';
import '../widgets/sub_page_header.dart';

const _iconStyles = [
  (Icons.grid_view_rounded, AppColors.quotaIconTint, AppColors.info),
  (Icons.check_circle_outline_rounded, AppColors.validateIconTint, AppColors.success),
  (Icons.schedule_rounded, AppColors.quotaIconTint, AppColors.info),
  (Icons.warning_amber_rounded, AppColors.queueIconTint, AppColors.queueText),
];

/// 17 Bantuan e-SKPB: daftar topik dari tabel topik_bantuan + pencarian.
class BantuanScreen extends StatefulWidget {
  const BantuanScreen({super.key});

  @override
  State<BantuanScreen> createState() => _BantuanScreenState();
}

class _BantuanScreenState extends State<BantuanScreen> {
  List<TopikBantuan> _topik = [];
  String _query = '';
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
      final t = await context.read<AccountService>().fetchTopikBantuan();
      if (!mounted) return;
      setState(() => _topik = t);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = _topik
        .where((t) =>
            q.isEmpty ||
            t.judul.toLowerCase().contains(q) ||
            (t.deskripsi ?? '').toLowerCase().contains(q))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Bantuan e-SKPB',
            subtitle: 'Panduan layanan akademik',
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : _error != null
                    ? ErrorView(message: _error!, onRetry: _load)
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppRadius.r14),
                              border: Border.all(color: AppColors.green50),
                            ),
                            child: TextField(
                              onChanged: (v) => setState(() => _query = v),
                              style: AppTextStyles.bodyLarge,
                              decoration: InputDecoration(
                                hintText: 'Cari topik bantuan',
                                hintStyle: AppTextStyles.body,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                suffixIcon: const Icon(Icons.search_rounded,
                                    size: 18, color: AppColors.green700),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text('Topik populer', style: AppTextStyles.heading),
                          const SizedBox(height: 12),
                          if (list.isEmpty)
                            const EmptyView(
                              icon: Icons.search_off_rounded,
                              title: 'Topik tidak ditemukan',
                              message: 'Coba kata kunci lain.',
                            )
                          else
                            AppCard(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Column(
                                children: [
                                  for (var i = 0; i < list.length; i++)
                                    _TopicTile(
                                      topic: list[i],
                                      style: _iconStyles[i % _iconStyles.length],
                                      onTap: () => context.push(
                                        '/profil/bantuan/${list[i].id}',
                                        extra: list[i],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 16),
                          const _ContactCard(),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    required this.topic,
    required this.style,
    required this.onTap,
  });

  final TopikBantuan topic;
  final (IconData, Color, Color) style;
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
                color: style.$2,
                borderRadius: BorderRadius.circular(AppRadius.r12),
              ),
              child: Icon(style.$1, size: 20, color: style.$3),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(topic.judul, style: AppTextStyles.bodyBold),
                  if (topic.deskripsi != null) ...[
                    const SizedBox(height: 2),
                    Text(topic.deskripsi!, style: AppTextStyles.micro),
                  ],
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

class _ContactCard extends StatelessWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.green700,
        borderRadius: BorderRadius.circular(AppRadius.r16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Masih membutuhkan bantuan?',
              style: AppTextStyles.bodyBold.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text('Hubungi petugas akademik pada jam layanan.',
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.summarySubtle)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.r12),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.r12),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Hubungi petugas akademik departemenmu pada jam layanan.',
                    ),
                  ),
                ),
                child: Center(
                  child: Text('Hubungi Petugas',
                      style: AppTextStyles.label
                          .copyWith(color: AppColors.primary)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 43/44 Detail topik bantuan.
class BantuanDetailScreen extends StatelessWidget {
  const BantuanDetailScreen({super.key, required this.topic});

  final TopikBantuan topic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SubPageHeader(title: topic.judul, subtitle: topic.deskripsi),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  child: Text(
                    (topic.isi ?? '').trim().isEmpty
                        ? 'Panduan untuk topik ini belum tersedia. Hubungi petugas akademik bila membutuhkan bantuan.'
                        : topic.isi!,
                    style: AppTextStyles.bodyLarge.copyWith(height: 1.5),
                  ),
                ),
                const SizedBox(height: 16),
                const _ContactCard(),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Kembali ke Bantuan'),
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
