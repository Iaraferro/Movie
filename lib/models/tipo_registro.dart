enum TipoRegistro {
  assistido('assistido'),
  nunca('nunca');

  final String valor;
  const TipoRegistro(this.valor);

  static TipoRegistro fromString(String value) {
    return TipoRegistro.values.firstWhere(
      (e) => e.valor == value,
      orElse: () => TipoRegistro.assistido,
    );
  }
}