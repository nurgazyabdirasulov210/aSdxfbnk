import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/privychki_repository.dart';
import '../models/privychka.dart';
import '../pomoshnik.dart';
import 'privychki_state.dart';

class PrivychkiCubit extends Cubit<PrivychkiState> {
  final PrivychkiRepository repo;

  PrivychkiCubit(this.repo)
      : super(PrivychkiState(
          privychki: [],
          istoriya: {},
          den: DateTime.now(),
          zagruzka: true,
        ));

  Future<void> zagruzit() async {
    List<Privychka> privychki = await repo.poluchitPrivychki();
    Map<String, List<int>> istoriya = await repo.poluchitIstoriyu();

    emit(PrivychkiState(
      privychki: privychki,
      istoriya: istoriya,
      den: state.den,
      zagruzka: false,
    ));
  }

  void vybratDen(DateTime den) {
    emit(state.kopiya(den: den));
  }

  void smenitNedelyu(int shag) {
    DateTime d = state.den;
    emit(state.kopiya(den: DateTime(d.year, d.month, d.day + shag * 7)));
  }

  Future<void> dobavit(String nazvanie) async {
    await repo.dobavit(nazvanie, klyuchDnya(DateTime.now()));
    await zagruzit();
  }

  Future<void> udalit(int id) async {
    await repo.udalit(id);
    await zagruzit();
  }

  Future<void> pereklyuchit(int id) async {
    await repo.pereklyuchit(id, klyuchDnya(state.den));
    await zagruzit();
  }
}
