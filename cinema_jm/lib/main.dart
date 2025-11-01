import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/movie_provider.dart';
import 'screens/home_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/favorites_screen.dart';
import 'models/movie.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final provider = MovieProvider();
  await provider.init(); // carga favoritos persistidos

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const CinemaJMApp(),
    ),
  );
}

class CinemaJMApp extends StatelessWidget {
  const CinemaJMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cinema JM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      routes: {
        HomeScreen.routeName: (_) => const HomeScreen(),
        FavoritesScreen.routeName: (_) => const FavoritesScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == DetailScreen.routeName) {
          final movie = settings.arguments as Movie;
          return MaterialPageRoute(
            builder: (_) => DetailScreen(movie: movie),
          );
        }
        return null;
      },
      initialRoute: HomeScreen.routeName,
    );
  }
}
