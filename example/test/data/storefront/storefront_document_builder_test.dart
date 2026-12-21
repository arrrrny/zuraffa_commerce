import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';

import 'package:zuraffa_commerce_example/src/data/storefront/storefront_document_builder.dart';

void main() {
  test('every server slot becomes one node with a path-derived contract id',
      () {
    final document = buildStorefrontDocument(
      screenId: 'home',
      title: 'Home',
      slots: const <StorefrontSlot>[
        StorefrontSlot('hero'),
        StorefrontSlot('rails', params: <String, Object?>{'limit': 3}),
      ],
    );

    expect(document.screenId, 'home');
    expect(document.title, 'Home');
    expect(document.schemaVersion, 1);
    expect(document.initialLocalParams, isEmpty);
    final column = document.root as ZfaColumnNode;
    expect(column.contractId, 'home.root');
    expect(
      column.children.map((child) => child.contractId).toList(),
      <String>['home.hero', 'home.rails'],
    );
    final rails = column.children.last as SlotUiNode;
    expect(rails.slotName, 'rails');
    expect(rails.slotParams, <String, Object?>{'limit': 3});
    final hero = column.children.first as SlotUiNode;
    expect(hero.slotParams, isNull);
  });

  test('an empty slot list still builds the root column', () {
    final document = buildStorefrontDocument(
      screenId: 'empty',
      title: 'Empty',
      slots: const <StorefrontSlot>[],
    );

    final column = document.root as ZfaColumnNode;
    expect(column.contractId, 'empty.root');
    expect(column.children, isEmpty);
  });

  test('a duplicate slot name is rejected', () {
    expect(
      () => buildStorefrontDocument(
        screenId: 'home',
        title: 'Home',
        slots: const <StorefrontSlot>[
          StorefrontSlot('hero'),
          StorefrontSlot('hero'),
        ],
      ),
      throwsA(
        isA<ArgumentError>()
            .having((error) => error.invalidValue, 'invalidValue', 'hero')
            .having((error) => error.name, 'name', 'slots')
            .having(
              (error) => error.message,
              'message',
              contains('must be unique'),
            ),
      ),
    );
  });

  test('a slot named root is rejected', () {
    expect(
      () => buildStorefrontDocument(
        screenId: 'home',
        title: 'Home',
        slots: const <StorefrontSlot>[StorefrontSlot('root')],
      ),
      throwsA(
        isA<ArgumentError>()
            .having((error) => error.invalidValue, 'invalidValue', 'root')
            .having((error) => error.name, 'name', 'slots')
            .having(
              (error) => error.message,
              'message',
              contains('must not be "root"'),
            ),
      ),
    );
  });
}
