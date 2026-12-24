/// A product category, shown as a chip on Home.
class Category {
  const Category({required this.slug, required this.name});

  /// Used in API calls, e.g. GET /products/category/beauty.
  final String slug;

  /// Shown on the chip, e.g. "Beauty".
  final String name;
}
