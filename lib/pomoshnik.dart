const List<String> mesyacyRod = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];

const List<String> dniKratko = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

const List<String> dniPolnye = [
  'понедельник',
  'вторник',
  'среда',
  'четверг',
  'пятница',
  'суббота',
  'воскресенье',
];

String klyuchDnya(DateTime d) {
  String mesyac = d.month.toString().padLeft(2, '0');
  String den = d.day.toString().padLeft(2, '0');
  return '${d.year}-$mesyac-$den';
}

bool odinakovyjDen(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

bool vBuduschem(DateTime d) {
  DateTime segodnya = DateTime.now();
  DateTime nachaloSegodnya = DateTime(segodnya.year, segodnya.month, segodnya.day);
  DateTime nachaloDnya = DateTime(d.year, d.month, d.day);
  return nachaloDnya.isAfter(nachaloSegodnya);
}

String tekstDnya(DateTime d) {
  return '${d.day} ${mesyacyRod[d.month - 1]}, ${dniPolnye[d.weekday - 1]}';
}
