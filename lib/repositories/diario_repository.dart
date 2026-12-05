import '../models/ordem_diario.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';

abstract class DiarioRepository {
  Future<List<RegistroDiario>> listar({
    required TipoRegistro tipo,
    required OrdemDiario ordem,
  });

  Future<List<RegistroDiario>> listarComentariosPublicos();

  Future<RegistroDiario?> buscarPorFilme(int movieId);

  Future<RegistroDiario> adicionar(RegistroDiario registro);

  Future<RegistroDiario> editar(RegistroDiario registro);

  Future<void> excluir(String id);
}

class DiarioException implements Exception {
  final String mensagem;
  DiarioException(this.mensagem);

  @override
  String toString() => mensagem;
}
