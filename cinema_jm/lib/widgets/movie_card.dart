import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'rating_badge.dart';

class MovieCard extends StatelessWidget {
  const MovieCard({super.key, required this.movie, required this.onTap, required this.onFav, required this.isFav});
  final Movie movie;
  final VoidCallback onTap;
  final VoidCallback onFav;
  final bool isFav;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 0.5,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            // Poster
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
              child: AspectRatio(
                aspectRatio: 2/3,
                child: CachedNetworkImage(
                  imageUrl: movie.posterUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 48),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(movie.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (movie.year != null)
                          Text('${movie.year}', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(width: 8),
                        RatingBadge(value: movie.rating),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (movie.genres.isNotEmpty ? movie.genres.join(' • ') : 'Sin géneros'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
              color: isFav ? Colors.pink : null,
              onPressed: onFav,
              tooltip: isFav ? 'Quitar de favoritos' : 'Agregar a favoritos',
            ),
          ],
        ),
      ),
    );
  }
}
