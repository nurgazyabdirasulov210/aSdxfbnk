class Privychka {
  int id;
  String nazvanie;
  String sozdana;

  Privychka(this.id, this.nazvanie, this.sozdana);

  Map<String, dynamic> vJson() {
    return {'id': id, 'nazvanie': nazvanie, 'sozdana': sozdana};
  }

  Privychka.izJson(Map<String, dynamic> json)
      : id = json['id'],
        nazvanie = json['nazvanie'],
        sozdana = json['sozdana'];
}
