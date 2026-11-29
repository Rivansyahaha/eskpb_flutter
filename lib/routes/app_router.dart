import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../models/account.dart';
import '../screens/alternatif_screen.dart';
import '../screens/bantuan_screen.dart';
import '../screens/batalkan_antrean_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/filter_screen.dart';
import '../screens/giliran_screen.dart';
import '../screens/info_loket_screen.dart';
import '../screens/notif_settings_screen.dart';
import '../screens/riwayat_screen.dart';
import '../screens/ubah_pengajuan_screen.dart';
import '../screens/home_screen.dart';
import '../screens/kelas_detail_screen.dart';
import '../screens/konfirmasi_antrean_screen.dart';
import '../screens/validasi_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/profile_screen.dart';
import '../screens/quota_screen.dart';
import '../screens/queue_screen.dart';
import '../screens/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const home = '/beranda';
  static const quota = '/kuota';
  static const queue = '/antrean';
  static const profile = '/profil';
}

/// Router aplikasi. Belum login -> Login; sudah login -> tidak bisa ke Login.
GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final atSplash = loc == AppRoutes.splash;
      final atLogin = loc == AppRoutes.login;

      if (!auth.isLoggedIn) {
        // Splash tetap tampil sebentar, lalu ia sendiri menuju Beranda -> Login.
        return (atSplash || atLogin) ? null : AppRoutes.login;
      }
      return atLogin ? AppRoutes.home : null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.quota,
              builder: (context, state) => const QuotaScreen(),
              routes: [
                GoRoute(
                  path: 'filter',
                  builder: (context, state) => const FilterScreen(),
                ),
                GoRoute(
                  path: ':id',
                  builder: (context, state) => KelasDetailScreen(
                    kelasId: int.parse(state.pathParameters['id']!),
                  ),
                  routes: [
                    GoRoute(
                      path: 'validasi',
                      builder: (context, state) => ValidasiScreen(
                        kelasId: int.parse(state.pathParameters['id']!),
                      ),
                    ),
                    GoRoute(
                      path: 'alternatif',
                      builder: (context, state) => AlternatifScreen(
                        kelasId: int.parse(state.pathParameters['id']!),
                      ),
                    ),
                    GoRoute(
                      path: 'konfirmasi',
                      builder: (context, state) => KonfirmasiAntreanScreen(
                        kelasId: int.parse(state.pathParameters['id']!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.queue,
              builder: (context, state) => const QueueScreen(),
              routes: [
                GoRoute(
                  path: 'batal',
                  builder: (context, state) => const BatalkanAntreanScreen(),
                ),
                GoRoute(
                  path: 'dibatalkan',
                  redirect: (context, state) =>
                      state.extra is CancelResult ? null : AppRoutes.queue,
                  builder: (context, state) => AntreanDibatalkanScreen(
                    result: state.extra as CancelResult,
                  ),
                ),
                GoRoute(
                  path: 'loket',
                  builder: (context, state) => const InfoLoketScreen(),
                ),
                GoRoute(
                  path: 'giliran',
                  builder: (context, state) => const GiliranScreen(),
                ),
                GoRoute(
                  path: 'ubah',
                  builder: (context, state) => const UbahPengajuanScreen(),
                  routes: [
                    GoRoute(
                      path: 'konfirmasi',
                      redirect: (context, state) => state.extra is UbahArgs
                          ? null
                          : '${AppRoutes.queue}/ubah',
                      builder: (context, state) => KonfirmasiPerubahanScreen(
                        args: state.extra as UbahArgs,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => const EditProfileScreen(),
                ),
                GoRoute(
                  path: 'notifikasi',
                  builder: (context, state) => const NotifSettingsScreen(),
                ),
                GoRoute(
                  path: 'riwayat',
                  builder: (context, state) => const RiwayatScreen(),
                ),
                GoRoute(
                  path: 'bantuan',
                  builder: (context, state) => const BantuanScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      redirect: (context, state) => state.extra is TopikBantuan
                          ? null
                          : '${AppRoutes.profile}/bantuan',
                      builder: (context, state) => BantuanDetailScreen(
                        topic: state.extra as TopikBantuan,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
}
