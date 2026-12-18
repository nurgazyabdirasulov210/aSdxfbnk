import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/privychka.dart';

class LocalDataSource {
  Future<List<Privychka>> poluchitPrivychki() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? tekst = prefs.getString('privychki');

    if (tekst == null) {
      return [];
    }

    List<dynamic> spisok = jsonDecode(tekst);
    List<Privychka> rezultat = [];
    for (var item in spisok) {
      rezultat.add(Privychka.izJson(item));
    }
    return rezultat;
  }

  Future<void> sohranitPrivychki(List<Privychka> spisok) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> dlyaZapisi = [];
    for (var p in spisok) {
      dlyaZapisi.add(p.vJson());
    }
    await prefs.setString('privychki', jsonEncode(dlyaZapisi));
  }

  Future<Map<String, List<int>>> poluchitIstoriyu() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? tekst = prefs.getString('istoriya');

    if (tekst == null) {
      return {};
    }

    Map<String, dynamic> karta = jsonDecode(tekst);
    Map<String, List<int>> rezultat = {};
    karta.forEach((klyuch, znachenie) {
      List<int> nomera = [];
      for (var x in znachenie) {
        nomera.add(x as int);
      }
      rezultat[klyuch] = nomera;
    });
    return rezultat;
  }

  Future<void> sohranitIstoriyu(Map<String, List<int>> istoriya) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('istoriya', jsonEncode(istoriya));
  }
}
