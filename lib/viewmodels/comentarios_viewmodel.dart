import 'package:flutter/foundation.dart';
import '../models/registro_diario.dart';
import '../repositories/diario_repository.dart';
import 'view_status.dart';

class ComentariosViewModel extends ChangeNotifier {
  final DiarioRepository _repository;

  ComentariosViewModel(this._repository);

  ViewStatus status = ViewStatus.inicial;
  List<RegistroDiario> registros = [];
  String mensagemErro = '';

  Future<void> carregar() async {
    status = ViewStatus.carregando;
    notifyListeners();

    try {
      registros = await _repository.listarComentariosPublicos();
      status = registros.isEmpty ? ViewStatus.vazio : ViewStatus.sucesso;
    } catch (e) {
      status = ViewStatus.erro;
      mensagemErro = e.toString();
    }

    notifyListeners();
  }

  int get quantidade => registros.length;
}
