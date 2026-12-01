import '../models/registro_diario.dart';
import '../services/diario_service.dart';

class DiarioRepository {
  final DiarioService _service;

  DiarioRepository({DiarioService? service})
      : _service = service ?? DiarioService();

  Future<List<RegistroDiario>> obterTodos() {
    return _service.listarRegistros();
  }

  Future<RegistroDiario> salvar(RegistroDiario registro) {
    return _service.adicionarRegistro(registro);
  }

  Future<RegistroDiario> editar(RegistroDiario registro) {
    return _service.atualizarRegistro(registro);
  }

  Future<void> excluir(String id) {
    return _service.removerRegistro(id);
  }
}