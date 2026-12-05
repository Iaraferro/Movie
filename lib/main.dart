import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme/app_theme.dart';
import 'services/tmdb_service.dart';
import 'repositories/movie_repository.dart';
import 'repositories/diario_repository.dart';
import 'repositories/fake_diario_repository.dart';
import 'viewmodels/search_viewmodel.dart';
import 'views/login_page.dart';
import 'services/auth_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/diario_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Carrega as variáveis de ambiente
  await dotenv.load(fileName: '.env');

  // Inicializa o Supabase
  await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    publishableKey: dotenv.get('SUPABASE_PUBLISHABLE_KEY'),
  );

  // Inicializa o serviço de autenticação
  final authService = AuthService();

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
        ChangeNotifierProvider(create: (_) => SearchViewModel(movieRepository)),
        ChangeNotifierProvider(create: (_) => HomeViewModel(movieRepository)),
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(authService),
          lazy: false,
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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5142A1),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
