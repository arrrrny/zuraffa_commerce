/// The Zuraffa v8 umbrella: one import for the whole commerce ecosystem.
///
/// Domain-scoped code can import a single sub-barrel instead
/// (`commerce.dart`, `ui.dart`, `plugins.dart`, `ai.dart`, `native.dart`,
/// `testing.dart`).
///
/// Conflict resolution (FR-008 / U8): the first sub-barrel exported here owns
/// a name; later sub-barrels hide it. Each sub-barrel remains complete and
/// importable on its own - only this composition resolves overlaps. The owned
/// set is pinned by `test/export_conflicts_test.dart`.
library;

export 'commerce.dart';
export 'ui.dart';
export 'plugins.dart'
    hide
        Asset,
        $Asset,
        AssetCopyWith,
        AssetMockData,
        MockScenarioPolicy,
        SessionService,
        Permission,
        $Role,
        Role,
        RoleCopyWith,
        RoleFields,
        RoleLenses,
        RoleMockData,
        RolePatch,
        RoleWireFixtures,
        $Product,
        Product,
        ProductCopyWith,
        ProductFields,
        ProductLenses,
        ProductMockData,
        ProductPatch,
        ProductWireFixtures,
        $Tag,
        Tag,
        TagCopyWith,
        TagFields,
        TagLenses,
        TagMockData;
export 'ai.dart';
export 'native.dart' hide IsolateComputePool;
export 'testing.dart';
