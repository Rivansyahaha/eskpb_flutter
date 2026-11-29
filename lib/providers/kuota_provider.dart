import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kelas.dart';
import '../services/kelas_service.dart';
import '../services/profile_service.dart';
import '../services/service_utils.dart';
import 'user_scoped_provider.dart';

enum WaktuFilter { pagi, siang, sore }

/// Daftar kelas semester aktif, pencarian, filter, dan pembaruan realtime.
class KuotaProvider extends UserScopedProvider {
  KuotaProvider(this._service, this._profileService);

  final KelasService _service;
  final ProfileService _profileService;

  bool _loading = false;
  bool _loaded = false;
  String? _error;
  List<Kelas> _all = [];
  List<Kelas> _krs = [];
  int _batasSks = 24;

  // Filter
  String query = '';
  String? kelompok;
  String? hari;
  String? statusKuota; // tersedia | hampir_penuh | penuh
  int? sks;
  String? waktu; // pagi | siang | sore
  bool urutKuota = false;

  RealtimeChannel? _channel;
  Timer? _debounce;

  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;
  List<Kelas> get all => _all;

  List<String> get daftarKelompok =>
      (_all.map((k) => k.kelompok).whereType<String>().toSet().toList()..sort());
  List<int> get daftarSks => (_all.map((k) => k.sks).toSet().toList()..sort());

  int get jumlahFilterAktif => [
        kelompok,
        hari,
        statusKuota,
        sks,
        waktu,
        urutKuota ? true : null,
      ].where((v) => v != null).length;

  List<Kelas> get hasil {
    final q = query.trim().toLowerCase();
    final list = _all.where((k) {
      if (q.isNotEmpty &&
          !k.namaMk.toLowerCase().contains(q) &&
          !k.kode.toLowerCase().contains(q) &&
          !'${k.nomor}'.contains(q) &&
          !'kelas ${k.nomor}'.contains(q)) {
        return false;
      }
      if (kelompok != null && k.kelompok != kelompok) return false;
      if (hari != null && k.hari != hari) return false;
      if (statusKuota != null && k.statusKuota != statusKuota) return false;
      if (sks != null && k.sks != sks) return false;
      if (waktu != null && k.waktu != waktu) return false;
      return true;
    }).toList();
    if (urutKuota) {
      list.sort((a, b) {
        if (a.penuh != b.penuh) return a.penuh ? 1 : -1;
        return a.sisaKursi.compareTo(b.sisaKursi);
      });
    }
    return list;
  }

  /// Kelas yang paling cocok dengan jadwal dan sisa SKS pengguna (frame 02).
  /// Syarat: belum penuh, mata kuliah belum diambil, tidak bentrok dengan KRS,
  /// dan total SKS tidak melewati batas. Persen = 70 + 30 x (sisa kursi / kuota).
  ({Kelas kelas, int persen})? get rekomendasi {
    if (_all.isEmpty) return null;
    final sksNow = _krs.fold<int>(0, (s, k) => s + k.sks);
    final sudah = _krs.map((k) => k.mkId).toSet();
    ({Kelas kelas, int persen})? best;
    for (final k in _all) {
      if (k.penuh || sudah.contains(k.mkId)) continue;
      if (_krs.any(k.bentrokDengan)) continue;
      if (sksNow + k.sks > _batasSks) continue;
      final persen = (70 + 30 * (k.sisaKursi / k.kuota)).round().clamp(0, 99);
      if (best == null || persen > best.persen) {
        best = (kelas: k, persen: persen);
      }
    }
    return best;
  }

  Future<void> load({bool force = false}) async {
    if (_loading || (_loaded && !force)) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _service.fetchKelas();
      // Pelengkap untuk rekomendasi; kegagalannya tidak menggagalkan daftar.
      try {
        _krs = await _service.fetchMyKrs();
        _batasSks = (await _profileService.fetchMyProfile()).batasSks;
      } catch (_) {}
      _loaded = true;
      _startRealtime();
    } catch (e) {
      _error = e is StateError ? 'Belum ada semester aktif.' : friendlyError(e);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void setFilters({
    String? kelompok,
    String? hari,
    String? statusKuota,
    int? sks,
    String? waktu,
    bool? urutKuota,
    bool clearKelompok = false,
    bool clearHari = false,
    bool clearStatus = false,
    bool clearSks = false,
    bool clearWaktu = false,
  }) {
    if (kelompok != null || clearKelompok) this.kelompok = kelompok;
    if (hari != null || clearHari) this.hari = hari;
    if (statusKuota != null || clearStatus) this.statusKuota = statusKuota;
    if (sks != null || clearSks) this.sks = sks;
    if (waktu != null || clearWaktu) this.waktu = waktu;
    if (urutKuota != null) this.urutKuota = urutKuota;
    notifyListeners();
  }

  void resetFilters() {
    kelompok = hari = statusKuota = waktu = null;
    sks = null;
    urutKuota = false;
    notifyListeners();
  }

  void _startRealtime() {
    if (_channel != null) return;
    try {
      _channel = _service.listenKelasChanges(_onRemoteChange);
    } catch (_) {
      // Realtime opsional; daftar tetap bisa dimuat manual.
    }
  }

  void _onRemoteChange() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _refreshSilently);
  }

  Future<void> _refreshSilently() async {
    try {
      _all = await _service.fetchKelas();
      notifyListeners();
    } catch (_) {
      // Abaikan: data lama tetap ditampilkan.
    }
  }

  void _stopRealtime() {
    _debounce?.cancel();
    final ch = _channel;
    _channel = null;
    if (ch != null) {
      unawaited(_service.removeChannel(ch).catchError((_) => 'ok'));
    }
  }

  @override
  void resetState() {
    _stopRealtime();
    _loading = false;
    _loaded = false;
    _error = null;
    _all = [];
    _krs = [];
    query = '';
    kelompok = hari = statusKuota = waktu = null;
    sks = null;
    urutKuota = false;
  }

  @override
  void dispose() {
    _stopRealtime();
    super.dispose();
  }
}
