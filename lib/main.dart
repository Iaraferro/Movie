import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'repositories/diario_repository.dart';
import 'repositories/movie_repository.dart';
import 'repositories/supabase_diario_repository.dart';
import 'services/auth_service.dart';
import 'services/tmdb_service.dart';
import 'theme/app_theme.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/comentarios_viewmodel.dart';
import 'viewmodels/diario_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/search_viewmodel.dart';
import 'views/porta_entrada.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    publishableKey: dotenv.get('SUPABASE_PUBLISHABLE_KEY'),
  );

  final authService = AuthService();
  final tmdbService = TmdbService();
  final movieRepository = MovieRepository(tmdbService);
  final DiarioRepository diarioRepository = SupabaseDiarioRepository();

  runApp(
    MultiProvider(
      providers: [
        Provider<DiarioRepository>.value(value: diarioRepository),
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(authService),
          lazy: false,
        ),
        ChangeNotifierProvider(create: (_) => HomeViewModel(movieRepository)),
        ChangeNotifierProvider(create: (_) => SearchViewModel(movieRepository)),
        ChangeNotifierProvider(
          create: (_) => DiarioViewModel(diarioRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ComentariosViewModel(diarioRepository),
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
      home: const PortaEntrada(),
    );
  }
}
