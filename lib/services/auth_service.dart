import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final GoTrueClient _auth;

  AuthService({GoTrueClient? auth})
    : _auth = auth ?? Supabase.instance.client.auth;

  static const String _deepLinkAndroid = 'br.edu.cinemovie://login-callback/';

  static String get _redirectUrl => kIsWeb ? Uri.base.origin : _deepLinkAndroid;

  Session? get sessaoAtual => _auth.currentSession;

  User? get usuarioAtual => _auth.currentUser;

  bool get estaAutenticado => sessaoAtual != null;

  Stream<AuthState> get mudancas => _auth.onAuthStateChange;

  Future<void> entrarComGoogle() async {
    final iniciado = await _auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: _redirectUrl,
      authScreenLaunchMode: kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.externalApplication,
    );

    if (!iniciado) {
      throw AuthException(
        'Não foi possível iniciar a autenticação com o Google.',
      );
    }
  }

  Future<void> sair() async {
    await _auth.signOut();
  }
}
