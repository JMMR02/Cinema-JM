import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class YtsApi {
  static const String baseUrl = 'https://yts.mx/api/v2';

  /// Obtiene una lista de películas (populares o según búsqueda)
  static Future<List<Movie>> fetchMovies({
    required int page,
    String? query,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/list_movies.json'
      '?limit=20'
      '&page=$page'
      '&sort_by=download_count'
      '${query != null && query.isNotEmpty ? '&query_term=${Uri.encodeQueryComponent(query)}' : ''}',
    );

    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Error HTTP ${res.statusCode}');
    }

    final body = json.decode(res.body) as Map<String, dynamic>;
    final moviesJson = (body['data']?['movies'] as List?) ?? [];

    return moviesJson.map((m) => Movie.fromYTSListJson(m)).toList();
  }

  /// Obtiene detalle completo de una película por su ID
  static Future<Movie> fetchMovieDetail(int id) async {
    final uri = Uri.parse(
      '$baseUrl/movie_details.json?movie_id=$id&with_images=true&with_cast=true',
    );

    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Error HTTP ${res.statusCode}');
    }

    final body = json.decode(res.body) as Map<String, dynamic>;
    final movieJson = body['data']?['movie'];

    if (movieJson == null) {
      throw Exception('Película no encontrada');
    }

    return Movie.fromYTSDetailJson(movieJson);
  }
}
