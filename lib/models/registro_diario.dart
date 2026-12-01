import 'tipo_registro.dart';

class RegistroDiario {
  final String? id;
  final String userId;
  final int movieId;
  final String titulo;
  final String? posterPath;
  final TipoRegistro tipo;
  final double? nota;
  final String? comentario;
  final DateTime data;

  RegistroDiario({
    this.id,
    required this.userId,
    required this.movieId,
    required this.titulo,
    this.posterPath,
    required this.tipo,
    this.nota,
    this.comentario,
    DateTime? data,
  }) : data = data ?? DateTime.now();

  factory RegistroDiario.fromMap(Map<String, dynamic> map) {
    return RegistroDiario(
      id: map['id'] as String?,
      userId: map['user_id'] as String,
      movieId: (map['movie_id'] as num).toInt(),
      titulo: map['titulo'] as String,
      posterPath: map['poster_path'] as String?,
      tipo: TipoRegistro.fromString(map['tipo'] as String),
      nota: map['nota'] != null ? (map['nota'] as num).toDouble() : null,
      comentario: map['comentario'] as String?,
      data: map['data'] != null
          ? DateTime.parse(map['data'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'movie_id': movieId,
      'titulo': titulo,
      'poster_path': posterPath,
      'tipo': tipo.valor,
      'nota': tipo == TipoRegistro.nunca ? null : nota,
      'comentario': comentario,
      'data': data.toIso8601String(),
    };
  }

  RegistroDiario copyWith({
    String? id,
    String? userId,
    int? movieId,
    String? titulo,
    String? posterPath,
    TipoRegistro? tipo,
    double? nota,
    String? comentario,
    DateTime? data,
  }) {
    return RegistroDiario(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      movieId: movieId ?? this.movieId,
      titulo: titulo ?? this.titulo,
      posterPath: posterPath ?? this.posterPath,
      tipo: tipo ?? this.tipo,
      nota: nota ?? this.nota,
      comentario: comentario ?? this.comentario,
      data: data ?? this.data,
    );
  }
}