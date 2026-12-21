// Testing domain barrel: the fleet's testing surface plus commerce fixtures.
library;

export 'package:zuraffa_core/testing.dart';
export 'package:zuraffa_agent/testing.dart' hide MockScenarioPolicy;
export 'package:zuraffa_graphql/testing.dart';

export 'src/bundle/mock_vendure_commerce.dart';
export 'src/ports/mock_commerce_browser_agent_port.dart';
export 'src/testing/fake_graphql_port.dart';
