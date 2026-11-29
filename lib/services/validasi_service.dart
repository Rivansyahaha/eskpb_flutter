import '../models/validasi.dart';
import 'service_utils.dart';

class ValidasiService {
  Future<ValidasiResult> validasi(int kelasId, {int? abaikanKelasId}) async {
    final row = await db.rpc('validasi_kelas', params: {
      'p_kelas_id': kelasId,
      'p_abaikan_kelas_id': ?abaikanKelasId,
    });
    return ValidasiResult.fromJson(Map<String, dynamic>.from(row as Map));
  }
}
