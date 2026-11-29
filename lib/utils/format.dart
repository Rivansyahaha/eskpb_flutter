const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

DateTime _wib(DateTime t) => t.toUtc().add(const Duration(hours: 7));

/// "13 Juni 2026"
String formatTanggal(DateTime t) {
  final d = _wib(t);
  return '${d.day} ${_bulan[d.month - 1]} ${d.year}';
}

/// "13 Juni 2026, 10.32 WIB"
String formatTanggalWaktu(DateTime t) {
  final d = _wib(t);
  final jam = d.hour.toString().padLeft(2, '0');
  final menit = d.minute.toString().padLeft(2, '0');
  return '${formatTanggal(t)}, $jam.$menit WIB';
}

/// Huruf awal dari dua kata pertama: "Firnas Fadaukas Ahmad" -> "FF".
String inisial(String nama, {String fallback = '?'}) {
  final parts = nama.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return fallback;
  if (parts.length == 1) return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
  return (parts[0][0] + parts[1][0]).toUpperCase();
}
