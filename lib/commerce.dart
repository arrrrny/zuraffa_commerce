// Core & commerce domain barrel.
//
// `zuraffa` is not a direct dependency: the fleet manifest gate bans it in
// production (use zuraffa_core). Its surface arrives transitively through
// zuraffa_flutter (ui.dart).
library;

export 'package:vendure/vendure.dart' hide GraphqlOperation;
export 'package:zorphy_annotation/zorphy_annotation.dart';
export 'package:zuraffa_core/zuraffa_core.dart';
export 'package:zuraffa_graphql/zuraffa_graphql.dart';

export 'src/bundle/zuraffa_commerce_bundle.dart';
export 'src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart';
export 'src/bundle/zuraffa_commerce_config/zuraffa_commerce_config_x.dart';
