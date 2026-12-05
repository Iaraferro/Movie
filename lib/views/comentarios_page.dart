import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/registro_diario.dart';
import '../theme/app_theme.dart';
import '../viewmodels/comentarios_viewmodel.dart';
import '../viewmodels/view_status.dart';
import 'cine_widgets.dart';
import 'erro_view.dart';

class ComentariosPage extends StatefulWidget {
  const ComentariosPage({super.key});

  @override
  State<ComentariosPage> createState() => _ComentariosPageState();
}

class _ComentariosPageState extends State<ComentariosPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ComentariosViewModel>().carregar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ComentariosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('O que estão dizendo'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: vm.status == ViewStatus.carregando ? null : vm.carregar,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          _buildResumo(vm),
          Expanded(child: _buildCorpo(vm)),
        ],
      ),
    );
  }

  Widget _buildResumo(ComentariosViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Comentários públicos de todo mundo que usa o CineMovie.',
              style: TextStyle(fontSize: 13, color: Cores.textoFraco),
            ),
          ),
          if (vm.status == ViewStatus.sucesso)
            Text(
              '${vm.quantidade}',
              style: Fontes.titulo(tamanho: 18, peso: FontWeight.w700),
            ),
        ],
      ),
    );
  }

  Widget _buildCorpo(ComentariosViewModel vm) {
    switch (vm.status) {
      case ViewStatus.inicial:
      case ViewStatus.carregando:
        return const CarregandoView();
      case ViewStatus.vazio:
        return _buildVazio();
      case ViewStatus.erro:
        return ErroView(mensagem: vm.mensagemErro, onTentarNovamente: vm.carregar);
      case ViewStatus.sucesso:
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
          itemCount: vm.registros.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _buildCard(vm.registros[i]),
        );
    }
  }

  Widget _buildVazio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.forum_outlined, size: 52, color: Cores.borda),
            const SizedBox(height: 14),
            Text(
              'Ninguém comentou ainda.',
              textAlign: TextAlign.center,
              style: Fontes.titulo(tamanho: 19, peso: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Marque um filme como assistido e deixe um comentário público.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Cores.textoFraco),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(RegistroDiario registro) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Cores.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Cores.borda),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosterFilme(
            url: registro.posterUrl,
            titulo: registro.titulo,
            id: registro.movieId,
            largura: 62,
            altura: 93,
            raio: 10,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  registro.titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Fontes.titulo(tamanho: 17, peso: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                NotaEstrela(texto: '${registro.nota ?? 0}/10', tamanho: 12),
                const SizedBox(height: 8),
                Text(
                  registro.comentarioPublico ?? '',
                  style: const TextStyle(fontSize: 13, height: 1.45),
                ),
                const SizedBox(height: 8),
                Text(
                  registro.dataTexto,
                  style: const TextStyle(fontSize: 11, color: Cores.textoFraco),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
