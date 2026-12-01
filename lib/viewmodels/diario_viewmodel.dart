import 'package:flutter/foundation.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';
import '../repositories/diario_repository.dart';

class DiarioViewModel extends ChangeNotifier {
  final DiarioRepository _repository;

  DiarioViewModel({DiarioRepository? repository})
      : _repository = repository ?? DiarioRepository();

  List<RegistroDiario> _registros = [];
  bool _carregando = false;
  String? _erro;
  TipoRegistro? _filtroTipo;

  List<RegistroDiario> get registros {
    if (_filtroTipo == null) return List.unmodifiable(_registros);
    return _registros.where((r) => r.tipo == _filtroTipo).toList();
  }

  List<RegistroDiario> get assistidos =>
      _registros.where((r) => r.tipo == TipoRegistro.assistido).toList();

  List<RegistroDiario> get nuncaAssistidos =>
      _registros.where((r) => r.tipo == TipoRegistro.nunca).toList();

  bool get carregando => _carregando;
  String? get erro => _erro;
  TipoRegistro? get filtroTipo => _filtroTipo;

  void definirFiltro(TipoRegistro? tipo) {
    _filtroTipo = tipo;
    notifyListeners();
  }

  RegistroDiario? buscarPorMovieId(int movieId) {
    try {
      return _registros.firstWhere((r) => r.movieId == movieId);
    } catch (_) {
      return null;
    }
  }

  Future<void> carregarDiario() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _registros = await _repository.obterTodos();
    } catch (e) {
      _erro = 'Erro ao carregar diário: $e';
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> registrarFilme({
    required int movieId,
    required String titulo,
    String? posterPath,
    required TipoRegistro tipo,
    double? nota,
    String? comentario,
    DateTime? data,
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final novo = RegistroDiario(
        userId: '',
        movieId: movieId,
        titulo: titulo,
        posterPath: posterPath,
        tipo: tipo,
        nota: tipo == TipoRegistro.nunca ? null : nota,
        comentario: comentario,
        data: data,
      );

      final salvo = await _repository.salvar(novo);
      _registros.insert(0, salvo);
      return true;
    } catch (e) {
      _erro = 'Erro ao salvar registro: $e';
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> atualizarRegistro(RegistroDiario registro) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final atualizado = await _repository.editar(registro);
      final index = _registros.indexWhere((r) => r.id == atualizado.id);
      if (index != -1) {
        _registros[index] = atualizado;
      }
      return true;
    } catch (e) {
      _erro = 'Erro ao atualizar registro: $e';
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> excluirRegistro(String id) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      await _repository.excluir(id);
      _registros.removeWhere((r) => r.id == id);
      return true;
    } catch (e) {
      _erro = 'Erro ao remover registro: $e';
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}