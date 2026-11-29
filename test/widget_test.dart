import 'dart:async';

import 'package:eskpb/main.dart';
import 'package:flutter/material.dart';
import 'package:eskpb/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Auth palsu supaya test tidak butuh Supabase.
class FakeAuthService implements AuthService {
  FakeAuthService({this.failWith});

  final String? failWith;
  Session? _session;
  final _controller = StreamController<AuthState>.broadcast();

  @override
  Session? get currentSession => _session;

  @override
  User? get currentUser => _session?.user;

  @override
  Stream<AuthState> get authChanges => _controller.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (failWith != null) throw AuthFailure(failWith!);
    _session = Session(
      accessToken: 'x',
      tokenType: 'bearer',
      user: User(
        id: 'u1',
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
        email: email,
      ),
    );
    _controller.add(AuthState(AuthChangeEvent.signedIn, _session));
  }

  @override
  Future<void> signOut() async {
    _session = null;
    _controller.add(AuthState(AuthChangeEvent.signedOut, null));
  }
}

void useMobileScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(440, 956);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('Belum login: splash lalu Login, error ramah saat gagal',
      (tester) async {
    useMobileScreen(tester);
    await tester.pumpWidget(EskpbApp(
      authService: FakeAuthService(failWith: 'Email atau password salah.'),
    ));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke e-SKPB'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'a@student.its.ac.id');
    await tester.enterText(find.byType(TextField).at(1), 'salah');
    await tester.tap(find.text('Masuk ke e-SKPB'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);
  });

  testWidgets('Login berhasil ke Beranda, pindah tab, lalu keluar',
      (tester) async {
    useMobileScreen(tester);
    final auth = FakeAuthService();
    await tester.pumpWidget(EskpbApp(authService: auth));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'a@student.its.ac.id');
    await tester.enterText(find.byType(TextField).at(1), 'benar');
    await tester.tap(find.text('Masuk ke e-SKPB'));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsWidgets);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Beranda'), findsWidgets);

    // Keluar (data profil butuh Supabase asli, jadi logout dipicu lewat service).
    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke e-SKPB'), findsOneWidget);
  });
}
