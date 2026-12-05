import 'movie.dart';
import 'tipo_registro.dart';

class RegistroDiario {
  final String id;
  final int movieId;
  final String titulo;
  final String? posterPath;
  final TipoRegistro tipo;
  final int? nota;
  final String? comentario;
  final String? motivo;
  final String? comentarioPublico;
  final DateTime criadoEm;

  RegistroDiario({
    required this.id,
    required this.movieId,
    required this.titulo,
    this.posterPath,
    required this.tipo,
    this.nota,
    this.comentario,
    this.motivo,
    this.comentarioPublico,
    required this.criadoEm,
  });

  factory RegistroDiario.doFilme(
    Movie filme, {
    required TipoRegistro tipo,
    int? nota,
    String? comentario,
    String? motivo,
    String? comentarioPublico,
  }) {
    return RegistroDiario(
      id: '',
      movieId: filme.id,
      titulo: filme.title,
      posterPath: filme.posterPath,
      tipo: tipo,
      nota: nota,
      comentario: comentario,
      motivo: motivo,
      comentarioPublico: comentarioPublico,
      criadoEm: DateTime.now(),
    );
  }

  factory RegistroDiario.fromJson(Map<String, dynamic> json) {
    String? texto(String chave) {
      final valor = json[chave] as String?;
      return (valor == null || valor.trim().isEmpty) ? null : valor;
    }

    final tipo = TipoRegistro.deTexto(json['tipo']);
    final ehNunca = tipo == TipoRegistro.nunca;

    return RegistroDiario(
      id: json['id']?.toString() ?? '',
      movieId: (json['movie_id'] as num?)?.toInt() ?? 0,
      titulo: texto('titulo') ?? 'Sem título',
      posterPath: json['poster_path'] as String?,
      tipo: tipo,
      nota: ehNunca ? null : (json['nota'] as num?)?.round(),
      comentario: ehNunca ? null : texto('comentario'),
      motivo: ehNunca ? texto('motivo') : null,
      comentarioPublico: ehNunca ? null : texto('comentario_publico'),
      criadoEm:
          DateTime.tryParse(json['data']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    final ehNunca = tipo == TipoRegistro.nunca;

    return {
      'movie_id': movieId,
      'titulo': titulo,
      'poster_path': posterPath,
      'tipo': tipo.valor,
      'nota': ehNunca ? null : nota,
      'comentario': ehNunca ? null : comentario,
      'motivo': ehNunca ? motivo : null,
      'comentario_publico': ehNunca ? null : comentarioPublico,
      'data': criadoEm.toIso8601String(),
    };
  }

  RegistroDiario copyWith({
    String? id,
    TipoRegistro? tipo,
    int? nota,
    String? comentario,
    String? motivo,
    String? comentarioPublico,
    bool limparNota = false,
    bool limparComentario = false,
    bool limparMotivo = false,
    bool limparComentarioPublico = false,
  }) {
    return RegistroDiario(
      id: id ?? this.id,
      movieId: movieId,
      titulo: titulo,
      posterPath: posterPath,
      tipo: tipo ?? this.tipo,
      nota: limparNota ? null : (nota ?? this.nota),
      comentario: limparComentario ? null : (comentario ?? this.comentario),
      motivo: limparMotivo ? null : (motivo ?? this.motivo),
      comentarioPublico: limparComentarioPublico
          ? null
          : (comentarioPublico ?? this.comentarioPublico),
      criadoEm: criadoEm,
    );
  }

  String get posterUrl =>
      posterPath != null ? 'https://image.tmdb.org/t/p/w500$posterPath' : '';

  String get dataTexto {
    final dia = criadoEm.day.toString().padLeft(2, '0');
    final mes = criadoEm.month.toString().padLeft(2, '0');
    return '$dia/$mes/${criadoEm.year}';
  }

  String? get descricao =>
      tipo == TipoRegistro.assistido ? comentario : motivo;
}
