import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';
import '../theme/app_theme.dart';
import '../viewmodels/diario_viewmodel.dart';
import 'cine_widgets.dart';

/// Formulário do diário. Serve para criar (a partir de um filme do TMDB)
/// e para editar um registro que já existe.
///
/// Os campos mudam conforme o tipo escolhido: "assistido" pede nota e
/// aceita comentário; "nunca assistir" não tem nota e exige o motivo.
class DiarioFormPage extends StatefulWidget {
  /// Filme do TMDB, quando é um registro novo.
  final Movie? filme;

  /// Registro já salvo, quando é edição.
  final RegistroDiario? registro;

  final TipoRegistro tipoInicial;

  const DiarioFormPage.novo({
    super.key,
    required Movie this.filme,
    required this.tipoInicial,
  }) : registro = null;

  DiarioFormPage.editar({super.key, required RegistroDiario this.registro})
      : filme = null,
        tipoInicial = registro.tipo;

  bool get ehEdicao => registro != null;

  @override
  State<DiarioFormPage> createState() => _DiarioFormPageState();
}

class _DiarioFormPageState extends State<DiarioFormPage> {
  final _formulario = GlobalKey<FormState>();
  final _comentario = TextEditingController();
  final _motivo = TextEditingController();

  late TipoRegistro _tipo;
  int _nota = 7;

  static const _limiteComentario = 280;
  static const _limiteMotivo = 140;

  /// Atalhos para o campo de motivo, para não começar com a tela em branco.
  static const _sugestoes = [
    'Não curto o gênero',
    'Já tomei spoiler',
    'Longo demais',
    'Não me interessa o elenco',
  ];

  @override
  void initState() {
    super.initState();
    _tipo = widget.tipoInicial;

    final registro = widget.registro;
    if (registro != null) {
      _nota = registro.nota ?? 7;
      _comentario.text = registro.comentario ?? '';
      _motivo.text = registro.motivo ?? '';
    }
  }

  @override
  void dispose() {
    _comentario.dispose();
    _motivo.dispose();
    super.dispose();
  }

  String get _titulo => widget.registro?.titulo ?? widget.filme?.title ?? '';

  String get _posterUrl =>
      widget.registro?.posterUrl ?? widget.filme?.posterUrl ?? '';

  int get _movieId => widget.registro?.movieId ?? widget.filme?.id ?? 0;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DiarioViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ehEdicao ? 'Editar registro' : 'Novo registro'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            // Em tela larga o formulário para de esticar e fica legível.
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formulario,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCabecalho(),
                  const SizedBox(height: 24),
                  const Text(
                    'Como você quer registrar?',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  _buildEscolhaTipo(),
                  const SizedBox(height: 24),
                  if (_tipo == TipoRegistro.assistido) ...[
                    _buildNota(),
                    const SizedBox(height: 24),
                    _buildComentario(),
                  ] else
                    _buildMotivo(),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: vm.ocupado ? null : _salvar,
                      icon: vm.ocupado
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(vm.ocupado ? 'Salvando...' : 'Salvar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCabecalho() {
    return Row(
      children: [
        PosterFilme(
          url: _posterUrl,
          titulo: _titulo,
          id: _movieId,
          largura: 58,
          altura: 87,
          raio: 10,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Rotulo('Registrando', cor: Cores.textoFraco, tamanho: 10),
              const SizedBox(height: 4),
              Text(
                _titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Fontes.titulo(tamanho: 20, peso: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEscolhaTipo() {
    return SegmentedButton<TipoRegistro>(
      segments: TipoRegistro.values
          .map(
            (tipo) => ButtonSegment(
              value: tipo,
              label: Text(tipo.titulo),
              icon: Icon(
                tipo == TipoRegistro.assistido
                    ? Icons.visibility
                    : Icons.block,
                size: 18,
              ),
            ),
          )
          .toList(),
      selected: {_tipo},
      onSelectionChanged: (escolha) {
        setState(() => _tipo = escolha.first);
      },
    );
  }

  Widget _buildNota() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Sua nota',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Text(
              '$_nota / 10',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Slider(
          value: _nota.toDouble(),
          min: 0,
          max: 10,
          divisions: 10,
          label: '$_nota',
          onChanged: (valor) => setState(() => _nota = valor.round()),
        ),
      ],
    );
  }

  Widget _buildComentario() {
    return TextFormField(
      controller: _comentario,
      maxLines: 4,
      maxLength: _limiteComentario,
      textInputAction: TextInputAction.newline,
      decoration: const InputDecoration(
        labelText: 'Comentário (opcional)',
        hintText: 'O que você achou?',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildMotivo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _motivo,
          maxLines: 3,
          maxLength: _limiteMotivo,
          decoration: const InputDecoration(
            labelText: 'Motivo *',
            hintText: 'Por que você não quer assistir?',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
          validator: (valor) {
            final texto = (valor ?? '').trim();
            if (texto.isEmpty) return 'Escreva o motivo.';
            if (texto.length < 3) return 'Escreva um motivo um pouco maior.';
            return null;
          },
        ),
        const SizedBox(height: 8),
        const Rotulo(
          'Sugestões rápidas',
          cor: Cores.textoFraco,
          tamanho: 10,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _sugestoes
              .map(
                (texto) => ActionChip(
                  label: Text(texto),
                  onPressed: () {
                    setState(() => _motivo.text = texto);
                    // Revalida para o erro sumir assim que a sugestão entra.
                    _formulario.currentState?.validate();
                  },
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Future<void> _salvar() async {
    if (!(_formulario.currentState?.validate() ?? false)) return;

    final comentario = _comentario.text.trim();
    final motivo = _motivo.text.trim();
    final ehAssistido = _tipo == TipoRegistro.assistido;

    final RegistroDiario paraSalvar;
    if (widget.ehEdicao) {
      paraSalvar = widget.registro!.copyWith(
        tipo: _tipo,
        nota: ehAssistido ? _nota : null,
        comentario: ehAssistido && comentario.isNotEmpty ? comentario : null,
        motivo: ehAssistido ? null : motivo,
        // O copyWith ignora nulo, então os "limpar" existem para apagar de
        // verdade o que não pertence ao tipo escolhido.
        limparNota: !ehAssistido,
        limparComentario: !ehAssistido || comentario.isEmpty,
        limparMotivo: ehAssistido,
      );
    } else {
      paraSalvar = RegistroDiario.doFilme(
        widget.filme!,
        tipo: _tipo,
        nota: ehAssistido ? _nota : null,
        comentario: ehAssistido && comentario.isNotEmpty ? comentario : null,
        motivo: ehAssistido ? null : motivo,
      );
    }

    final vm = context.read<DiarioViewModel>();
    final avisos = ScaffoldMessenger.of(context);
    final navegacao = Navigator.of(context);

    final deuCerto = await vm.salvar(paraSalvar);

    if (!deuCerto) {
      avisos.showSnackBar(SnackBar(content: Text(vm.mensagemErro)));
      return;
    }

    navegacao.pop();
    avisos.showSnackBar(
      SnackBar(
        content: Text(
          widget.ehEdicao ? 'Registro atualizado.' : 'Salvo no seu diário.',
        ),
      ),
    );
  }
}
