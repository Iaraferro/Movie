import 'tipo_registro.dart';

/// Ordenações oferecidas na tela do diário.
///
/// [coluna] e [crescente] existem para o Bloco B passar direto no
/// `.order(coluna, ascending: crescente)` da consulta ao Supabase —
/// a ordenação acontece no banco, não na lista em Dart.
enum OrdemDiario {
  recentes('Mais recentes', 'criado_em', false),
  maiorNota('Maior nota', 'nota', false),
  titulo('Título (A-Z)', 'titulo', true);

  final String rotulo;
  final String coluna;
  final bool crescente;

  const OrdemDiario(this.rotulo, this.coluna, this.crescente);

  /// Na aba "Nunca assistir" não existe nota, então essa ordem some.
  static List<OrdemDiario> para(TipoRegistro tipo) {
    if (tipo == TipoRegistro.nunca) {
      return [OrdemDiario.recentes, OrdemDiario.titulo];
    }
    return values;
  }
}
