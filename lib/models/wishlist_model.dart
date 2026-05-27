import 'product_model.dart';

class LocalWishlistManager {
  static final LocalWishlistManager _instance = LocalWishlistManager._internal();
  factory LocalWishlistManager() => _instance;
  LocalWishlistManager._internal();

  final List<Product> items = [];

  bool isFavorite(Product product) {
    return items.any((item) => item.id == product.id);
  }

  void toggleWishlist(Product product) {
    if (isFavorite(product)) {
      items.removeWhere((item) => item.id == product.id);
    } else {
      items.add(product);
    }
  }

  void clear() {
    items.clear();
  }
}
