import 'package:flutter/material.dart';

import 'ViewModel/view_model_daftar_resep.dart';
import 'data/datasources/sqlite_favorite_data_source.dart';
import 'data/datasources/sqlite_resep_data_source.dart';
import 'data/repositories/favorite_repository_lokal.dart';
import 'data/repositories/resep_repository_lokal.dart';
import 'views/screens/halaman_utama.dart';

void main() {
  final viewModel = ViewModelDaftarResep(
    ResepRepositoryLokal(SqliteResepDataSource()),
    FavoriteRepositoryLokal(SqliteFavoriteDataSource()),
  );
  runApp(AplikasiResepMama(viewModel: viewModel));
}

class AplikasiResepMama extends StatelessWidget {
  const AplikasiResepMama({super.key, required this.viewModel});

  final ViewModelDaftarResep viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Resep Mama',
      debugShowCheckedModeBanner: false,
      home: HomeScreen(viewModel: viewModel),
    );
  }
}