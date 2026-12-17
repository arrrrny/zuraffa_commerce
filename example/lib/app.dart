import 'package:flutter/material.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

/// The application composition root.
class ZuraffaCommerceExampleApp extends StatelessWidget {
  const ZuraffaCommerceExampleApp({super.key});

  /// Boots the application root.
  static Future<Result<ZuraffaBootstrap, AppFailure>> boot() =>
      ZuraffaBootstrap.run(
        descriptors: const <ZorphyEntityDescriptor>[],
        persistence: const ZfaPersistenceDescriptor.inMemory(),
      );

  @override
  Widget build(BuildContext context) => ZuraffaAppRunner(
    bootstrap: boot,
    builder: (context, bootstrap) => MaterialApp(
      title: 'zuraffa_commerce_example',
      home: Scaffold(
        appBar: AppBar(title: const Text('zuraffa_commerce_example')),
        body: const Center(child: Text('hello from zuraffa_commerce_example')),
      ),
    ),
  );
}
