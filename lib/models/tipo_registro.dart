enum TipoRegistro {
  assistido('assistido', 'Assistidos', 'Assistido'),
  nunca('nunca', 'Nunca assistir', 'Nunca assistir');

  final String valor;

  final String tituloAba;

  final String titulo;

  const TipoRegistro(this.valor, this.tituloAba, this.titulo);

  static TipoRegistro deTexto(String? valor) {
    return values.firstWhere(
      (tipo) => tipo.valor == valor,
      orElse: () => TipoRegistro.assistido,
    );
  }
}
