import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../utils/debouncer.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  static const routeName = '/';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scroll = ScrollController();
  final _debouncer = Debouncer(milliseconds: 450);
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();

    // 🔹 Cargar películas automáticamente al abrir
    final provider = context.read<MovieProvider>();
    Future.microtask(() => provider.refresh());

    // 🔹 Scroll infinito
    _scroll.addListener(() {
      final p = _scroll.position;
      if (p.pixels >= p.maxScrollExtent - 400) {
        context.read<MovieProvider>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _debouncer.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MovieProvider>();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _search,
          decoration: const InputDecoration(
            hintText: 'Buscar películas...',
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (text) {
            _debouncer.run(() {
              context.read<MovieProvider>().refresh(newQuery: text.trim());
            });
          },
        ),
        actions: [
          IconButton(
            tooltip: 'Favoritos',
            onPressed: () =>
                Navigator.pushNamed(context, FavoritesScreen.routeName),
            icon: const Icon(Icons.favorite),
          )
        ],
      ),
      body: Builder(
        builder: (context) {
          if (prov.isLoading && prov.movies.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!prov.isLoading && prov.movies.isEmpty) {
            return const Center(
              child: Text(
                'No se pudieron cargar películas.\nRevisa tu conexión a internet.',
                textAlign: TextAlign.center,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => prov.refresh(newQuery: prov.query),
            child: ListView.builder(
              key: ValueKey(prov.movies.length), // 🔹 Fuerza redibujado al actualizar
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount:
                  prov.movies.length + (prov.hasMore || prov.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= prov.movies.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final m = prov.movies[index];

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 8, horizontal: 12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        m.posterUrl,
                        width: 60,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    title: Text(
                      m.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      '${m.year ?? "Sin año"} • ⭐ ${m.rating}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        prov.isFavorite(m.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: prov.isFavorite(m.id)
                            ? Colors.redAccent
                            : Colors.grey,
                      ),
                      onPressed: () => prov.toggleFavorite(m),
                    ),
                    onTap: () => Navigator.pushNamed(
                      context,
                      DetailScreen.routeName,
                      arguments: m,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
