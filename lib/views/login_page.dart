import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/home_viewmodel.dart';
import '../viewmodels/view_status.dart';
import 'cine_widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const int _cartazes = 6;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final filmes = context.read<HomeViewModel>();
      if (filmes.status == ViewStatus.inicial) filmes.carregarFilmes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filmes = context.select<HomeViewModel, List<Movie>>(
      (vm) => vm.filmes,
    );

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildColagem(filmes),
          _buildDegrade(),
          _buildConteudo(context),
        ],
      ),
    );
  }

  Widget _buildColagem(List<Movie> filmes) {
    return Positioned(
      top: -70,
      left: -60,
      right: -60,
      height: 560,
      child: Transform.rotate(
        angle: -0.157, // ~ -9 graus
        child: GridView.count(
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 2 / 3,
          children: List.generate(_cartazes, (i) {
            if (i >= filmes.length) {
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: Cores.placaDe(i * 3 + 1),
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }

            final filme = filmes[i];
            return PosterFilme(
              url: filme.posterUrl,
              titulo: filme.title,
              id: filme.id,
              raio: 10,
            );
          }),
        ),
      ),
    );
  }

  Widget _buildDegrade() {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x59110E1A),
            Color(0xC2110E1A),
            Cores.fundo,
            Cores.fundo,
          ],
          stops: [0.0, 0.45, 0.70, 1.0],
        ),
      ),
    );
  }

  Widget _buildConteudo(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SeloLogo(),
                const SizedBox(height: 20),
                const LogoCineMovie(),
                const SizedBox(height: 10),
                const Text(
                  'Seu diário de filmes',
                  style: TextStyle(fontSize: 17, color: Cores.textoFraco),
                ),
                const SizedBox(height: 18),
                const SizedBox(
                  width: 280,
                  child: Text(
                    'Guarde o que você viu, dê sua nota e decida de uma vez o que nunca vai assistir.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Cores.textoFraco,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                _buildBotao(context),
                const SizedBox(height: 14),
                _buildRecado(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBotao(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: auth.carregando
            ? null
            : () => context.read<AuthViewModel>().entrarComGoogle(),
        icon: auth.carregando
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.login, size: 20),
        label: Text(auth.carregando ? 'Abrindo o Google…' : 'Entrar com Google'),
      ),
    );
  }

  Widget _buildRecado(BuildContext context) {
    final erro = context.select<AuthViewModel, String>(
      (auth) => auth.mensagemErro,
    );

    if (erro.isEmpty) {
      return const Center(
        child: Text(
          'Entre para guardar seu diário na sua conta.',
          style: TextStyle(fontSize: 12, color: Cores.textoFraco),
        ),
      );
    }

    return Center(
      child: Text(
        erro,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: Cores.erro),
      ),
    );
  }
}
