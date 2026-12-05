import '../models/ordem_diario.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';
import '../services/diario_service.dart';
import 'diario_repository.dart';

class SupabaseDiarioRepository implements DiarioRepository {
  final DiarioService _service;

  SupabaseDiarioRepository({DiarioService? service})
      : _service = service ?? DiarioService();

  @override
  Future<List<RegistroDiario>> listar({
    required TipoRegistro tipo,
    required OrdemDiario ordem,
  }) {
    return _tentar(
      () => _service.listarRegistros(tipo: tipo, ordem: ordem),
      'Não foi possível abrir o seu diário.',
    );
  }

  @override
  Future<List<RegistroDiario>> listarComentariosPublicos() {
    return _tentar(
      _service.listarComentariosPublicos,
      'Não foi possível carregar os comentários.',
    );
  }

  @override
  Future<RegistroDiario?> buscarPorFilme(int movieId) {
    return _tentar(
      () => _service.buscarPorFilme(movieId),
      'Não foi possível verificar o seu diário.',
    );
  }

  @override
  Future<RegistroDiario> adicionar(RegistroDiario registro) {
    return _tentar(
      () => _service.adicionarRegistro(registro),
      'Não foi possível salvar o registro.',
    );
  }

  @override
  Future<RegistroDiario> editar(RegistroDiario registro) {
    return _tentar(
      () => _service.atualizarRegistro(registro),
      'Não foi possível salvar as alterações.',
    );
  }

  @override
  Future<void> excluir(String id) {
    return _tentar(
      () => _service.removerRegistro(id),
      'Não foi possível excluir o registro.',
    );
  }

  Future<T> _tentar<T>(Future<T> Function() acao, String mensagem) async {
    try {
      return await acao();
    } on DiarioException {
      rethrow;
    } catch (_) {
      throw DiarioException(mensagem);
    }
  }
}
