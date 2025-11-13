import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../app/app_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.of(context);
    final favs = app.favorites;
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: Observer(builder: (_) {
        if (favs.favorites.isEmpty) {
          return const Center(child: Text('No favorite cities yet.'));
        }
        return ListView.separated(
          itemCount: favs.favorites.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final c = favs.favorites[index];
            return ListTile(
              title: Text('${c.name}, ${c.country}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => favs.removeFavoriteSafe(c),
              ),
              onTap: () {
                Navigator.of(context).pop();
                final weather = app.weather;
                weather.selectCitySafe(c);
              },
            );
          },
        );
      }),
    );
  }
}
