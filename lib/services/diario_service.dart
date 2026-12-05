import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/ordem_diario.dart';
import '../models/registro_diario.dart';
import '../models/tipo_registro.dart';

class DiarioService {
  final SupabaseClient _client;

  static const String _tabela = 'diario';

  DiarioService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  String get _userId {
    final usuario = _client.auth.currentUser;
    if (usuario == null) {
      throw Exception('Usuário não autenticado.');
    }
    return usuario.id;
  }

  Future<List<RegistroDiario>> listarRegistros({
    required TipoRegistro tipo,
    required OrdemDiario ordem,
  }) async {
    final resposta = await _client
        .from(_tabela)
        .select()
        .eq('user_id', _userId)
        .eq('tipo', tipo.valor)
        .order(ordem.coluna, ascending: ordem.crescente);

    return _converter(resposta);
  }

  Future<List<RegistroDiario>> listarComentariosPublicos() async {
    final resposta = await _client
        .from(_tabela)
        .select()
        .eq('tipo', TipoRegistro.assistido.valor)
        .not('comentario_publico', 'is', null)
        .order('data', ascending: false);

    return _converter(resposta);
  }

  Future<RegistroDiario?> buscarPorFilme(int movieId) async {
    final resposta = await _client
        .from(_tabela)
        .select()
        .eq('user_id', _userId)
        .eq('movie_id', movieId)
        .order('data', ascending: false)
        .limit(1)
        .maybeSingle();

    if (resposta == null) return null;
    return RegistroDiario.fromJson(resposta);
  }

  Future<RegistroDiario> adicionarRegistro(RegistroDiario registro) async {
    final dados = registro.toJson();
    dados['user_id'] = _userId;

    final resposta =
        await _client.from(_tabela).insert(dados).select().single();

    return RegistroDiario.fromJson(resposta);
  }

  Future<RegistroDiario> atualizarRegistro(RegistroDiario registro) async {
    if (registro.id.isEmpty) {
      throw Exception('Registro sem id não pode ser atualizado.');
    }

    final resposta = await _client
        .from(_tabela)
        .update(registro.toJson())
        .eq('id', registro.id)
        .eq('user_id', _userId)
        .select()
        .single();

    return RegistroDiario.fromJson(resposta);
  }

  Future<void> removerRegistro(String id) async {
    await _client
        .from(_tabela)
        .delete()
        .eq('id', id)
        .eq('user_id', _userId);
  }

  List<RegistroDiario> _converter(dynamic resposta) {
    return (resposta as List)
        .map((item) => RegistroDiario.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
