enum TipoRegistro {
  quero('quero', 'Quero ver', 'Quero assistir'),
  assistido('assistido', 'Assistidos', 'Assistido'),
  nunca('nunca', 'Nunca ver', 'Nunca assistir');

  final String valor;

  final String tituloAba;

  final String titulo;

  const TipoRegistro(this.valor, this.tituloAba, this.titulo);

  bool get temNota => this == TipoRegistro.assistido;

  bool get temComentario => this == TipoRegistro.assistido;

  bool get temMotivo => this == TipoRegistro.nunca;

  static TipoRegistro deTexto(String? valor) {
    return values.firstWhere(
      (tipo) => tipo.valor == valor,
      orElse: () => TipoRegistro.assistido,
    );
  }
}
