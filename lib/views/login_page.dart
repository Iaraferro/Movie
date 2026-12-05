import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'cine_widgets.dart';
import 'home_page.dart';

/// Tela de entrada: colagem de cartazes no topo, marca e botão embaixo.
///
/// O botão ainda é provisório — quem troca pelo login do Google é o
/// Bloco A (Supabase Auth).
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  /// Só decoração: os cartazes da colagem do fundo.
  static const _colagem = [
    'Cidade de Deus',
    'Parasita',
    'Central do Brasil',
    'O Auto da Compadecida',
    'Amélie Poulain',
    'Tropa de Elite',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildColagem(),
          _buildDegrade(),
          _buildConteudo(context),
        ],
      ),
    );
  }

  /// Grade de cartazes inclinada, sangrando para fora da tela.
  Widget _buildColagem() {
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
          children: List.generate(_colagem.length, (i) {
            return Container(
              decoration: BoxDecoration(
                color: Cores.placaDe(i * 3 + 1),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(12),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white24),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      _colagem[i],
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Fontes.titulo(
                        tamanho: 17,
                        peso: FontWeight.w700,
                        cor: Colors.white,
                        altura: 1.05,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  /// Degradê que apaga a colagem e devolve o fundo da tela.
  Widget _buildDegrade() {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x40110E1A),
            Color(0xB3110E1A),
            Cores.fundo,
            Cores.fundo,
          ],
          stops: [0.0, 0.42, 0.68, 1.0],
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
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      // Provisório: será trocado pelo login com Google (Supabase)
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const HomePage()),
                      );
                    },
                    icon: const Icon(Icons.login, size: 20),
                    label: const Text('Entrar com Google'),
                  ),
                ),
                const SizedBox(height: 14),
                const Center(
                  child: Text(
                    'Protótipo: o login ainda não é real.',
                    style: TextStyle(fontSize: 12, color: Cores.textoFraco),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
