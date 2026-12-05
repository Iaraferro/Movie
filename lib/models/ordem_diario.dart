import 'tipo_registro.dart';

enum OrdemDiario {
  recentes('Mais recentes', 'data', false),
  maiorNota('Maior nota', 'nota', false),
  titulo('Título (A-Z)', 'titulo', true);

  final String rotulo;
  final String coluna;
  final bool crescente;

  const OrdemDiario(this.rotulo, this.coluna, this.crescente);

  static List<OrdemDiario> para(TipoRegistro tipo) {
    if (tipo == TipoRegistro.nunca) {
      return [OrdemDiario.recentes, OrdemDiario.titulo];
    }
    return values;
  }
}
