class Movie {
  final int id;
  final String title;
  final int? year;
  final double rating;
  final List<String> genres;
  final String? summary;
  final String posterUrl;
  final String backdropUrl;

  Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.rating,
    required this.genres,
    required this.summary,
    required this.posterUrl,
    required this.backdropUrl,
  });

  /// 🔹 Crea un objeto Movie desde el JSON de la lista de películas (API YTS)
  factory Movie.fromYTSListJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sin título',
      year: json['year'],
      rating: (json['rating'] is num)
          ? (json['rating'] as num).toDouble()
          : 0.0,
      genres: (json['genres'] as List?)?.cast<String>() ?? <String>[],
      summary: json['summary'] ?? '',
      posterUrl: json['large_cover_image'] ??
          json['medium_cover_image'] ??
          '',
      backdropUrl: json['background_image_original'] ??
          json['background_image'] ??
          '',
    );
  }

  /// 🔹 Crea un objeto Movie desde el JSON de detalle (API YTS)
  factory Movie.fromYTSDetailJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sin título',
      year: json['year'],
      rating: (json['rating'] is num)
          ? (json['rating'] as num).toDouble()
          : 0.0,
      genres: (json['genres'] as List?)?.cast<String>() ?? <String>[],
      summary: json['description_full'] ?? json['summary'] ?? '',
      posterUrl: json['large_cover_image'] ??
          json['medium_cover_image'] ??
          '',
      backdropUrl: json['background_image_original'] ??
          json['background_image'] ??
          '',
    );
  }

  /// 🔹 Crea un objeto Movie desde JSON local (SharedPreferences)
  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sin título',
      year: json['year'],
      rating: (json['rating'] is num)
          ? (json['rating'] as num).toDouble()
          : 0.0,
      genres: (json['genres'] as List?)?.cast<String>() ?? <String>[],
      summary: json['summary'],
      posterUrl: json['posterUrl'] ?? '',
      backdropUrl: json['backdropUrl'] ?? '',
    );
  }

  /// 🔹 Convierte un objeto Movie a JSON (para guardarlo como favorito)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'year': year,
      'rating': rating,
      'genres': genres,
      'summary': summary,
      'posterUrl': posterUrl,
      'backdropUrl': backdropUrl,
    };
  }
}
