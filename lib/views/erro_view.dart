import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Tela de erro reutilizável, com botão para tentar de novo.
class ErroView extends StatelessWidget {
  final String mensagem;
  final VoidCallback onTentarNovamente;

  const ErroView({
    super.key,
    required this.mensagem,
    required this.onTentarNovamente,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 52, color: Cores.erro),
            const SizedBox(height: 14),
            Text(
              'A fita arrebentou.',
              style: Fontes.titulo(tamanho: 21, peso: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Cores.textoFraco, height: 1.5),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onTentarNovamente,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
