import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/categoria_filme.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';
import '../viewmodels/home_viewmodel.dart';
import '../viewmodels/view_status.dart';
import 'cine_widgets.dart';
import 'diario_page.dart';
import 'erro_view.dart';
import 'login_page.dart';
import 'movie_details_page.dart';
import 'search_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Carrega os filmes assim que a tela abre
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().carregarFilmes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const LogoCineMovie(tamanho: 22),
        actions: [
          IconButton(
            tooltip: 'Buscar',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchPage()),
            ),
          ),
          IconButton(
            tooltip: 'Meu diário',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DiarioPage()),
            ),
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: _confirmarSaida,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          _buildSaudacao(),
          _buildCategorias(vm),
          Expanded(child: _buildCorpo(vm)),
        ],
      ),
    );
  }

  Widget _buildSaudacao() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Rotulo('Sessão de hoje', tamanho: 13),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'O que vamos ',
                  style: Fontes.titulo(tamanho: 27),
                ),
                TextSpan(
                  text: 'ver hoje?',
                  style: Fontes.titulo(
                    tamanho: 27,
                    cor: Cores.lilas,
                    italico: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Chips de categoria (rolam para o lado se não couberem).
  Widget _buildCategorias(HomeViewModel vm) {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        itemCount: CategoriaFilme.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final categoria = CategoriaFilme.values[i];
          final selecionado = vm.categoria == categoria;

          return ChoiceChip(
            label: Text(categoria.titulo),
            selected: selecionado,
            showCheckmark: false,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: selecionado ? Cores.roxoEscuro : Cores.texto,
            ),
            onSelected: (_) => vm.selecionarCategoria(categoria),
          );
        },
      ),
    );
  }

  /// Um caso para cada estado da tela.
  Widget _buildCorpo(HomeViewModel vm) {
    switch (vm.status) {
      case ViewStatus.inicial:
      case ViewStatus.carregando:
        return const CarregandoView();
      case ViewStatus.vazio:
        return const Center(child: Text('Nenhum filme encontrado.'));
      case ViewStatus.erro:
        return ErroView(
          mensagem: vm.mensagemErro,
          onTentarNovamente: vm.carregarFilmes,
        );
      case ViewStatus.sucesso:
        return _buildLista(vm);
    }
  }

  Widget _buildLista(HomeViewModel vm) {
    final destaque = vm.filmes.first;
    final resto = vm.filmes.skip(1).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        _buildDestaque(destaque),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                vm.categoria.titulo,
                style: Fontes.titulo(tamanho: 19, peso: FontWeight.w600),
              ),
            ),
            Text(
              '${vm.filmes.length} filmes',
              style: const TextStyle(fontSize: 13, color: Cores.textoFraco),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          // Responsivo: o número de colunas acompanha a largura da tela.
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            childAspectRatio: 0.52,
            crossAxisSpacing: 14,
            mainAxisSpacing: 18,
          ),
          itemCount: resto.length,
          itemBuilder: (context, i) => _buildCard(resto[i], i + 2),
        ),
      ],
    );
  }

  /// O filme grande do topo.
  Widget _buildDestaque(Movie filme) {
    return GestureDetector(
      onTap: () => _abrir(filme),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Hero(
              tag: filme.id.toString(),
              child: PosterFilme(
                url: filme.posterUrl,
                titulo: filme.title,
                id: filme.id,
                altura: 320,
                largura: double.infinity,
                raio: 18,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xE6110E1A)],
                    stops: [0.35, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Rotulo('Em destaque'),
                  const SizedBox(height: 6),
                  Text(
                    filme.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Fontes.titulo(tamanho: 26, peso: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    filme.overview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: Cores.textoFraco,
                    ),
                  ),
                  const SizedBox(height: 10),
                  NotaEstrela(
                    texto: filme.voteAverage.toStringAsFixed(1),
                    sufixo: filme.year,
                    tamanho: 14,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(Movie filme, int posicao) {
    return GestureDetector(
      onTap: () => _abrir(filme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Hero(
                    tag: filme.id.toString(),
                    child: PosterFilme(
                      url: filme.posterUrl,
                      titulo: filme.title,
                      id: filme.id,
                    ),
                  ),
                ),
                // O número grande do protótipo, em itálico, bem apagado.
                Positioned(
                  right: 6,
                  top: 4,
                  child: Text(
                    '$posicao',
                    style: Fontes.titulo(
                      tamanho: 56,
                      peso: FontWeight.w700,
                      cor: Colors.white24,
                      italico: true,
                      altura: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            filme.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          NotaEstrela(
            texto: filme.voteAverage.toStringAsFixed(1),
            sufixo: filme.year,
            tamanho: 12,
          ),
        ],
      ),
    );
  }

  void _abrir(Movie filme) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MovieDetailsPage(movie: filme)),
    );
  }

  /// Confirmação antes de sair da conta.
  ///
  /// Por enquanto só volta para o Login. Quando a autenticação do Bloco A
  /// entrar, é aqui que o `signOut()` será chamado antes de navegar.
  Future<void> _confirmarSaida() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text(
          'Sair da conta',
          style: Fontes.titulo(tamanho: 21, peso: FontWeight.w600),
        ),
        content: const Text(
          'Você vai voltar para a tela de entrada. Seu diário continua salvo.',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (confirmou != true || !mounted) return;

    // Limpa a pilha: depois de sair, o botão de voltar não pode trazer
    // o usuário de volta para dentro do app.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (rota) => false,
    );
  }
}

