import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../routes/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/safe_asset_image.dart';

/// Splash 4 tahap (Figma 00): 1 Symbol -> 2 Reveal -> 3 Brand -> 4 Ready.
/// Setelah selesai menuju Beranda; router mengalihkan ke Login bila belum
/// ada session.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _stepDuration = Duration(milliseconds: 650);
  int _stage = 0; // 0..3
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_stepDuration, (t) {
      if (!mounted) return t.cancel();
      if (_stage < 3) {
        setState(() => _stage++);
      } else {
        t.cancel();
        Timer(const Duration(milliseconds: 600), () {
          if (mounted) context.go(AppRoutes.home);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _stage == 3;
    final dark = !ready;
    final fg = dark ? Colors.white : AppColors.green700;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        color: ready ? const Color(0xFFE8F6F4) : AppColors.green700,
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: _stage == 0 ? 0.85 : 1,
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutBack,
                  child: SafeAssetImage(
                    AppAssets.logo,
                    width: 220,
                    fallback: _FallbackBrand(color: fg, showName: _stage >= 1),
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedOpacity(
                  opacity: _stage >= 1 ? 1 : 0,
                  duration: const Duration(milliseconds: 400),
                  child: Text(
                    _stage == 1
                        ? 'Mata Kuliah Bersama ITS'
                        : ready
                            ? 'Data kelas dan kuota terbaru telah tersinkron.'
                            : 'Akses kelas lintas departemen dalam satu layanan.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: ready
                          ? AppColors.textMuted
                          : const Color(0xFFB8E0E5),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (_stage >= 1 && !ready)
                  SizedBox(
                    width: 190,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: _stage == 1 ? 0.4 : 1),
                        duration: _stepDuration,
                        builder: (context, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 3,
                          backgroundColor: Colors.white24,
                          color: const Color(0xFFE0B341),
                        ),
                      ),
                    ),
                  ),
                if (ready)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(99),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A002E38),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_rounded,
                            size: 14, color: AppColors.green700),
                        const SizedBox(width: 8),
                        Text('Layanan siap digunakan',
                            style: AppTextStyles.captionBold
                                .copyWith(color: AppColors.green700)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cadangan kalau berkas logo belum ada: ikon + nama aplikasi.
class _FallbackBrand extends StatelessWidget {
  const _FallbackBrand({required this.color, required this.showName});

  final Color color;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.school_rounded, size: 64, color: color),
        AnimatedSize(
          duration: const Duration(milliseconds: 350),
          child: showName
              ? Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text('e-skpb',
                      style: AppTextStyles.headline
                          .copyWith(fontSize: 34, color: color)),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
