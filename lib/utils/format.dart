String formatDuration(int sec) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(sec ~/ 3600)}:${two((sec % 3600) ~/ 60)}:${two(sec % 60)}';
}

String formatDistance(double m) =>
    m >= 1000 ? '${(m / 1000).toStringAsFixed(2)} km' : '${m.toStringAsFixed(0)} m';

String formatDate(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}
