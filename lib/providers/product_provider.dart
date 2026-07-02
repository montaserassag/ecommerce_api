import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

enum ProductStatus { initial, loading, loaded, offline, error }

const String _cacheFile = 'products_cache.json';

/// ProductProvider — Exercise 1 (Fetch from API) + Exercise 3 (Offline cache)
///
///  • On startup, fetches products from the API with a loading indicator.
///  • On success, caches the raw response to a local JSON file.
///  • If the request fails, loads the last cached products and switches
///    to "Offline mode" instead of showing a blank/error screen.
class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  ProductStatus _status = ProductStatus.initial;
  String _errorMessage = '';

  List<Product> get products => _products;

  /// First 4 items power the "Today Deals" carousel.
  List<Product> get deals => _products.take(4).toList();

  /// Remaining items power the "Trending" list.
  List<Product> get trending => _products.length > 4 ? _products.sublist(4) : [];

  ProductStatus get status   => _status;
  bool   get isLoading       => _status == ProductStatus.loading;
  bool   get isOffline       => _status == ProductStatus.offline;
  bool   get hasError        => _status == ProductStatus.error;
  String get errorMessage    => _errorMessage;

  // ✅ Fetch is triggered once here (constructor), never inside build().
  ProductProvider() {
    fetchProducts();
  }

  /// Exercise 1: GET products from the API and parse into [Product]s.
  /// Exercise 3: cache on success / fall back to cache on failure.
  Future<void> fetchProducts() async {
    _status = ProductStatus.loading; // ✅ Show loading indicator while fetching
    notifyListeners();

    try {
      final raw = await ApiService.fetchProducts(limit: 20);

      _products = raw.map(Product.fromApiJson).toList();
      _status   = ProductStatus.loaded;

      // ✅ Cache API response after a successful fetch
      await StorageService.writeJson(_cacheFile, raw);
    } catch (e) {
      // ✅ If the API request fails → load last saved products from local file
      final cached = await StorageService.readJson(_cacheFile);

      if (cached is List && cached.isNotEmpty) {
        _products = cached
            .whereType<Map<String, dynamic>>()
            .map(Product.fromApiJson)
            .toList();
        _status = ProductStatus.offline; // ✅ "Offline mode" message
      } else {
        _products = [];
        _status = ProductStatus.error;
        _errorMessage = e is ApiException
            ? e.message
            : 'Unable to load products. Check your connection and try again.';
      }
    }

    notifyListeners();
  }
}
