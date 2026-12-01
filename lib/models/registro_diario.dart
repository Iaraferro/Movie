import 'movie.dart';
import 'tipo_registro.dart';

/// Um registro do diário: um filme que o usuário assistiu (com nota e
/// comentário) ou que decidiu nunca assistir (com o motivo).
///
/// O título e o pôster ficam guardados aqui, repetidos do TMDB de propósito:
/// assim a tela do diário abre sem precisar chamar a API filme por filme.
class RegistroDiario {
  final String id;
  final int movieId;
  final String titulo;
  final String? posterPath;
  final TipoRegistro tipo;

  /// De 0 a 10. Fica nulo quando o tipo é "nunca assistir".
  final int? nota;

  /// Opcional no tipo "assistido".
  final String? comentario;

  /// Obrigatório no tipo "nunca assistir".
  final String? motivo;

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
    required this.criadoEm,
  });

  /// Começa um registro novo a partir de um filme do TMDB.
  /// O [id] vazio significa "ainda não salvo": quem gera é o banco.
  factory RegistroDiario.doFilme(
    Movie filme, {
    required TipoRegistro tipo,
    int? nota,
    String? comentario,
    String? motivo,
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
      criadoEm: DateTime.now(),
    );
  }

  factory RegistroDiario.fromJson(Map<String, dynamic> json) {
    // Texto vazio vindo do banco vira nulo, senão a tela mostra espaço em branco.
    String? texto(String chave) {
      final valor = json[chave] as String?;
      return (valor == null || valor.trim().isEmpty) ? null : valor;
    }

    return RegistroDiario(
      id: json['id']?.toString() ?? '',
      movieId: json['movie_id'] ?? 0,
      titulo: texto('titulo') ?? 'Sem título',
      posterPath: json['poster_path'],
      tipo: TipoRegistro.deTexto(json['tipo']),
      nota: json['nota'],
      comentario: texto('comentario'),
      motivo: texto('motivo'),
      criadoEm: DateTime.tryParse(json['criado_em']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  /// O `id` e o `user_id` ficam de fora: quem preenche é o banco
  /// (o `user_id` sai do `auth.uid()` na própria política de RLS).
  Map<String, dynamic> toJson() {
    return {
      'movie_id': movieId,
      'titulo': titulo,
      'poster_path': posterPath,
      'tipo': tipo.valor,
      'nota': nota,
      'comentario': comentario,
      'motivo': motivo,
      'criado_em': criadoEm.toIso8601String(),
    };
  }

  RegistroDiario copyWith({
    String? id,
    TipoRegistro? tipo,
    int? nota,
    String? comentario,
    String? motivo,
    bool limparNota = false,
    bool limparComentario = false,
    bool limparMotivo = false,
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
      criadoEm: criadoEm,
    );
  }

  String get posterUrl => posterPath != null
      ? 'https://image.tmdb.org/t/p/w500$posterPath'
      : 'https://placehold.co/500x750/png?text=Sem+Imagem';

  /// Data no formato brasileiro, sem depender do pacote intl.
  String get dataTexto {
    final dia = criadoEm.day.toString().padLeft(2, '0');
    final mes = criadoEm.month.toString().padLeft(2, '0');
    return '$dia/$mes/${criadoEm.year}';
  }

  /// O texto que o card mostra: o comentário ou o motivo, conforme o tipo.
  String? get descricao =>
      tipo == TipoRegistro.assistido ? comentario : motivo;
}
