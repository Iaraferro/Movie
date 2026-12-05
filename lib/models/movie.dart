class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final double voteAverage;
  final String? releaseDate; // NOVO: data de lançamento (ex.: 2024-05-20)

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    required this.voteAverage,
    this.releaseDate,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    final sinopse = json['overview'] as String?;
    final data = json['release_date'] as String?;

    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sem título',
      overview: (sinopse == null || sinopse.isEmpty)
          ? 'Sem descrição disponível.'
          : sinopse,
      posterPath: json['poster_path'],
      voteAverage: (json['vote_average'] ?? 0).toDouble(),
      releaseDate: (data == null || data.length < 4) ? null : data,
    );
  }

  String? get notaTexto =>
      voteAverage > 0 ? voteAverage.toStringAsFixed(1) : null;

  String get posterUrl =>
      posterPath != null ? 'https://image.tmdb.org/t/p/w500$posterPath' : '';

  String get year => releaseDate != null ? releaseDate!.substring(0, 4) : 'Sem data';
}
