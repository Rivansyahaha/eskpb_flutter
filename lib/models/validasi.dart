/// Satu baris hasil RPC `validasi_kelas()`.
class ValidasiResult {
  const ValidasiResult({
    required this.id,
    required this.kelasId,
    required this.lolos,
    required this.prasyaratOk,
    required this.sksOk,
    required this.jadwalOk,
    required this.kuotaOk,
    this.alasanGagal,
    this.bentrokKelasId,
    this.sksSetelah,
    this.keterangan,
  });

  final int id;
  final int kelasId;
  final bool lolos;
  final bool prasyaratOk;
  final bool sksOk;
  final bool jadwalOk;
  final bool kuotaOk;

  /// prasyarat | batas_sks | bentrok_jadwal | kuota_penuh (null kalau lolos)
  final String? alasanGagal;
  final int? bentrokKelasId;
  final int? sksSetelah;
  final String? keterangan;

  factory ValidasiResult.fromJson(Map<String, dynamic> j) => ValidasiResult(
        id: (j['id'] as num).toInt(),
        kelasId: (j['kelas_id'] as num).toInt(),
        lolos: j['hasil'] == 'lolos',
        prasyaratOk: j['prasyarat_ok'] as bool,
        sksOk: j['sks_ok'] as bool,
        jadwalOk: j['jadwal_ok'] as bool,
        kuotaOk: j['kuota_ok'] as bool,
        alasanGagal: j['alasan_gagal'] as String?,
        bentrokKelasId: (j['bentrok_kelas_id'] as num?)?.toInt(),
        sksSetelah: (j['sks_setelah'] as num?)?.toInt(),
        keterangan: j['keterangan'] as String?,
      );
}
