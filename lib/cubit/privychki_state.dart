import '../models/privychka.dart';
import '../pomoshnik.dart';

class PrivychkiState {
  final List<Privychka> privychki;
  final Map<String, List<int>> istoriya;
  final DateTime den;
  final bool zagruzka;

  PrivychkiState({
    required this.privychki,
    required this.istoriya,
    required this.den,
    required this.zagruzka,
  });

  PrivychkiState kopiya({DateTime? den}) {
    return PrivychkiState(
      privychki: privychki,
      istoriya: istoriya,
      den: den ?? this.den,
      zagruzka: zagruzka,
    );
  }

  List<Privychka> privychkiDnya(DateTime d) {
    String klyuch = klyuchDnya(d);
    List<Privychka> spisok = [];
    for (var p in privychki) {
      if (p.sozdana.compareTo(klyuch) <= 0) {
        spisok.add(p);
      }
    }
    return spisok;
  }

  bool sdelano(int id, DateTime d) {
    List<int>? nomera = istoriya[klyuchDnya(d)];
    if (nomera == null) {
      return false;
    }
    return nomera.contains(id);
  }

  int vsego(DateTime d) {
    return privychkiDnya(d).length;
  }

  int skolkoSdelano(DateTime d) {
    int kol = 0;
    for (var p in privychkiDnya(d)) {
      if (sdelano(p.id, d)) {
        kol++;
      }
    }
    return kol;
  }

  int procent(DateTime d) {
    int v = vsego(d);
    if (v == 0) {
      return 0;
    }
    return skolkoSdelano(d) * 100 ~/ v;
  }

  bool denZakryt(DateTime d) {
    int v = vsego(d);
    return v > 0 && skolkoSdelano(d) == v;
  }

  int seriya() {
    DateTime segodnya = DateTime.now();
    DateTime d = DateTime(segodnya.year, segodnya.month, segodnya.day);

    if (denZakryt(d) == false) {
      d = DateTime(d.year, d.month, d.day - 1);
    }

    int kol = 0;
    while (denZakryt(d)) {
      kol++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return kol;
  }
}
