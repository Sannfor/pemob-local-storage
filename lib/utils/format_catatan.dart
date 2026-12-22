const List<String> _bulan = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String formatTanggal(DateTime waktu) {
  final DateTime lokal = waktu.toLocal();
  final String jam = lokal.hour.toString().padLeft(2, '0');
  final String menit = lokal.minute.toString().padLeft(2, '0');
  return '${lokal.day} ${_bulan[lokal.month - 1]} ${lokal.year} · $jam.$menit';
}
