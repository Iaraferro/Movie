import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ordem_diario.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';
import '../theme/app_theme.dart';
import '../viewmodels/diario_viewmodel.dart';
import '../viewmodels/view_status.dart';
import 'cine_widgets.dart';
import 'diario_form_page.dart';
import 'erro_view.dart';

class DiarioPage extends StatefulWidget {
  const DiarioPage({super.key});

  @override
  State<DiarioPage> createState() => _DiarioPageState();
}

class _DiarioPageState extends State<DiarioPage>
    with SingleTickerProviderStateMixin {
  late final TabController _abas;

  @override
  void initState() {
    super.initState();
    _abas = TabController(
      length: TipoRegistro.values.length,
      initialIndex: TipoRegistro.values.indexOf(
        context.read<DiarioViewModel>().tipo,
      ),
      vsync: this,
    );
    _abas.addListener(() {
      if (_abas.indexIsChanging) return;
      context
          .read<DiarioViewModel>()
          .selecionarTipo(TipoRegistro.values[_abas.index]);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiarioViewModel>().carregar();
    });
  }

  @override
  void dispose() {
    _abas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DiarioViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Meu diário',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _abas,
          tabs: TipoRegistro.values
              .map((tipo) => Tab(text: tipo.tituloAba))
              .toList(),
        ),
      ),
      body: Column(
        children: [
          _buildResumo(vm),
          Expanded(child: _buildCorpo(vm)),
        ],
      ),
    );
  }

  Widget _buildResumo(DiarioViewModel vm) {
    final mostrarContagem = vm.status == ViewStatus.sucesso;
    final plural = vm.quantidade == 1 ? 'filme' : 'filmes';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              mostrarContagem ? '${vm.quantidade} $plural' : '',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          PopupMenuButton<OrdemDiario>(
            initialValue: vm.ordem,
            onSelected: vm.selecionarOrdem,
            itemBuilder: (_) => OrdemDiario.para(vm.tipo)
                .map(
                  (ordem) => PopupMenuItem(
                    value: ordem,
                    child: Text(ordem.rotulo),
                  ),
                )
                .toList(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.sort, size: 18),
                const SizedBox(width: 6),
                Text(vm.ordem.rotulo, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorpo(DiarioViewModel vm) {
    switch (vm.status) {
      case ViewStatus.inicial:
      case ViewStatus.carregando:
        return const CarregandoView();
      case ViewStatus.vazio:
        return _buildVazio(vm.tipo);
      case ViewStatus.erro:
        return ErroView(
          mensagem: vm.mensagemErro,
          onTentarNovamente: vm.carregar,
        );
      case ViewStatus.sucesso:
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: vm.registros.length,
          itemBuilder: (context, i) => _buildCard(vm, vm.registros[i]),
        );
    }
  }

  Widget _buildVazio(TipoRegistro tipo) {
    final (texto, dica) = switch (tipo) {
      TipoRegistro.quero => (
          'Nenhum filme na sua lista para ver depois.',
          'Abra um filme e salve em "Quero assistir".',
        ),
      TipoRegistro.assistido => (
          'Você ainda não registrou nenhum filme assistido.',
          'Abra um filme e use o botão do diário para começar.',
        ),
      TipoRegistro.nunca => (
          'Nenhum filme na lista de nunca assistir.',
          'Abra um filme e use o botão do diário para começar.',
        ),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.movie_outlined, size: 52, color: Cores.borda),
            const SizedBox(height: 14),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: Fontes.titulo(tamanho: 19, peso: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              dica,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Cores.textoFraco),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(DiarioViewModel vm, RegistroDiario registro) {
    final cores = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                        style: Fontes.titulo(
                          tamanho: 18,
                          peso: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _buildSelo(registro, cores),
                      if (registro.descricao != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          registro.descricao!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ],
                      if (registro.comentarioPublico != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.forum_outlined,
                              size: 14,
                              color: Cores.lilas,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                registro.comentarioPublico!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: Cores.lilas,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        registro.dataTexto,
                        style: TextStyle(
                          fontSize: 11,
                          color: cores.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 4,
                children: [
                  if (registro.tipo == TipoRegistro.quero)
                    TextButton.icon(
                      onPressed: vm.ocupado
                          ? null
                          : () => _editar(registro, TipoRegistro.assistido),
                      icon: const Icon(Icons.visibility, size: 18),
                      label: const Text('Já assisti'),
                      style: TextButton.styleFrom(
                        foregroundColor: Cores.lilas,
                      ),
                    ),
                  TextButton.icon(
                    onPressed: vm.ocupado ? null : () => _editar(registro),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Editar'),
                  ),
                  TextButton.icon(
                    onPressed:
                        vm.ocupado ? null : () => _confirmarExclusao(registro),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Excluir'),
                    style: TextButton.styleFrom(foregroundColor: cores.error),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelo(RegistroDiario registro, ColorScheme cores) {
    return switch (registro.tipo) {
      TipoRegistro.nunca => _buildEtiqueta('NÃO VOU VER', cores.error),
      TipoRegistro.quero => _buildEtiqueta('QUERO VER', Cores.lilas),
      TipoRegistro.assistido => NotaEstrela(
          texto: '${registro.nota ?? 0}/10',
        ),
    };
  }

  Widget _buildEtiqueta(String texto, Color cor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: cor),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 10,
          letterSpacing: 1,
          fontWeight: FontWeight.bold,
          color: cor,
        ),
      ),
    );
  }

  Future<void> _editar(RegistroDiario registro, [TipoRegistro? tipo]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiarioFormPage.editar(registro: registro, tipo: tipo),
      ),
    );
  }

  Future<void> _confirmarExclusao(RegistroDiario registro) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Excluir registro'),
        content: Text(
          'Tirar "${registro.titulo}" do seu diário?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmou != true || !mounted) return;

    final vm = context.read<DiarioViewModel>();
    final avisos = ScaffoldMessenger.of(context);
    final deuCerto = await vm.excluir(registro);

    avisos.hideCurrentSnackBar();
    avisos.showSnackBar(
      SnackBar(
        content: Text(deuCerto ? 'Registro excluído.' : vm.mensagemErro),
        action: deuCerto
            ? SnackBarAction(
                label: 'Desfazer',
                onPressed: () => vm.desfazerExclusao(registro),
              )
            : null,
      ),
    );
  }
}
