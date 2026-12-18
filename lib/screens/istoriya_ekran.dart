import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/privychki_cubit.dart';
import '../cubit/privychki_state.dart';
import '../pomoshnik.dart';

class IstoriyaEkran extends StatelessWidget {
  const IstoriyaEkran({super.key});

  String nazvanieDnya(int proshlo, DateTime d) {
    if (proshlo == 0) {
      return 'сегодня';
    } else if (proshlo == 1) {
      return 'вчера';
    } else {
      return '${d.day} ${mesyacyRod[d.month - 1]}, ${dniKratko[d.weekday - 1]}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('история'),
        backgroundColor: const Color(0xFFF4F7FC),
      ),
      body: BlocBuilder<PrivychkiCubit, PrivychkiState>(
        builder: (context, state) {
          DateTime segodnya = DateTime.now();
          List<Widget> elementy = [];
          int polnyh = 0;

          for (int i = 0; i < 30; i++) {
            DateTime d = DateTime(segodnya.year, segodnya.month, segodnya.day - i);
            int vsego = state.vsego(d);

            if (vsego == 0) {
              continue;
            }

            int sdelano = state.skolkoSdelano(d);
            if (sdelano == vsego) {
              polnyh++;
            }

            List<String> nazvaniya = [];
            for (var p in state.privychkiDnya(d)) {
              if (state.sdelano(p.id, d)) {
                nazvaniya.add(p.nazvanie);
              }
            }

            elementy.add(
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          nazvanieDnya(i, d),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text('$sdelano из $vsego'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: sdelano / vsego,
                        minHeight: 8,
                        color: sdelano == vsego ? Colors.green : Colors.blue,
                        backgroundColor: const Color(0xFFE6EBF3),
                      ),
                    ),
                    if (nazvaniya.isNotEmpty) const SizedBox(height: 8),
                    if (nazvaniya.isNotEmpty)
                      Text(
                        nazvaniya.join(', '),
                        style: const TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                  ],
                ),
              ),
            );
          }

          if (elementy.isEmpty) {
            return const Center(
              child: Text(
                'истории пока нет',
                style: TextStyle(color: Colors.black45),
              ),
            );
          }

          elementy.insert(
            0,
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        '${state.seriya()}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('серия, дн.', style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        '$polnyh',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('идеальных дней', style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ],
              ),
            ),
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: elementy,
          );
        },
      ),
    );
  }
}
