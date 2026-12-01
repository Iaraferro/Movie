import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/registro_diario.dart';

class DiarioService {
  final SupabaseClient _client = Supabase.instance.client;
  static const String _tabela = 'diario';

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('Usuário não autenticado.');
    }
    return user.id;
  }

  Future<List<RegistroDiario>> listarRegistros() async {
    final response = await _client
        .from(_tabela)
        .select()
        .eq('user_id', _userId)
        .order('data', ascending: false);

    return (response as List)
        .map((item) => RegistroDiario.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<RegistroDiario> adicionarRegistro(RegistroDiario registro) async {
    final dados = registro.copyWith(userId: _userId).toMap();
    dados.remove('id');

    final response = await _client
        .from(_tabela)
        .insert(dados)
        .select()
        .single();

    return RegistroDiario.fromMap(response);
  }

  Future<RegistroDiario> atualizarRegistro(RegistroDiario registro) async {
    if (registro.id == null) {
      throw Exception('ID do registro é obrigatório para atualização.');
    }

    final dados = registro.copyWith(userId: _userId).toMap();
    dados.remove('id');
    dados.remove('user_id');

    final response = await _client
        .from(_tabela)
        .update(dados)
        .eq('id', registro.id!)
        .eq('user_id', _userId)
        .select()
        .single();

    return RegistroDiario.fromMap(response);
  }

  Future<void> removerRegistro(String id) async {
    await _client
        .from(_tabela)
        .delete()
        .eq('id', id)
        .eq('user_id', _userId);
  }
}