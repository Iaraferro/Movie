import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import 'home_page.dart';
import 'login_page.dart';

class PortaEntrada extends StatelessWidget {
  const PortaEntrada({super.key});

  @override
  Widget build(BuildContext context) {
    final autenticado = context.select<AuthViewModel, bool>(
      (auth) => auth.estaAutenticado,
    );

    return autenticado ? const HomePage() : const LoginPage();
  }
}
