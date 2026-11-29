import 'package:eskpb/models/account.dart';
import 'package:eskpb/models/home_data.dart';
import 'package:eskpb/models/kelas.dart';
import 'package:eskpb/models/profile.dart';
import 'package:eskpb/models/validasi.dart';
import 'package:eskpb/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

Kelas kelas(int id, String hari, String mulai, String selesai,
    {int sisa = 10, int sks = 3}) {
  return Kelas.fromJson({
    'id': id,
    'semester_id': 1,
    'nomor': id,
    'hari': hari,
    'jam_mulai': '$mulai:00',
    'jam_selesai': '$selesai:00',
    'gedung': 'Tower 1',
    'ruangan': 'TW1-503',
    'dosen': 'Tim',
    'kuota': 40,
    'terisi': 40 - sisa,
    'dipesan': 0,
    'sisa_kursi': sisa,
    'status_kuota': sisa == 0
        ? 'penuh'
        : sisa <= 3
            ? 'hampir_penuh'
            : 'tersedia',
    'waktu': 'pagi',
    'mk_id': id,
    'kode': 'X$id',
    'nama_mk': 'MK $id',
    'sks': sks,
    'kelompok': 'Basic Science',
    'prasyarat': null,
  });
}

void main() {
  accountTests();

  test('Kelas: format jam, judul, dan lokasi', () {
    final k = kelas(18, 'selasa', '10:00', '11:40');
    expect(k.rentangJam, '10.00–11.40');
    expect(k.judul, 'MK 18 — Kelas 18');
    expect(k.hariLabel, 'Selasa');
    expect(k.lokasi, 'Tower 1, TW1-503');
  });

  test('Kelas: deteksi bentrok jadwal', () {
    final a = kelas(1, 'selasa', '10:00', '11:40');
    expect(a.bentrokDengan(kelas(2, 'selasa', '11:00', '12:40')), isTrue);
    expect(a.bentrokDengan(kelas(3, 'selasa', '11:40', '13:00')), isFalse);
    expect(a.bentrokDengan(kelas(4, 'rabu', '10:00', '11:40')), isFalse);
  });

  test('HomeData: SKS diambil dan kelas berikutnya', () {
    final data = HomeData(
      profile: const Profile(
        id: 'u',
        nama: 'Firnas Fadaukas Ahmad',
        email: 'g@student.its.ac.id',
        batasSks: 24,
      ),
      semesterNama: 'Genap 2025/2026',
      krs: [
        kelas(1, 'senin', '07:00', '09:30', sks: 3),
        kelas(2, 'selasa', '10:00', '11:40', sks: 2),
        kelas(3, 'jumat', '09:00', '10:40', sks: 3),
      ],
    );
    expect(data.sksDiambil, 8);
    expect(data.profile.namaSapaan, 'Firnas');

    // Selasa 09:00 -> berikutnya Selasa 10:00
    expect(data.nextClass(DateTime(2026, 11, 17, 9))!.id, 2);
    // Selasa 12:00 -> berikutnya Jumat
    expect(data.nextClass(DateTime(2026, 11, 17, 12))!.id, 3);
    // Sabtu -> berputar ke Senin
    expect(data.nextClass(DateTime(2026, 11, 21, 12))!.id, 1);
  });

  test('ValidasiResult: parse hasil gagal', () {
    final r = ValidasiResult.fromJson({
      'id': 5,
      'kelas_id': 18,
      'hasil': 'gagal',
      'prasyarat_ok': true,
      'sks_ok': true,
      'jadwal_ok': false,
      'kuota_ok': true,
      'alasan_gagal': 'bentrok_jadwal',
      'bentrok_kelas_id': 7,
      'sks_setelah': 21,
      'keterangan': 'Bentrok.',
    });
    expect(r.lolos, isFalse);
    expect(r.alasanGagal, 'bentrok_jadwal');
    expect(r.sksSetelah, 21);
  });
}

void accountTests() {
  test('RiwayatItem: status dipetakan ke kategori', () {
    RiwayatKategori kat(String status) => RiwayatItem.fromJson({
          'jenis': 'antrean',
          'id': 1,
          'created_at': '2026-06-13T03:32:00+00:00',
          'judul': 'x',
          'subjudul': 'y',
          'status': status,
        }).kategori;
    expect(kat('selesai'), RiwayatKategori.berhasil);
    expect(kat('lolos'), RiwayatKategori.berhasil);
    expect(kat('menunggu'), RiwayatKategori.berjalan);
    expect(kat('dibatalkan'), RiwayatKategori.dibatalkan);
    expect(kat('gagal'), RiwayatKategori.gagal);
  });

  test('format: tanggal WIB dan inisial', () {
    final t = DateTime.utc(2026, 6, 13, 3, 32);
    expect(formatTanggal(t), '13 Juni 2026');
    expect(formatTanggalWaktu(t), '13 Juni 2026, 10.32 WIB');
    expect(inisial('Firnas Fadaukas Ahmad'), 'FF');
    expect(inisial(''), '?');
  });

  test('NotifSettings: toJson mengikuti kolom database', () {
    const s = NotifSettings(
      giliranDekat: true,
      perubahanEstimasi: false,
      ringkasanMingguan: true,
      suara: false,
    );
    expect(s.toJson(), {
      'giliran_dekat': true,
      'perubahan_estimasi': false,
      'ringkasan_mingguan': true,
      'suara': false,
    });
  });
}
