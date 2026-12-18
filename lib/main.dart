import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/local_data_source.dart';
import 'data/privychki_repository.dart';
import 'cubit/privychki_cubit.dart';
import 'screens/glavnyj_ekran.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    LocalDataSource istochnik = LocalDataSource();
    PrivychkiRepository repo = PrivychkiRepository(istochnik);

    return BlocProvider(
      create: (context) => PrivychkiCubit(repo)..zagruzit(),
      child: MaterialApp(
        title: 'My Habits',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          scaffoldBackgroundColor: const Color(0xFFF4F7FC),
        ),
        home: const GlavnyjEkran(),
      ),
    );
  }
}
