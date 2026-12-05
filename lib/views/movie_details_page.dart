import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/tipo_registro.dart';
import '../theme/app_theme.dart';
import 'cine_widgets.dart';
import 'diario_form_page.dart';

class MovieDetailsPage extends StatelessWidget {
  final Movie movie;

  const MovieDetailsPage({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCapa(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: Fontes.titulo(tamanho: 28, peso: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  NotaEstrela(
                    texto: movie.notaTexto == null
                        ? null
                        : '${movie.notaTexto} / 10',
                    sufixo: movie.year,
                    tamanho: 15,
                  ),
                  const SizedBox(height: 26),
                  const Rotulo('Sinopse', cor: Cores.textoFraco, tamanho: 11),
                  const SizedBox(height: 8),
                  Text(
                    movie.overview,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _abrirOpcoes(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar ao diário'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCapa(BuildContext context) {
    return Stack(
      children: [
        Hero(
          tag: movie.id.toString(),
          child: PosterFilme(
            url: movie.posterUrl,
            titulo: movie.title,
            id: movie.id,
            altura: 380,
            largura: double.infinity,
            raio: 0,
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Cores.fundo],
                stops: [0.45, 1.0],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _abrirOpcoes(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (folha) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
                child: Text(
                  'O que fazer com "${movie.title}"?',
                  textAlign: TextAlign.center,
                  style: Fontes.titulo(tamanho: 19, peso: FontWeight.w600),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.bookmark_add_outlined,
                  color: Cores.lilas,
                ),
                title: const Text(
                  'Quero assistir',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Salvar para ver mais pra frente'),
                onTap: () {
                  Navigator.pop(folha);
                  _abrirFormulario(context, TipoRegistro.quero);
                },
              ),
              ListTile(
                leading: const Icon(Icons.visibility, color: Cores.lilas),
                title: const Text(
                  'Adicionar ao diário',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Já assisti e quero dar uma nota'),
                onTap: () {
                  Navigator.pop(folha);
                  _abrirFormulario(context, TipoRegistro.assistido);
                },
              ),
              ListTile(
                leading: const Icon(Icons.block, color: Cores.erro),
                title: const Text(
                  'Nunca assistir',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Não tenho interesse neste filme'),
                onTap: () {
                  Navigator.pop(folha);
                  _abrirFormulario(context, TipoRegistro.nunca);
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  void _abrirFormulario(BuildContext context, TipoRegistro tipo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiarioFormPage.novo(filme: movie, tipoInicial: tipo),
      ),
    );
  }
}
