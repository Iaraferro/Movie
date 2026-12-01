import 'package:flutter/foundation.dart';
import '../models/ordem_diario.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';
import '../repositories/diario_repository.dart';
import 'view_status.dart';

/// Estado da tela do diário. Não conhece nenhum widget: a View só lê
/// estes campos e chama estes métodos.
class DiarioViewModel extends ChangeNotifier {
  final DiarioRepository _repository;

  DiarioViewModel(this._repository);

  ViewStatus status = ViewStatus.inicial;
  TipoRegistro tipo = TipoRegistro.assistido;
  OrdemDiario ordem = OrdemDiario.recentes;
  List<RegistroDiario> registros = [];
  String mensagemErro = '';

  /// Fica true enquanto salva ou exclui, para a tela travar o botão
  /// e não deixar o usuário salvar duas vezes.
  bool ocupado = false;

  Future<void> carregar() async {
    final tipoPedido = tipo;
    final ordemPedida = ordem;

    status = ViewStatus.carregando;
    notifyListeners();

    try {
      final resultado = await _repository.listar(
        tipo: tipoPedido,
        ordem: ordemPedida,
      );

      // Se o usuário trocou de aba ou de ordem enquanto carregava, esta
      // resposta ficou velha: ignora para não sobrescrever a lista nova.
      if (tipoPedido != tipo || ordemPedida != ordem) return;

      registros = resultado;
      status = registros.isEmpty ? ViewStatus.vazio : ViewStatus.sucesso;
    } catch (e) {
      if (tipoPedido != tipo || ordemPedida != ordem) return;
      status = ViewStatus.erro;
      mensagemErro = e.toString();
    }

    notifyListeners();
  }

  void selecionarTipo(TipoRegistro novo) {
    if (novo == tipo) return;
    tipo = novo;

    // "Maior nota" não existe na aba de nunca assistir.
    if (!OrdemDiario.para(tipo).contains(ordem)) {
      ordem = OrdemDiario.recentes;
    }

    carregar();
  }

  void selecionarOrdem(OrdemDiario nova) {
    if (nova == ordem) return;
    ordem = nova;
    carregar();
  }

  /// Cria (quando o id está vazio) ou atualiza um registro.
  /// Devolve true se deu certo; se não, a mensagem fica em [mensagemErro].
  Future<bool> salvar(RegistroDiario registro) async {
    ocupado = true;
    notifyListeners();

    try {
      if (registro.id.isEmpty) {
        await _repository.adicionar(registro);
      } else {
        await _repository.editar(registro);
      }
      ocupado = false;
      await carregar();
      return true;
    } catch (e) {
      ocupado = false;
      mensagemErro = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> excluir(RegistroDiario registro) async {
    ocupado = true;
    notifyListeners();

    try {
      await _repository.excluir(registro.id);
      ocupado = false;
      await carregar();
      return true;
    } catch (e) {
      ocupado = false;
      mensagemErro = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Usado pelo "Desfazer" do aviso de exclusão: grava o registro de novo.
  /// O id antigo se perde — o banco gera um novo.
  Future<bool> desfazerExclusao(RegistroDiario registro) {
    return salvar(registro.copyWith(id: ''));
  }

  /// Quantidade da aba aberta, para o resumo no topo da tela.
  int get quantidade => registros.length;
}
