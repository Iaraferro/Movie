import 'package:flutter/foundation.dart';
import '../models/registro_diario.dart';
import '../repositories/diario_repository.dart';
import 'view_status.dart';

class RegistroFilmeViewModel extends ChangeNotifier {
  final DiarioRepository _repository;

  RegistroFilmeViewModel(this._repository);

  ViewStatus status = ViewStatus.inicial;
  RegistroDiario? registro;
  String mensagemErro = '';

  bool get estaNoDiario => registro != null;

  bool get verificando =>
      status == ViewStatus.inicial || status == ViewStatus.carregando;

  Future<void> carregar(int movieId) async {
    status = ViewStatus.carregando;
    notifyListeners();

    try {
      registro = await _repository.buscarPorFilme(movieId);
      status = registro == null ? ViewStatus.vazio : ViewStatus.sucesso;
    } catch (e) {
      registro = null;
      status = ViewStatus.erro;
      mensagemErro = e.toString();
    }

    notifyListeners();
  }
}
