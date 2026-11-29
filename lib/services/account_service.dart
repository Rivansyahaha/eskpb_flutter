import '../models/account.dart';
import 'service_utils.dart';

/// Pengaturan notifikasi, riwayat layanan, dan topik bantuan.
class AccountService {
  String get _uid {
    final id = db.auth.currentUser?.id;
    if (id == null) throw StateError('Belum login');
    return id;
  }

  Future<NotifSettings> fetchPengaturan() async {
    final row = await db
        .from('pengaturan_notifikasi')
        .select()
        .eq('profile_id', _uid)
        .single();
    return NotifSettings.fromJson(row);
  }

  Future<void> savePengaturan(NotifSettings s) async {
    await db
        .from('pengaturan_notifikasi')
        .update(s.toJson())
        .eq('profile_id', _uid);
  }

  Future<List<RiwayatItem>> fetchRiwayat() async {
    final rows = await db
        .from('v_riwayat_layanan')
        .select()
        .eq('profile_id', _uid)
        .order('created_at', ascending: false);
    return rows.map(RiwayatItem.fromJson).toList();
  }

  Future<List<TopikBantuan>> fetchTopikBantuan() async {
    final rows = await db.from('topik_bantuan').select().order('urutan');
    return rows.map(TopikBantuan.fromJson).toList();
  }
}
