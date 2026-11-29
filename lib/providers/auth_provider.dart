import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';

/// State login: session aktif, loading, dan pesan error.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) : _session = _service.currentSession {
    _sub = _service.authChanges.listen((state) {
      _session = state.session;
      notifyListeners();
    });
  }

  final AuthService _service;
  late final StreamSubscription<AuthState> _sub;

  Session? _session;
  bool _loading = false;
  String? _error;

  bool get isLoggedIn => _session != null;
  bool get loading => _loading;
  String? get error => _error;
  String? get email => _session?.user.email;
  String? get userId => _session?.user.id;

  Future<bool> signIn(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.signIn(email: email, password: password);
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      await _service.signOut();
    } on AuthFailure catch (e) {
      _error = e.message;
      notifyListeners();
    }
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
