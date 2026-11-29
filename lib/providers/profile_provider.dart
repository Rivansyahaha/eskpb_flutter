import '../models/account.dart';
import '../models/profile.dart';
import '../services/kelas_service.dart';
import '../services/profile_service.dart';
import '../services/service_utils.dart';
import 'user_scoped_provider.dart';

/// Profil mahasiswa (layar Profil dan Edit Profil).
class ProfileProvider extends UserScopedProvider {
  ProfileProvider(this._service, this._kelasService);

  final ProfileService _service;
  final KelasService _kelasService;

  bool _loading = false;
  bool _loaded = false;
  String? _error;
  Profile? _profile;
  String _semester = '';
  List<ProgramStudi> _programStudi = [];

  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;
  Profile? get profile => _profile;
  List<ProgramStudi> get programStudi => _programStudi;

  /// "Aktif — Semester Genap"
  String get statusLine {
    final p = _profile;
    if (p == null) return '';
    final jenis = _semester.split(' ').first;
    return jenis.isEmpty ? p.statusAkademik : '${p.statusAkademik} — Semester $jenis';
  }

  Future<void> load({bool force = false}) async {
    if (_loading || (_loaded && !force)) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _profile = await _service.fetchMyProfile();
      // Pelengkap tampilan; kegagalannya tidak menggagalkan layar.
      try {
        _programStudi = await _service.fetchProgramStudi();
        _semester = (await _kelasService.activeSemester()).nama;
      } catch (_) {}
      _loaded = true;
    } catch (e) {
      _error = friendlyError(e);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Simpan nama, no_telp, dan program studi. Melempar error ramah.
  Future<void> save({
    required String nama,
    required String? noTelp,
    required int? programStudiId,
  }) async {
    try {
      await _service.updateProfile(
        nama: nama,
        noTelp: noTelp,
        programStudiId: programStudiId,
      );
    } catch (e) {
      throw Exception(friendlyError(e));
    }
    await load(force: true);
  }

  @override
  void resetState() {
    _loading = false;
    _loaded = false;
    _error = null;
    _profile = null;
    _semester = '';
    _programStudi = [];
  }
}
