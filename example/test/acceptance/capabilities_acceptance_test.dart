import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart';
import 'package:zuraffa_commerce_example/src/application/importers/supplier_import_service.dart';
import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_service.dart';
import 'package:zuraffa_commerce_example/src/application/studio/studio_service.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/browser/price_match.dart';
import 'package:zuraffa_commerce/native.dart';
import 'package:zuraffa_ui/zfa.dart';

import 'package:zuraffa_commerce_example/src/infrastructure/studio/studio_adapter.dart';

final class _TextOcr implements OcrEnginePort {
  _TextOcr(this.text);

  final String text;

  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async =>
      Ok(text);
}

final class _BrokenOcr implements OcrEnginePort {
  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async =>
      Err(AppFailure.unexpected(message: 'engine crashed'));
}

final class _EchoSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async => Ok(inputs['subtotalMinor'] ?? -1);
}

final class _SpinningSandbox implements RuleSandboxPort {
  final Completer<Result<int, AppFailure>> _pending =
      Completer<Result<int, AppFailure>>();

  /// Releases the pending future so no timer outlives the test.
  void stop() {
    if (!_pending.isCompleted) _pending.complete(const Ok(0));
  }

  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) => _pending.future;
}

/// A valid fleet document: a root column with a text node and a hero slot.
String validDocument({String heading = 'A'}) {
  final document = UiScreenDocument.fromTrusted(
    screenId: 'home',
    title: 'Home',
    schemaVersion: 1,
    root: ZfaColumnNode.fromTrusted(
      contractId: 'home.root',
      children: <UiNode>[
        ZfaTextNode.fromTrusted(contractId: 'home.heading', text: heading),
        SlotUiNode.fromTrusted(
          contractId: 'home.hero',
          slotName: 'hero',
          slotParams: <String, Object?>{'title': 'Initial sale'},
        ),
      ],
    ),
    initialLocalParams: const <String, Object?>{},
  );
  return jsonEncode(document.toWire());
}

void main() {
  final ctx = ZfaContext.root();

  test(
    'A8-A10 scanning routes a receipt, a barcode and an unreadable image',
    () async {
      final receipt = await ScanService(
        engine: _TextOcr('TOTAL 129.99'),
        catalogBySku: (_) => null,
      ).scan('receipt', <int>[1], ctx);
      final barcode = await ScanService(
        engine: _TextOcr('SKU-1'),
        catalogBySku: (sku) => sku == 'SKU-1' ? 'Trail Runner' : null,
      ).scan('barcode', <int>[1], ctx);
      final unreadable = await ScanService(
        engine: _BrokenOcr(),
        catalogBySku: (_) => null,
      ).scan('receipt', <int>[1], ctx);

      expect(receipt.valueOrNull?.scan.parsedTotalMinor, 12999);
      expect(barcode.valueOrNull?.resolvedProductTitle, 'Trail Runner');
      expect(unreadable.errorOrNull, isA<AppFailure>());
    },
  );

  test(
    'A11-A12 HTML import keeps the table, drops scripts and types errors',
    () async {
      final service = SupplierImportService(
        converter: MockMarkdownConversionPort(),
        pool: const InlineComputePool(),
      );
      const html =
          '<script>alert("x")</script><table><tr><td>Size 42</td></tr></table>';

      final imported = await service.import(
        documentId: 'd1',
        html: html,
        context: ctx,
      );
      final malformed = await SupplierImportService(
        converter: MockMarkdownConversionPort(
          scenario: MockMarkdownScenario.corruptBoundary,
        ),
        pool: const InlineComputePool(),
      ).import(documentId: 'd1', html: html, context: ctx);

      expect(imported.valueOrNull?.markdown, contains('Size 42'));
      expect(imported.valueOrNull?.markdown, isNot(contains('alert')));
      expect(malformed.errorOrNull, isA<AppFailure>());
    },
  );

  test(
    'A13-A15 promo rules compute discounts and bound a spinning rule',
    () async {
      final engine = PromoEngine(sandbox: _EchoSandbox());
      final tier = await engine.evaluate(
        source: 'tier:10',
        regionCode: 'US',
        subtotalMinor: 10000,
      );
      final vat = await engine.evaluate(
        source: 'vat:DE',
        regionCode: 'DE',
        subtotalMinor: 10000,
      );
      final spinningSandbox = _SpinningSandbox();
      final spinning = await PromoEngine(
        sandbox: spinningSandbox,
        timeout: const Duration(milliseconds: 20),
      ).evaluate(source: 'wasm:spin', regionCode: 'US', subtotalMinor: 10000);
      spinningSandbox.stop();

      expect(tier.valueOrNull?.totalMinor, 9000);
      expect(vat.valueOrNull?.taxMinor, 1900);
      expect(spinning.errorOrNull, isA<AppFailure>());
    },
  );

  test('A16-A18 studio previews a valid edit, keeps the last valid tree on invalid, '
      'and recomputes a rule', () async {
    final service = StudioService(
      port: const UiScreenDocumentStudioAdapter(),
      engine: PromoEngine(sandbox: _EchoSandbox()),
    );

    final first = (await service.edit(
      draftId: 'd1',
      documentJson: validDocument(heading: 'A'),
      ruleSnippet: 'tier:10',
      context: ctx,
    ))
        .valueOrNull!;
    final firstTotal = service.lastPreviewTotalMinor(ctx).valueOrNull;
    final second = (await service.edit(
      draftId: 'd1',
      documentJson: validDocument(heading: 'B'),
      ruleSnippet: 'tier:20',
      context: ctx,
    ))
        .valueOrNull!;

    expect(first.valid, isTrue);
    expect(second.valid, isTrue);
    // one node (home.heading) changed, by stable contractId
    expect(
      service.diff(
        first.lastValidTreeJson!,
        second.lastValidTreeJson!,
        ctx,
      ).valueOrNull,
      <String>['home.heading'],
    );
    expect(firstTotal, 9000);
    expect(service.lastPreviewTotalMinor(ctx).valueOrNull, 8000);

    // an invalid edit keeps the last valid tree and reports the path
    final invalid = (await service.edit(
      draftId: 'd1',
      documentJson: '{not json',
      ruleSnippet: 'tier:20',
      context: ctx,
    ))
        .valueOrNull!;
    expect(invalid.valid, isFalse);
    expect(invalid.validationPath, isNotNull);
    expect(invalid.lastValidTreeJson, second.lastValidTreeJson); // last valid kept
  });

  test(
    'A22-A23 the browser seam is deterministic and typed on failure',
    () async {
      final at = DateTime.utc(2026, 12, 18);
      final url = Uri.parse('https://competitor.example/p/1');
      final deterministic = PriceMatchService(
        agent: MockCommerceBrowserAgentPort(
          state: CommerceScenarioState.happyPath,
          now: () => at,
        ),
      );
      final first = await deterministic.competitorPrice(url, ctx);
      final second = await deterministic.competitorPrice(url, ctx);
      final failing = await PriceMatchService(
        agent: MockCommerceBrowserAgentPort(
          state: CommerceScenarioState.failure,
          now: () => at,
        ),
      ).competitorPrice(url, ctx);

      expect(second.valueOrNull, first.valueOrNull);
      expect(failing.errorOrNull, isA<AppFailure>());
    },
  );
}
