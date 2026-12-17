/// The route a location resolves to.
sealed class CommerceRoute {
  const CommerceRoute();
}

/// A product detail route for [slug].
final class ProductRoute extends CommerceRoute {
  const ProductRoute(this.slug);

  final String slug;
}

/// Nothing matched the location.
final class NotFoundRoute extends CommerceRoute {
  const NotFoundRoute();
}

/// Resolves a deep link against the known product slugs.
///
/// [knownSlugs] stands in for the catalog until the generated use cases land
/// (`zuraffa_codegen#947`).
CommerceRoute resolveLocation(
  String location, {
  required Set<String> knownSlugs,
}) {
  final uri = Uri.parse(location);
  if (uri.scheme == 'zuraffacommerce' && uri.host == 'product') {
    final slug = uri.pathSegments.isEmpty ? '' : uri.pathSegments.first;
    return knownSlugs.contains(slug)
        ? ProductRoute(slug)
        : const NotFoundRoute();
  }
  return const NotFoundRoute();
}

/// The shareable deep link for a product.
Uri productShareUri(String slug) =>
    Uri.parse('zuraffacommerce://product/$slug');
