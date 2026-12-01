/// Memberi pemisah ribuan titik: 1234567 -> 1.234.567
String formatNumber(num n) {
  final s = n.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return buf.toString();
}

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String formatDate(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// Nama wilayah dari API -> Bahasa Indonesia.
String regionId(String r) {
  switch (r) {
    case 'Africa':
      return 'Afrika';
    case 'Americas':
      return 'Amerika';
    case 'Asia':
      return 'Asia';
    case 'Europe':
      return 'Eropa';
    case 'Oceania':
      return 'Oseania';
    case 'Antarctic':
      return 'Antartika';
    default:
      return r;
  }
}
