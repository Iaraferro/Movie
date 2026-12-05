import '../models/categoria_filme.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';

class MovieRepository {
  final TmdbService _service;

  MovieRepository(this._service);

  Future<List<Movie>> buscarFilmes(String query) {
    return _service.searchMovies(query);
  }

  Future<List<Movie>> buscarPorCategoria(CategoriaFilme categoria) {
    return _service.getMovies(categoria);
  }
}
