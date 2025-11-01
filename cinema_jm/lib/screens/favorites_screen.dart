import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  static const routeName = '/favorites';

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MovieProvider>();
    final favs = prov.favorites; // ✅ Ahora tomamos directamente los favoritos guardados

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        centerTitle: true,
      ),
      body: favs.isEmpty
          ? const Center(
              child: Text(
                'Aún no tienes películas favoritas :)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // Número de columnas
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.63, // Proporción del póster
              ),
              itemCount: favs.length,
              itemBuilder: (_, i) {
                final movie = favs[i];
                return GestureDetector(
                  onTap: () => Navigator.pushNamed(
                    context,
                    DetailScreen.routeName,
                    arguments: movie,
                  ),
                  child: Stack(
                    children: [
                      // 🔹 Imagen del póster
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          movie.posterUrl,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.broken_image, size: 40),
                          ),
                        ),
                      ),

                      // 🔹 Capa inferior con título
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.65),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(12),
                              bottomRight: Radius.circular(12),
                            ),
                          ),
                          child: Text(
                            movie.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),

                      // 🔹 Botón de corazón (quitar/agregar)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: IconButton(
                          icon: Icon(
                            prov.isFavorite(movie.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.redAccent,
                          ),
                          onPressed: () => prov.toggleFavorite(movie),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
