import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';
import '../theme/app_theme.dart';
import '../viewmodels/comentarios_viewmodel.dart';
import '../viewmodels/diario_viewmodel.dart';
import 'cine_widgets.dart';

class DiarioFormPage extends StatefulWidget {
  final Movie? filme;
  final RegistroDiario? registro;
  final TipoRegistro tipoInicial;

  const DiarioFormPage.novo({
    super.key,
    required Movie this.filme,
    required this.tipoInicial,
  }) : registro = null;

  DiarioFormPage.editar({
    super.key,
    required RegistroDiario this.registro,
    TipoRegistro? tipo,
  })  : filme = null,
        tipoInicial = tipo ?? registro.tipo;

  bool get ehEdicao => registro != null;

  @override
  State<DiarioFormPage> createState() => _DiarioFormPageState();
}

class _DiarioFormPageState extends State<DiarioFormPage> {
  final _formulario = GlobalKey<FormState>();
  final _comentario = TextEditingController();
  final _comentarioPublico = TextEditingController();
  final _motivo = TextEditingController();

  late TipoRegistro _tipo;
  int _nota = 7;

  static const _limiteComentario = 280;
  static const _limitePublico = 200;
  static const _limiteMotivo = 140;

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
      _comentarioPublico.text = registro.comentarioPublico ?? '';
      _motivo.text = registro.motivo ?? '';
    }
  }

  @override
  void dispose() {
    _comentario.dispose();
    _comentarioPublico.dispose();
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
                  if (_tipo.temNota) ...[
                    _buildNota(),
                    const SizedBox(height: 24),
                    _buildComentario(),
                    const SizedBox(height: 8),
                    _buildComentarioPublico(),
                  ] else if (_tipo.temMotivo)
                    _buildMotivo()
                  else
                    _buildAvisoQuero(),
                  const SizedBox(height: 32),
                  _buildBotaoSalvar(vm.ocupado),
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
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TipoRegistro.values.map((tipo) {
        final selecionado = tipo == _tipo;
        final cor = selecionado ? Cores.roxoEscuro : Cores.texto;

        return ChoiceChip(
          label: Text(tipo.titulo),
          avatar: Icon(iconeDoTipo(tipo), size: 18, color: cor),
          selected: selecionado,
          showCheckmark: false,
          labelStyle: TextStyle(fontWeight: FontWeight.w700, color: cor),
          onSelected: (_) => setState(() => _tipo = tipo),
        );
      }).toList(),
    );
  }

  Widget _buildAvisoQuero() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Cores.borda),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.bookmark_add_outlined, color: Cores.lilas),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'O filme entra na sua lista de Quero assistir. Depois que '
              'você ver, é só marcar como assistido e dar a nota.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
        labelText: 'Comentário (só você vê)',
        hintText: 'O que você achou?',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildComentarioPublico() {
    return TextFormField(
      controller: _comentarioPublico,
      maxLines: 3,
      maxLength: _limitePublico,
      decoration: const InputDecoration(
        labelText: 'Comentário público (opcional)',
        hintText: 'Uma opinião para quem usa o app',
        helperText: 'Aparece em "O que estão dizendo" para todo mundo logado.',
        helperMaxLines: 2,
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      validator: (valor) {
        final texto = (valor ?? '').trim();
        if (texto.isNotEmpty && texto.length < 3) {
          return 'Escreva um comentário um pouco maior.';
        }
        return null;
      },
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
        const Rotulo('Sugestões rápidas', cor: Cores.textoFraco, tamanho: 10),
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
                    _formulario.currentState?.validate();
                  },
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildBotaoSalvar(bool ocupado) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: ocupado ? null : _salvar,
        icon: ocupado
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.check),
        label: Text(ocupado ? 'Salvando...' : 'Salvar'),
      ),
    );
  }

  String _avisoDeSucesso() {
    if (!widget.ehEdicao) {
      return _tipo == TipoRegistro.quero
          ? 'Adicionado à sua lista.'
          : 'Salvo no seu diário.';
    }
    final antes = widget.registro!.tipo;
    return antes == TipoRegistro.quero && _tipo.temNota
        ? 'Marcado como assistido.'
        : 'Registro atualizado.';
  }

  Future<void> _salvar() async {
    if (!(_formulario.currentState?.validate() ?? false)) return;

    final comentario = _comentario.text.trim();
    final publico = _comentarioPublico.text.trim();
    final motivo = _motivo.text.trim();

    final temNota = _tipo.temNota;
    final temMotivo = _tipo.temMotivo;
    final temComentario = _tipo.temComentario && comentario.isNotEmpty;
    final temPublico = _tipo.temComentario && publico.isNotEmpty;

    final RegistroDiario paraSalvar;
    if (widget.ehEdicao) {
      paraSalvar = widget.registro!.copyWith(
        tipo: _tipo,
        nota: temNota ? _nota : null,
        comentario: temComentario ? comentario : null,
        comentarioPublico: temPublico ? publico : null,
        motivo: temMotivo ? motivo : null,
        // O copyWith ignora nulo: os "limpar" apagam de verdade.
        limparNota: !temNota,
        limparComentario: !temComentario,
        limparComentarioPublico: !temPublico,
        limparMotivo: !temMotivo,
      );
    } else {
      paraSalvar = RegistroDiario.doFilme(
        widget.filme!,
        tipo: _tipo,
        nota: temNota ? _nota : null,
        comentario: temComentario ? comentario : null,
        comentarioPublico: temPublico ? publico : null,
        motivo: temMotivo ? motivo : null,
      );
    }

    final vm = context.read<DiarioViewModel>();
    final comentarios = context.read<ComentariosViewModel>();
    final avisos = ScaffoldMessenger.of(context);
    final navegacao = Navigator.of(context);

    final deuCerto = await vm.salvar(paraSalvar);

    if (!deuCerto) {
      avisos.showSnackBar(SnackBar(content: Text(vm.mensagemErro)));
      return;
    }

    if (temPublico) await comentarios.carregar();

    navegacao.pop();
    avisos.showSnackBar(SnackBar(content: Text(_avisoDeSucesso())));
  }
}
