/// The promotion shown on Home.
class PromoBanner {
  const PromoBanner({
    required this.title,
    required this.subtitle,
    required this.categorySlug,
  });

  final String title;
  final String subtitle;

  /// The category that Explore opens.
  final String categorySlug;
}
