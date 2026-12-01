import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';
import '../viewmodels/diario_viewmodel.dart';

class DiarioPage extends StatefulWidget {
  const DiarioPage({super.key});

  @override
  State<DiarioPage> createState() => _DiarioPageState();
}

class _DiarioPageState extends State<DiarioPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DiarioViewModel>().carregarDiario();
      }
    });
  }

  Future<void> _abrirFormulario({RegistroDiario? existente}) async {
    final tituloController = TextEditingController(
      text: existente?.titulo ?? '',
    );
    final movieIdController = TextEditingController(
      text: existente?.movieId.toString() ?? '',
    );
    final notaController = TextEditingController(
      text: existente?.nota?.toString() ?? '',
    );
    final comentarioController = TextEditingController(
      text: existente?.comentario ?? '',
    );
    TipoRegistro tipoSelecionado = existente?.tipo ?? TipoRegistro.assistido;

    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              title: Text(
                existente == null ? 'Novo registro no diário' : 'Editar registro',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: tituloController,
                      decoration: const InputDecoration(
                        labelText: 'Título do filme',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: movieIdController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'ID do filme (TMDB)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<TipoRegistro>(
                      value: tipoSelecionado,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const [
                        DropdownMenuItem(
                          value: TipoRegistro.assistido,
                          child: Text('Assistido'),
                        ),
                        DropdownMenuItem(
                          value: TipoRegistro.nunca,
                          child: Text('Nunca assistido'),
                        ),
                      ],
                      onChanged: (valor) {
                        if (valor != null) {
                          setModalState(() => tipoSelecionado = valor);
                        }
                      },
                    ),
                    if (tipoSelecionado == TipoRegistro.assistido) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: notaController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Nota (ex: 8.5)',
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    TextField(
                      controller: comentarioController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Comentário (opcional)',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () async {
                    final titulo = tituloController.text.trim();
                    final movieId = int.tryParse(movieIdController.text.trim());
                    if (titulo.isEmpty || movieId == null) return;

                    final nota = tipoSelecionado == TipoRegistro.assistido
                        ? double.tryParse(
                            notaController.text.trim().replaceAll(',', '.'),
                          )
                        : null;
                    final comentario = comentarioController.text.trim().isEmpty
                        ? null
                        : comentarioController.text.trim();

                    final vm = context.read<DiarioViewModel>();
                    bool ok;
                    if (existente == null) {
                      ok = await vm.registrarFilme(
                        movieId: movieId,
                        titulo: titulo,
                        tipo: tipoSelecionado,
                        nota: nota,
                        comentario: comentario,
                      );
                    } else {
                      ok = await vm.atualizarRegistro(
                        existente.copyWith(
                          movieId: movieId,
                          titulo: titulo,
                          tipo: tipoSelecionado,
                          nota: nota,
                          comentario: comentario,
                        ),
                      );
                    }

                    if (ctx.mounted) {
                      Navigator.pop(ctx, ok);
                    }
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (salvou == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diário atualizado com sucesso.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diário de Filmes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<DiarioViewModel>().carregarDiario(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: Consumer<DiarioViewModel>(
        builder: (context, vm, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Todos'),
                      selected: vm.filtroTipo == null,
                      onSelected: (_) => vm.definirFiltro(null),
                    ),
                    ChoiceChip(
                      label: const Text('Assistidos'),
                      selected: vm.filtroTipo == TipoRegistro.assistido,
                      onSelected: (_) =>
                          vm.definirFiltro(TipoRegistro.assistido),
                    ),
                    ChoiceChip(
                      label: const Text('Nunca'),
                      selected: vm.filtroTipo == TipoRegistro.nunca,
                      onSelected: (_) => vm.definirFiltro(TipoRegistro.nunca),
                    ),
                  ],
                ),
              ),
              if (vm.carregando)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (vm.erro != null)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(vm.erro!, textAlign: TextAlign.center),
                    ),
                  ),
                )
              else if (vm.registros.isEmpty)
                const Expanded(
                  child: Center(child: Text('Nenhum registro no diário.')),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: vm.registros.length,
                    itemBuilder: (context, index) {
                      final item = vm.registros[index];
                      final ehAssistido = item.tipo == TipoRegistro.assistido;
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: Icon(
                            ehAssistido
                                ? Icons.check_circle
                                : Icons.visibility_off,
                          ),
                          title: Text(item.titulo),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ehAssistido
                                    ? 'Assistido${item.nota != null ? ' • Nota: ${item.nota}' : ''}'
                                    : 'Nunca assistido',
                              ),
                              if (item.comentario != null &&
                                  item.comentario!.isNotEmpty)
                                Text(item.comentario!),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () =>
                                    _abrirFormulario(existente: item),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () async {
                                  if (item.id != null) {
                                    await vm.excluirRegistro(item.id!);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}