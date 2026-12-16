import 'package:flutter/foundation.dart';
import 'fish_data.dart';

class FishCollection {
  final String name;
  final bool isPrivate;
  final List<String> fishNames;

  const FishCollection({
    required this.name,
    this.isPrivate = true,
    this.fishNames = const [],
  });
}

class FavoritesManager extends ChangeNotifier {
  static final FavoritesManager _instance = FavoritesManager._internal();
  factory FavoritesManager() => _instance;

  FavoritesManager._internal() {
    _initDefaults();
  }

  final Set<String> _favoritedFishNames = {};
  final List<FishCollection> _collections = [];

  Set<String> get favoritedNames => _favoritedFishNames;
  List<FishCollection> get collections => List.unmodifiable(_collections);

  void _initDefaults() {
    for (var fish in fishList) {
      if (fish.isFavorite) {
        _favoritedFishNames.add(fish.name);
      }
    }
    _collections.add(
      FishCollection(
        name: 'Favs',
        isPrivate: true,
        fishNames: _favoritedFishNames.toList(),
      ),
    );
  }

  bool isFavorite(Fish fish) {
    return _favoritedFishNames.contains(fish.name);
  }

  void toggleFavorite(Fish fish) {
    if (_favoritedFishNames.contains(fish.name)) {
      _favoritedFishNames.remove(fish.name);
    } else {
      _favoritedFishNames.add(fish.name);
    }
    if (_collections.isNotEmpty) {
      _collections[0] = FishCollection(
        name: _collections[0].name,
        isPrivate: _collections[0].isPrivate,
        fishNames: _favoritedFishNames.toList(),
      );
    }
    notifyListeners();
  }

  void addCollection(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _collections.add(
      FishCollection(
        name: trimmed,
        isPrivate: true,
        fishNames: _favoritedFishNames.take(3).toList(),
      ),
    );
    notifyListeners();
  }

  List<Fish> getFavoriteFish(List<Fish> allFish) {
    return allFish
        .where((fish) => _favoritedFishNames.contains(fish.name))
        .toList();
  }

  int get favoritesCount => _favoritedFishNames.length;
}