import 'package:flutter_test/flutter_test.dart';

/// The reason every outer-loop acceptance test is skipped by default.
const acceptanceSkipReason =
    'outer-loop acceptance: run with --tags acceptance --run-skipped';

/// Registers an outer-loop acceptance test.
///
/// `dart_test.yaml`'s tag skip only reaches `dart test`; `flutter test` (what
/// CI runs) ignores that file, so the skip is attached to the test itself and
/// both runners honor it. `--run-skipped` overrides it, as documented.
void acceptanceTest(String description, dynamic Function() body) =>
    test(description, body, skip: acceptanceSkipReason);
