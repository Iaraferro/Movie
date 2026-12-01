import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'services/tmdb_service.dart';
import 'repositories/movie_repository.dart';
import 'repositories/diario_repository.dart';
import 'repositories/fake_diario_repository.dart';
import 'viewmodels/search_viewmodel.dart';
import 'views/login_page.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/diario_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Carrega a chave da API do arquivo .env
  await dotenv.load(fileName: ".env");

  // Inicializa as dependências na ordem correta (Service -> Repository -> ViewModel)
  final tmdbService = TmdbService();
  final movieRepository = MovieRepository(tmdbService);

  // Diário de mentira, só em memória, para a tela funcionar antes do
  // Supabase existir. Quando o repositório de verdade chegar, troque
  // esta linha por ele: nada mais muda.
  final DiarioRepository diarioRepository = FakeDiarioRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SearchViewModel(movieRepository),
        ),
         ChangeNotifierProvider(
          create: (_) => HomeViewModel(movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => DiarioViewModel(diarioRepository),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineMovie',
      debugShowCheckedModeBanner: false,
      theme: montarTema(),
      home: const LoginPage(),
    );
  }
}