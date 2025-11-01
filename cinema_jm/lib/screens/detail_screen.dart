import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../providers/movie_provider.dart';
import '../services/yts_api.dart';
import '../widgets/rating_badge.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.movie});
  static const routeName = '/detail';
  final Movie movie;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Movie? _full;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final movie = await YtsApi.fetchMovieDetail(widget.movie.id);
      setState(() {
        _full = movie;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MovieProvider>();
    final m = _full ?? widget.movie;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            actions: [
              IconButton(
                icon: Icon(
                  prov.isFavorite(m.id) ? Icons.favorite : Icons.favorite_border,
                  color: prov.isFavorite(m.id) ? Colors.pink : null,
                ),
                onPressed: () => prov.toggleFavorite(m),
                tooltip: prov.isFavorite(m.id) ? 'Quitar de favoritos' : 'Agregar a favoritos',
              )
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (m.backdropUrl.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: m.backdropUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                      errorWidget: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 48),
                    )
                  else
                    const ColoredBox(color: Colors.black12),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Colors.black12, Colors.black54],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      RatingBadge(value: m.rating),
                      const SizedBox(width: 12),
                      if (m.year != null)
                        Text('${m.year}', style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (m.genres.isNotEmpty)
                    Text('Géneros: ${m.genres.join(' • ')}',
                        style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  Text(
                    (_loading && (m.summary == null || m.summary!.isEmpty))
                        ? 'Cargando sinopsis...'
                        : (m.summary?.trim().isNotEmpty == true ? m.summary!.trim() : 'Sin sinopsis disponible.'),
                    textAlign: TextAlign.justify,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Text('Poster', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  AspectRatio(
                    aspectRatio: 2/3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: m.posterUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                        errorWidget: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 48),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
