const _months = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık', //
];
const _days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

String _two(int n) => n.toString().padLeft(2, '0');

String formatTime(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

String formatDay(DateTime t) => '${t.day} ${_months[t.month - 1]} ${_days[t.weekday - 1]}';

/// API'nin beklediği tarih biçimi: 2030-01-07
String isoDate(DateTime t) => '${t.year}-${_two(t.month)}-${_two(t.day)}';
