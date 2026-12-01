import '../models/ordem_diario.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';

/// O contrato do diário: é só isto que o ViewModel conhece.
///
/// Hoje quem implementa é o [FakeDiarioRepository] (lista em memória).
/// Quando o Bloco B entregar o Supabase, basta criar um
/// `SupabaseDiarioRepository` com estes mesmos quatro métodos e trocar a
/// linha do `main.dart`. Nenhuma tela muda.
abstract class DiarioRepository {
  /// O [tipo] é o filtro e a [ordem] é a ordenação — os dois precisam ir
  /// na consulta ao banco (`.eq` e `.order`), não na lista em Dart.
  Future<List<RegistroDiario>> listar({
    required TipoRegistro tipo,
    required OrdemDiario ordem,
  });

  /// Devolve o registro já com o `id` gerado pelo banco.
  Future<RegistroDiario> adicionar(RegistroDiario registro);

  Future<RegistroDiario> editar(RegistroDiario registro);

  Future<void> excluir(String id);
}

/// Erro com mensagem pronta para a tela, no mesmo espírito do TmdbException.
class DiarioException implements Exception {
  final String mensagem;
  DiarioException(this.mensagem);

  @override
  String toString() => mensagem;
}
