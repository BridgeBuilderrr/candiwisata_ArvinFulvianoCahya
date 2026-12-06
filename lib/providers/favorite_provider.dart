import 'package:flutter/foundation.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favorites = {};

  int get count => _favorites.length;

  Set<String> get favoriteNames => Set.unmodifiable(_favorites);

  bool isFavorite(String name) => _favorites.contains(name);

  void toggle(String name) {
    if (_favorites.contains(name)) {
      _favorites.remove(name);
    } else {
      _favorites.add(name);
    }
    notifyListeners();
  }

  void remove(String name) {
    if (_favorites.remove(name)) {
      notifyListeners();
    }
  }
}
