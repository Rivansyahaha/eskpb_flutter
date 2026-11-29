import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/auth_provider.dart';
import 'providers/home_provider.dart';
import 'providers/kuota_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/queue_provider.dart';
import 'services/account_service.dart';
import 'services/kelas_service.dart';
import 'services/profile_service.dart';
import 'services/queue_service.dart';
import 'services/validasi_service.dart';
import 'routes/app_router.dart';
import 'services/auth_service.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://gzspkqrwdzuupxingijg.supabase.co',
    publishableKey: 'sb_publishable_yFtA-I8tZwVaAZ6flrmuEQ_piuvN_JL',
  );

  runApp(EskpbApp(authService: AuthService()));
}

final supabase = Supabase.instance.client;

class EskpbApp extends StatefulWidget {
  const EskpbApp({super.key, required this.authService});

  final AuthService authService;

  @override
  State<EskpbApp> createState() => _EskpbAppState();
}

class _EskpbAppState extends State<EskpbApp> {
  late final AuthProvider _auth = AuthProvider(widget.authService);
  late final _router = createRouter(_auth);
  final _kelasService = KelasService();
  final _profileService = ProfileService();
  final _queueService = QueueService();
  final _validasiService = ValidasiService();
  final _accountService = AccountService();

  @override
  void dispose() {
    _auth.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        Provider.value(value: _kelasService),
        Provider.value(value: _profileService),
        Provider.value(value: _queueService),
        Provider.value(value: _validasiService),
        Provider.value(value: _accountService),
        ChangeNotifierProxyProvider<AuthProvider, HomeProvider>(
          create: (_) => HomeProvider(_profileService, _kelasService),
          update: (_, auth, prev) => prev!..bindUser(auth.userId),
        ),
        ChangeNotifierProxyProvider<AuthProvider, KuotaProvider>(
          create: (_) => KuotaProvider(_kelasService, _profileService),
          update: (_, auth, prev) => prev!..bindUser(auth.userId),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
          create: (_) => ProfileProvider(_profileService, _kelasService),
          update: (_, auth, prev) => prev!..bindUser(auth.userId),
        ),
        ChangeNotifierProxyProvider<AuthProvider, QueueProvider>(
          create: (_) => QueueProvider(_queueService),
          update: (_, auth, prev) => prev!..bindUser(auth.userId),
        ),
      ],
      child: MaterialApp.router(
        title: 'e-SKPB',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
        // Di web/desktop, tampilkan selebar layar HP di tengah (desain 440 px).
        builder: (context, child) => ColoredBox(
          color: AppColors.background,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ClipRect(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
