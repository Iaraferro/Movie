import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';
import '../repositories/diario_repository.dart';
import '../theme/app_theme.dart';
import '../viewmodels/registro_filme_viewmodel.dart';
import 'cine_widgets.dart';
import 'diario_form_page.dart';

class MovieDetailsPage extends StatelessWidget {
  final Movie movie;

  const MovieDetailsPage({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => RegistroFilmeViewModel(ctx.read<DiarioRepository>())
        ..carregar(movie.id),
      child: _DetalhesView(movie: movie),
    );
  }
}

class _DetalhesView extends StatelessWidget {
  final Movie movie;

  const _DetalhesView({required this.movie});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegistroFilmeViewModel>();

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
                  _buildAcao(context, vm),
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

  Widget _buildAcao(BuildContext context, RegistroFilmeViewModel vm) {
    if (vm.verificando) {
      return const SizedBox(
        height: 48,
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    final registro = vm.registro;
    if (registro == null) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => _abrirOpcoes(context),
          icon: const Icon(Icons.add),
          label: const Text('Adicionar ao diário'),
        ),
      );
    }

    return _buildNoDiario(context, registro);
  }

  Widget _buildNoDiario(BuildContext context, RegistroDiario registro) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        border: Border.all(color: Cores.lilas),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(iconeDoTipo(registro.tipo), color: Cores.lilas, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Rotulo(
                  'No seu diário',
                  cor: Cores.textoFraco,
                  tamanho: 10,
                ),
                const SizedBox(height: 4),
                Text(
                  _resumo(registro),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Fontes.titulo(tamanho: 17, peso: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Editar',
            child: Material(
              color: Cores.lilas,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _editar(context, registro),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(Icons.edit, size: 18, color: Cores.roxoEscuro),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resumo(RegistroDiario registro) {
    if (registro.tipo.temNota && registro.nota != null) {
      return '${registro.tipo.titulo} · nota ${registro.nota}/10';
    }
    return registro.tipo.titulo;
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

  Future<void> _abrirFormulario(BuildContext context, TipoRegistro tipo) async {
    final vm = context.read<RegistroFilmeViewModel>();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiarioFormPage.novo(filme: movie, tipoInicial: tipo),
      ),
    );

    await vm.carregar(movie.id);
  }

  Future<void> _editar(BuildContext context, RegistroDiario registro) async {
    final vm = context.read<RegistroFilmeViewModel>();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiarioFormPage.editar(registro: registro),
      ),
    );

    await vm.carregar(movie.id);
  }
}
