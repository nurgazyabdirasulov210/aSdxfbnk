import '../models/privychka.dart';
import 'local_data_source.dart';

class PrivychkiRepository {
  final LocalDataSource istochnik;

  PrivychkiRepository(this.istochnik);

  Future<List<Privychka>> poluchitPrivychki() {
    return istochnik.poluchitPrivychki();
  }

  Future<Map<String, List<int>>> poluchitIstoriyu() {
    return istochnik.poluchitIstoriyu();
  }

  Future<void> dobavit(String nazvanie, String den) async {
    List<Privychka> spisok = await istochnik.poluchitPrivychki();

    int novyjId = 1;
    for (var p in spisok) {
      if (p.id >= novyjId) {
        novyjId = p.id + 1;
      }
    }

    spisok.add(Privychka(novyjId, nazvanie, den));
    await istochnik.sohranitPrivychki(spisok);
  }

  Future<void> udalit(int id) async {
    List<Privychka> spisok = await istochnik.poluchitPrivychki();
    spisok.removeWhere((p) => p.id == id);
    await istochnik.sohranitPrivychki(spisok);

    Map<String, List<int>> istoriya = await istochnik.poluchitIstoriyu();
    istoriya.forEach((klyuch, nomera) {
      nomera.remove(id);
    });
    await istochnik.sohranitIstoriyu(istoriya);
  }

  Future<void> pereklyuchit(int id, String den) async {
    Map<String, List<int>> istoriya = await istochnik.poluchitIstoriyu();
    List<int> spisok = istoriya[den] ?? [];

    if (spisok.contains(id)) {
      spisok.remove(id);
    } else {
      spisok.add(id);
    }

    istoriya[den] = spisok;
    await istochnik.sohranitIstoriyu(istoriya);
  }
}
