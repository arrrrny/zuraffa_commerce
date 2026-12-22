import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/application/routing/route_mapper.dart';

void main() {
  const known = <String>{'trail-shoe'};

  test('a known product link resolves to its route', () {
    final route = resolveLocation(
      'zuraffacommerce://product/trail-shoe',
      knownSlugs: known,
    );

    expect(route, isA<ProductRoute>());
    expect((route as ProductRoute).slug, 'trail-shoe');
  });

  test('an unknown slug resolves to not-found', () {
    expect(
      resolveLocation('zuraffacommerce://product/nope', knownSlugs: known),
      isA<NotFoundRoute>(),
    );
  });

  test('the slug match is case-sensitive, pinned both ways', () {
    expect(
      resolveLocation('zuraffacommerce://product/trail-shoe', knownSlugs: known),
      isA<ProductRoute>(),
    );
    expect(
      resolveLocation('zuraffacommerce://product/TRAIL-SHOE', knownSlugs: known),
      isA<NotFoundRoute>(),
    );
  });

  test('a non-product location resolves to not-found', () {
    expect(resolveLocation('/home', knownSlugs: known), isA<NotFoundRoute>());
  });

  test('the share payload is the product URL', () {
    expect(
      productShareUri('trail-shoe').toString(),
      'zuraffacommerce://product/trail-shoe',
    );
  });
}
