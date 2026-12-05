import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';
import '../viewmodels/search_viewmodel.dart';
import '../viewmodels/view_status.dart';
import 'cine_widgets.dart';
import 'erro_view.dart';
import 'movie_details_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Valida o formulário e, se estiver ok, pede a busca ao ViewModel.
  void _buscar(SearchViewModel vm) {
    if (_formKey.currentState!.validate()) {
      vm.buscar(_controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar filme')),
      body: Column(
        children: [
          _buildCampo(vm),
          Expanded(child: _buildResultado(vm)),
        ],
      ),
    );
  }

  Widget _buildCampo(SearchViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Ex.: Parasita',
                  prefixIcon: Icon(Icons.search, color: Cores.textoFraco),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Digite o nome de um filme para buscar';
                  }
                  if (value.trim().length < 2) {
                    return 'Digite pelo menos 2 letras';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _buscar(vm),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 56),
                padding: const EdgeInsets.symmetric(horizontal: 22),
              ),
              onPressed: () => _buscar(vm),
              child: const Text('Buscar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultado(SearchViewModel vm) {
    switch (vm.status) {
      case ViewStatus.inicial:
        return const _Recado(
          icone: Icons.theaters_outlined,
          texto: 'Pesquise por um filme para começar.',
        );
      case ViewStatus.carregando:
        return const CarregandoView();
      case ViewStatus.vazio:
        return const _Recado(
          icone: Icons.search_off,
          texto: 'Nenhum filme encontrado.',
        );
      case ViewStatus.erro:
        return ErroView(
          mensagem: vm.mensagemErro,
          onTentarNovamente: () => vm.buscar(_controller.text),
        );
      case ViewStatus.sucesso:
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          itemCount: vm.filmes.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 4),
                child: Text(
                  '${vm.filmes.length} resultados',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Cores.textoFraco,
                  ),
                ),
              );
            }
            return _buildLinha(vm.filmes[i - 1]);
          },
        );
    }
  }

  Widget _buildLinha(Movie filme) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MovieDetailsPage(movie: filme)),
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Cores.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Cores.borda),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: filme.id.toString(),
              child: PosterFilme(
                url: filme.posterUrl,
                titulo: filme.title,
                id: filme.id,
                largura: 62,
                altura: 93,
                raio: 10,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filme.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Fontes.titulo(tamanho: 17, peso: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  NotaEstrela(
                    texto: filme.voteAverage.toStringAsFixed(1),
                    sufixo: filme.year,
                    tamanho: 12,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    filme.overview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Cores.textoFraco,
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
}

/// Recadinho central dos estados inicial e vazio.
class _Recado extends StatelessWidget {
  final IconData icone;
  final String texto;

  const _Recado({required this.icone, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 52, color: Cores.borda),
            const SizedBox(height: 14),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Cores.textoFraco),
            ),
          ],
        ),
      ),
    );
  }
}
