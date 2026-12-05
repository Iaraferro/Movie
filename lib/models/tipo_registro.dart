/// Os dois tipos de registro do diário.
///
/// O [valor] é o que vai na coluna `tipo` da tabela do Supabase: é por ele
/// que o Bloco B filtra a consulta (`.eq('tipo', ...)`).
enum TipoRegistro {
  assistido('assistido', 'Assistidos', 'Assistido'),
  nunca('nunca', 'Nunca assistir', 'Nunca assistir');

  /// Valor gravado no banco.
  final String valor;

  /// Texto da aba na tela do diário.
  final String tituloAba;

  /// Texto usado em botões e títulos no singular.
  final String titulo;

  const TipoRegistro(this.valor, this.tituloAba, this.titulo);

  /// Converte o texto vindo do banco. Se vier algo inesperado, assume
  /// "assistido" em vez de quebrar a tela.
  static TipoRegistro deTexto(String? valor) {
    return values.firstWhere(
      (tipo) => tipo.valor == valor,
      orElse: () => TipoRegistro.assistido,
    );
  }
}
