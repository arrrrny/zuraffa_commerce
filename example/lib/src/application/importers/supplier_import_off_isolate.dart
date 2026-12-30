import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/native.dart';
import 'package:zuraffa_commerce_example/src/application/importers/supplier_import_service.dart';

/// Builds the supplier HTML importer wired for off-isolate execution.
///
/// The conversion runs in the real [NativeMarkdownConversionPort] over the
/// native FFI engine, and the sanitization in [SupplierImportService]; both
/// are handed [pool], which defaults to the fleet's [IsolateComputePool]
/// (re-exported by `native.dart`), so the conversion and the sanitization
/// both leave the UI isolate and run in the compute pool. [libraryPath]
/// selects the native engine binary, or null for the port's platform default.
///
/// Use this (rather than constructing the port and pool by hand) so the
/// off-isolate wiring cannot drift: the importer is always built with a
/// compute pool and the real conversion port.
SupplierImportService createSupplierImportService({
  String? libraryPath,
  ZfaComputePool? pool,
}) {
  final computePool = pool ?? IsolateComputePool();
  final converter = NativeMarkdownConversionPort(
    computePool: computePool,
    libraryPath: libraryPath,
  );
  return SupplierImportService(converter: converter, pool: computePool);
}
