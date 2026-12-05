import '../models/ordem_diario.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';
import 'diario_repository.dart';

/// Diário de mentira, guardado só na memória do app.
///
/// Serve para a tela ficar pronta antes do Supabase existir: tudo funciona
/// (criar, listar, editar, excluir), mas some quando o app fecha.
///
/// APAGAR este arquivo quando o Bloco B entregar o repositório de verdade.
class FakeDiarioRepository implements DiarioRepository {
  final List<RegistroDiario> _registros = [];
  int _proximoId = 1;

  /// Atraso de mentira só para dar para ver o estado "carregando" na tela.
  static const _demora = Duration(milliseconds: 400);

  FakeDiarioRepository({bool comExemplos = true}) {
    if (comExemplos) _semear();
  }

  void _semear() {
    final hoje = DateTime.now();
    _registros.addAll([
      RegistroDiario(
        id: '${_proximoId++}',
        movieId: 27205,
        titulo: 'A Origem',
        posterPath: '/8IB2e4r4oVhHnANbnm7O3Tj6tF8.jpg',
        tipo: TipoRegistro.assistido,
        nota: 9,
        comentario: 'Assisti de novo e continua me pegando no fim.',
        criadoEm: hoje.subtract(const Duration(days: 2)),
      ),
      RegistroDiario(
        id: '${_proximoId++}',
        movieId: 19995,
        titulo: 'Avatar',
        posterPath: '/kyeqWdyUXW608qlYkRqosgbbJyK.jpg',
        tipo: TipoRegistro.assistido,
        nota: 7,
        criadoEm: hoje.subtract(const Duration(days: 9)),
      ),
      RegistroDiario(
        id: '${_proximoId++}',
        movieId: 10140,
        titulo: 'As Crônicas de Nárnia',
        posterPath: null,
        tipo: TipoRegistro.nunca,
        motivo: 'Já tentei três vezes e durmo sempre no mesmo ponto.',
        criadoEm: hoje.subtract(const Duration(days: 1)),
      ),
    ]);
  }

  @override
  Future<List<RegistroDiario>> listar({
    required TipoRegistro tipo,
    required OrdemDiario ordem,
  }) async {
    await Future.delayed(_demora);

    final lista = _registros.where((r) => r.tipo == tipo).toList();

    // Imita o que o `.order()` vai fazer no Supabase.
    switch (ordem) {
      case OrdemDiario.recentes:
        lista.sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
      case OrdemDiario.maiorNota:
        lista.sort((a, b) => (b.nota ?? -1).compareTo(a.nota ?? -1));
      case OrdemDiario.titulo:
        lista.sort(
          (a, b) => a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase()),
        );
    }

    return lista;
  }

  @override
  Future<RegistroDiario> adicionar(RegistroDiario registro) async {
    await Future.delayed(_demora);
    final salvo = registro.copyWith(id: '${_proximoId++}');
    _registros.add(salvo);
    return salvo;
  }

  @override
  Future<RegistroDiario> editar(RegistroDiario registro) async {
    await Future.delayed(_demora);
    final posicao = _registros.indexWhere((r) => r.id == registro.id);
    if (posicao == -1) {
      throw DiarioException('Esse registro não existe mais.');
    }
    _registros[posicao] = registro;
    return registro;
  }

  @override
  Future<void> excluir(String id) async {
    await Future.delayed(_demora);
    _registros.removeWhere((r) => r.id == id);
  }
}
