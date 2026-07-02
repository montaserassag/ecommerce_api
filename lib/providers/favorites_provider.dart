import 'package:flutter/foundation.dart';
import '../models/favorite_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

const String _favoritesFile = 'favorites.json';

/// ─────────────────────────────────────────────────────────────────────
/// Exercise 2 — Save Favorites Locally
///
///  • When user adds/removes a favorite → update favorites.json
///  • Stores only id, name, price, image  (FavoriteItem)
///  • On app start → load favorites from file
///  • Sync UI with loaded data via [getFavorites]
///  • Handles file errors gracefully (missing/corrupted file → empty list)
/// ─────────────────────────────────────────────────────────────────────
class FavoritesProvider extends ChangeNotifier {
  final Map<int, FavoriteItem> _items = {};
  bool _isLoaded = false;

  int  get count    => _items.length;
  bool get isLoaded => _isLoaded;
  bool isFav(int id) => _items.containsKey(id);

  FavoritesProvider() {
    _loadFromFile();
  }

  /// On app start → load favorites from file (✅ async, non-blocking).
  Future<void> _loadFromFile() async {
    final data = await StorageService.readJson(_favoritesFile);

    if (data is List) {
      for (final entry in data) {
        // ✅ Skip malformed entries instead of crashing the whole list.
        if (entry is Map<String, dynamic>) {
          final item = FavoriteItem.fromJson(entry);
          if (item.id != 0) _items[item.id] = item;
        }
      }
    }
    // If `data` is null (file missing / empty / invalid JSON) we simply
    // start with an empty favorites list — handled gracefully.

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveToFile() async {
    final data = _items.values.map((f) => f.toJson()).toList();
    await StorageService.writeJson(_favoritesFile, data);
  }

  /// Add/remove a favorite. Stores the minimal info (id, name, price, image).
  void toggle(Product product) {
    _items.containsKey(product.id)
        ? _items.remove(product.id)
        : _items[product.id] = FavoriteItem.fromProduct(product);

    notifyListeners();
    _saveToFile(); // ✅ update JSON file on every change
  }

  /// Sync UI with loaded data: prefer the live product (richer info —
  /// discount, category, icon) and fall back to the locally-stored
  /// minimal item when the live catalog isn't available (e.g. offline
  /// before the cache loads).
  List<Product> getFavorites(List<Product> all) {
    final byId = {for (final p in all) p.id: p};
    return _items.values
        .map((f) => byId[f.id] ?? f.toMinimalProduct())
        .toList();
  }
}
