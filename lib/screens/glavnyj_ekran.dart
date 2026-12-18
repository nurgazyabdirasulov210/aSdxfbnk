import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/privychki_cubit.dart';
import '../cubit/privychki_state.dart';
import '../models/privychka.dart';
import '../pomoshnik.dart';
import 'istoriya_ekran.dart';

class GlavnyjEkran extends StatelessWidget {
  const GlavnyjEkran({super.key});

  Widget yachejkaDnya(BuildContext context, PrivychkiState state, DateTime den) {
    bool vybran = odinakovyjDen(den, state.den);
    bool segodnya = odinakovyjDen(den, DateTime.now());
    bool zakryt = state.denZakryt(den);

    Color fon = const Color(0xFFEAF0FA);
    Color cvetTeksta = Colors.black87;
    if (vybran) {
      fon = Colors.blue;
      cvetTeksta = Colors.white;
    }

    return Expanded(
      child: GestureDetector(
        onTap: () {
          context.read<PrivychkiCubit>().vybratDen(den);
        },
        child: Column(
          children: [
            Text(
              dniKratko[den.weekday - 1],
              style: const TextStyle(color: Colors.black45, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Container(
              height: 58,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: fon,
                borderRadius: BorderRadius.circular(14),
                border: (segodnya && vybran == false)
                    ? Border.all(color: Colors.blue, width: 1.5)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${den.day}',
                    style: TextStyle(
                      color: cvetTeksta,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  zakryt
                      ? Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: vybran ? Colors.white : Colors.green,
                            shape: BoxShape.circle,
                          ),
                        )
                      : const SizedBox(height: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void podtverditUdalenie(BuildContext context, Privychka p) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('удалить привычку?'),
          content: Text(p.nazvanie),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('отмена'),
            ),
            FilledButton(
              onPressed: () {
                context.read<PrivychkiCubit>().udalit(p.id);
                Navigator.pop(dialogContext);
              },
              child: const Text('удалить'),
            ),
          ],
        );
      },
    );
  }

  void pokazatDobavlenie(BuildContext context) {
    TextEditingController kontroller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('новая привычка'),
          content: TextField(
            controller: kontroller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'например, прочитать 10 страниц'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('отмена'),
            ),
            FilledButton(
              onPressed: () {
                String tekst = kontroller.text.trim();
                if (tekst.isNotEmpty) {
                  context.read<PrivychkiCubit>().dobavit(tekst);
                }
                Navigator.pop(dialogContext);
              },
              child: const Text('добавить'),
            ),
          ],
        );
      },
    );
  }

  Widget stroka(BuildContext context, PrivychkiState state, Privychka p) {
    bool sdelano = state.sdelano(p.id, state.den);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (vBuduschem(state.den)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('будущие дни отмечать нельзя')),
                );
              } else {
                context.read<PrivychkiCubit>().pereklyuchit(p.id);
              }
            },
            child: Icon(
              sdelano ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 32,
              color: sdelano ? Colors.blue : Colors.black26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              p.nazvanie,
              style: TextStyle(
                fontSize: 17,
                decoration: sdelano ? TextDecoration.lineThrough : null,
                color: sdelano ? Colors.black38 : Colors.black87,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              podtverditUdalenie(context, p);
            },
            icon: const Icon(Icons.delete_outline, color: Colors.black38),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrivychkiCubit, PrivychkiState>(
      builder: (context, state) {
        if (state.zagruzka) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        DateTime d = state.den;
        DateTime nachalo = DateTime(d.year, d.month, d.day - (d.weekday - 1));

        List<Widget> dni = [];
        for (int i = 0; i < 7; i++) {
          dni.add(yachejkaDnya(
            context,
            state,
            DateTime(nachalo.year, nachalo.month, nachalo.day + i),
          ));
        }

        List<Privychka> spisok = state.privychkiDnya(d);
        int procent = state.procent(d);

        List<Widget> stroki = [];
        if (spisok.isEmpty) {
          stroki.add(
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'привычек пока нет, нажми «привычка»',
                  style: TextStyle(color: Colors.black45),
                ),
              ),
            ),
          );
        } else {
          for (var p in spisok) {
            stroki.add(stroka(context, state, p));
          }
        }

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'My Habits',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.local_fire_department,
                            color: Colors.orange,
                            size: 28,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${state.seriya()} дн.',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const IstoriyaEkran(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.history),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tekstDnya(d),
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              context.read<PrivychkiCubit>().smenitNedelyu(-1);
                            },
                            icon: const Icon(Icons.chevron_left),
                          ),
                          IconButton(
                            onPressed: () {
                              context.read<PrivychkiCubit>().smenitNedelyu(1);
                            },
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(children: dni),
                      const SizedBox(height: 18),
                      const Divider(),
                      const SizedBox(height: 6),
                      ...stroki,
                      const SizedBox(height: 6),
                      const Divider(),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Text(
                            'Daily Progress',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '$procent%',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: procent / 100,
                          minHeight: 10,
                          color: Colors.green,
                          backgroundColor: const Color(0xFFE6EBF3),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              pokazatDobavlenie(context);
            },
            icon: const Icon(Icons.add),
            label: const Text('привычка'),
          ),
        );
      },
    );
  }
}
