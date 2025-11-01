import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';
import '../services/yts_api.dart';

class MovieProvider extends ChangeNotifier {
  final List<Movie> _movies = [];
  final List<Movie> _favorites = []; // ✅ Guardamos objetos completos
  bool _isLoading = false;
  bool _hasMore = true;
  int _page = 1;

  String _query = '';

  List<Movie> get movies => List.unmodifiable(_movies);
  List<Movie> get favorites => List.unmodifiable(_favorites);
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String get query => _query;

  /// Inicializa favoritos y primera carga
  Future<void> init() async {
    await _loadFavorites();
  }

  /// Refresca lista principal (inicio o búsqueda)
  Future<void> refresh({String? newQuery}) async {
    if (newQuery != null) _query = newQuery;
    _page = 1;
    _hasMore = true;
    _movies.clear();
    notifyListeners();
    await _fetch();
  }

  /// Carga más resultados (scroll infinito)
  Future<void> loadMore() async {
    if (_isLoading || !_hasMore) return;
    _page++;
    await _fetch();
  }

  /// Consulta API YTS
  Future<void> _fetch() async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🌐 Solicitando página $_page (query="${_query.isEmpty ? "popular" : _query}")');

      final batch = await YtsApi.fetchMovies(
        page: _page,
        query: _query.isEmpty ? null : _query,
      );

      print('✅ API respondió con ${batch.length} películas');

      if (batch.isEmpty) {
        _hasMore = false;
        print('⚠️ No se encontraron películas (posible red o respuesta vacía)');
      } else {
        _movies.addAll(batch);
      }
    } catch (e) {
      print('❌ Error al obtener películas: $e');
      _hasMore = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- FAVORITOS ---

  /// Carga favoritos desde almacenamiento local
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList('favorites_data') ?? [];

    _favorites
      ..clear()
      ..addAll(jsonList.map((e) => Movie.fromJson(jsonDecode(e))));

    print('💾 Cargados ${_favorites.length} favoritos');
    notifyListeners();
  }

  /// Añade o elimina un favorito
  Future<void> toggleFavorite(Movie m) async {
    final prefs = await SharedPreferences.getInstance();

    if (isFavorite(m.id)) {
      _favorites.removeWhere((x) => x.id == m.id);
    } else {
      _favorites.add(m);
    }

    // 🔹 Guardar lista en JSON
    final jsonList =
        _favorites.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('favorites_data', jsonList);

    notifyListeners();
  }

  /// Verifica si es favorito
  bool isFavorite(int id) => _favorites.any((m) => m.id == id);
}
