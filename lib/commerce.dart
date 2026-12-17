// Core & commerce domain barrel.
//
// U37 (BLOCKED on zuraffa_vendure#35): `package:vendure/vendure.dart` is not
// exported yet because the local zuraffa_vendure checkout does not compile
// against zuraffa_graphql 8.0.0-dev.45. When it lands, re-add:
//   export 'package:vendure/vendure.dart' hide GraphqlOperation;
//
// `zuraffa` is not a direct dependency: the fleet manifest gate bans it in
// production (use zuraffa_core). Its surface arrives transitively through
// zuraffa_flutter (ui.dart).
// where `GraphqlOperation` resolves to zuraffa_graphql's declaration (FR-008).
library;
export 'package:zorphy_annotation/zorphy_annotation.dart';
export 'package:zuraffa_core/zuraffa_core.dart';
export 'package:zuraffa_graphql/zuraffa_graphql.dart';
export 'src/bundle/zuraffa_commerce_bundle.dart';
export 'src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart';
export 'src/bundle/zuraffa_commerce_config/zuraffa_commerce_config_x.dart';
export 'src/domain/domain.dart';
