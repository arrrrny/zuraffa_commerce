import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/src/ports/commerce_browser_agent_port.dart';
import 'package:zuraffa_commerce/plugins.dart' show PickedFile;
import 'package:zuraffa_commerce_example/src/application/agent/approval_service.dart';
import 'package:zuraffa_commerce_example/src/application/agent/concierge_service.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_service.dart';
import 'package:zuraffa_commerce_example/src/application/media/return_photo_service.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/browser/price_match.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';
import 'package:zuraffa_commerce_example/src/presentation/pricing/price_match_view.dart';
import 'package:zuraffa_commerce_example/src/presentation/promo/promo_sandbox_view.dart';
import 'package:zuraffa_commerce_example/src/presentation/tools/agent_assistant_view.dart';
import 'package:zuraffa_commerce_example/src/presentation/tools/scanner_view.dart';
import 'package:zuraffa_commerce_example/src/presentation/tools/scripted_adapters.dart';
import 'package:zuraffa_commerce_example/src/presentation/tools/studio_view.dart';
import 'package:zuraffa_commerce_example/src/presentation/tools/supplier_import_view.dart';
import 'package:zuraffa_commerce_example/src/presentation/tools/tools_view.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

final class _ScriptedPicker implements FilePickPort {
  _ScriptedPicker(this.bytes);
  final List<int> bytes;

  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>>
  pick() async => bytes.isEmpty ? Ok(null) : Ok((file: _file(), bytes: bytes));
}

PickedFile _file() => PickedFile.fromTrusted(
  path: 'memory/test.png',
  name: 'test.png',
  size: 1,
  mimeType: 'image/png',
);

final class _TextEngine implements OcrEnginePort {
  _TextEngine(this.text);
  final String text;

  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async =>
      Ok(text);
}

void main() {
  group('PromoSandboxView', () {
    testWidgets('evaluate a tier rule shows the result', (tester) async {
      await tester.pumpWidget(_host(const PromoSandboxView()));
      await tester.tap(find.text('Evaluate'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Result (minor)'), findsOneWidget);
      expect(find.textContaining('totalMinor: 9000'), findsOneWidget);
    });

    testWidgets('an unknown rule source shows the typed error', (tester) async {
      await tester.pumpWidget(_host(const PromoSandboxView()));
      await tester.enterText(find.byType(TextField).first, 'bogus:1');
      await tester.tap(find.text('Evaluate'));
      await tester.pumpAndSettle();
      expect(find.textContaining('unknown rule source'), findsOneWidget);
    });

    testWidgets('a wasm rule runs through the scripted sandbox', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const PromoSandboxView()));
      await tester.enterText(find.byType(TextField).first, 'wasm:rule');
      await tester.tap(find.text('Evaluate'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Result (minor)'), findsOneWidget);
    });

    testWidgets('switching the region updates the dropdown', (tester) async {
      await tester.pumpWidget(_host(const PromoSandboxView()));
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TR').last);
      await tester.pumpAndSettle();
      expect(find.text('TR'), findsOneWidget);
    });

    testWidgets('a non-numeric subtotal shows the typed error', (tester) async {
      await tester.pumpWidget(_host(const PromoSandboxView()));
      await tester.enterText(find.byType(TextField).last, 'not-a-number');
      await tester.tap(find.text('Evaluate'));
      await tester.pumpAndSettle();
      expect(find.text('Subtotal must be a number'), findsOneWidget);
    });
  });

  group('PriceMatchView', () {
    testWidgets('matching a product URL shows the competitor price', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const PriceMatchView()));
      await tester.tap(find.text('Match price'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Competitor price (minor)'), findsOneWidget);
    });

    testWidgets('a failed probe shows the typed error', (tester) async {
      await tester.pumpWidget(
        _host(PriceMatchView(service: PriceMatchService(agent: _ErrAgent()))),
      );
      await tester.tap(find.text('Match price'));
      await tester.pumpAndSettle();
      expect(find.textContaining('no competitor price'), findsOneWidget);
    });

    testWidgets('a malformed URL shows the typed error', (tester) async {
      await tester.pumpWidget(_host(const PriceMatchView()));
      await tester.enterText(find.byType(TextField), 'http://[::1');
      await tester.tap(find.text('Match price'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Malformed URL:'), findsOneWidget);
    });
  });

  group('ScannerView', () {
    testWidgets('scanning a receipt shows the parsed total', (tester) async {
      await tester.pumpWidget(
        _host(
          ScannerView(
            picker: _ScriptedPicker(const <int>[1, 2, 3]),
            engine: _TextEngine('ACME STORE\nTOTAL 129.99'),
          ),
        ),
      );
      await tester.tap(find.text('Scan image'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Total: 12999 minor'), findsOneWidget);
    });

    testWidgets('a barcode scan resolves the catalog title', (tester) async {
      await tester.pumpWidget(
        _host(
          ScannerView(
            picker: _ScriptedPicker(const <int>[1, 2, 3]),
            engine: _TextEngine('SKU-001'),
          ),
        ),
      );
      await tester.tap(find.text('barcode'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scan image'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Product: Trail Runner'), findsOneWidget);
    });

    testWidgets('a gift-card scan shows the gift code', (tester) async {
      await tester.pumpWidget(
        _host(
          ScannerView(
            picker: _ScriptedPicker(const <int>[1, 2, 3]),
            engine: _TextEngine('CODE: GIFT-100'),
          ),
        ),
      );
      await tester.tap(find.text('giftCard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scan image'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Gift code: GIFT-100'), findsOneWidget);
    });

    testWidgets('declining the picker shows a selection error', (tester) async {
      await tester.pumpWidget(
        _host(ScannerView(picker: _ScriptedPicker(const <int>[]))),
      );
      await tester.tap(find.text('Scan image'));
      await tester.pumpAndSettle();
      expect(find.text('no image selected'), findsOneWidget);
    });

    testWidgets('an OCR failure surfaces as an error', (tester) async {
      await tester.pumpWidget(
        _host(
          ScannerView(
            picker: _ScriptedPicker(const <int>[1]),
            engine: _FailingOcrEngine(),
          ),
        ),
      );
      await tester.tap(find.text('Scan image'));
      await tester.pumpAndSettle();
      expect(find.textContaining('scan receipt failed'), findsOneWidget);
    });

    testWidgets('a picker failure surfaces as an error', (tester) async {
      await tester.pumpWidget(_host(ScannerView(picker: _ErrorPicker())));
      await tester.tap(find.text('Scan image'));
      await tester.pumpAndSettle();
      expect(find.textContaining('picker unavailable'), findsOneWidget);
    });
  });

  group('StudioView', () {
    testWidgets('editing a valid document shows the preview and diff', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StudioView()));
      await tester.tap(find.text('Edit & save'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Valid: true'), findsOneWidget);
      expect(find.textContaining('Preview total:'), findsOneWidget);
    });

    testWidgets('an invalid document shows the validation path', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StudioView()));
      await tester.enterText(find.byType(TextField).first, 'not json');
      await tester.tap(find.text('Edit & save'));
      await tester.pumpAndSettle();
      expect(find.text('Path: document must be a JSON object'), findsOneWidget);
    });

    testWidgets('a failing edit surfaces the error', (tester) async {
      await tester.pumpWidget(
        _host(
          StudioView(
            editOverride: (draftId, doc, rule, ctx) =>
                Err(AppFailure.unexpected(message: 'edit down')),
          ),
        ),
      );
      await tester.tap(find.text('Edit & save'));
      await tester.pumpAndSettle();
      expect(find.textContaining('edit down'), findsOneWidget);
    });

    testWidgets('a failing diff shows the error as changed nodes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StudioView(
            diffOverride: (before, after) =>
                Err(AppFailure.unexpected(message: 'diff down')),
          ),
        ),
      );
      await tester.tap(find.text('Edit & save'));
      await tester.pumpAndSettle();
      expect(find.textContaining('diff down'), findsOneWidget);
    });
  });

  group('SupplierImportView', () {
    testWidgets('importing HTML shows the markdown outcome', (tester) async {
      await tester.pumpWidget(_host(const SupplierImportView()));
      await tester.enterText(
        find.byType(TextField),
        '<h1>Hello</h1><p>Body</p>',
      );
      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Markdown:'), findsOneWidget);
      expect(find.textContaining('# Hello'), findsOneWidget);
    });

    testWidgets('importing CSV reports imported rows', (tester) async {
      await tester.pumpWidget(_host(const SupplierImportView()));
      await tester.tap(find.text('CSV'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'sku,title,brand,category,handle\nSKU-001,Beans,Acme,Coffee,beans',
      );
      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Imported: 1'), findsOneWidget);
    });

    testWidgets('a malformed CSV row is reported', (tester) async {
      await tester.pumpWidget(_host(const SupplierImportView()));
      await tester.tap(find.text('CSV'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'only,three,cols');
      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Errors:'), findsOneWidget);
    });

    testWidgets('a CSV data row with the wrong column count is reported', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const SupplierImportView()));
      await tester.tap(find.text('CSV'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'sku,title,brand,category,handle\nonly,three,cols',
      );
      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('row 2: expected 5 columns, got 3'),
        findsOneWidget,
      );
    });

    testWidgets('a failing HTML import shows the error', (tester) async {
      await tester.pumpWidget(
        _host(
          SupplierImportView(
            htmlImportOverride: (id, html, ctx) =>
                Err(AppFailure.unexpected(message: 'html down')),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '<h1>x</h1>');
      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      expect(find.textContaining('html down'), findsOneWidget);
    });

    testWidgets('a failing CSV import shows the error', (tester) async {
      await tester.pumpWidget(
        _host(
          SupplierImportView(
            csvImportOverride: (csv) =>
                Err(AppFailure.unexpected(message: 'csv down')),
          ),
        ),
      );
      await tester.tap(find.text('CSV'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'a,b,c,d,e');
      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      expect(find.textContaining('csv down'), findsOneWidget);
    });
  });

  group('AgentAssistantView', () {
    testWidgets('asking searches and shows matches with propose', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const AgentAssistantView()));
      await tester.enterText(find.byType(TextField), 'summit');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Found'), findsOneWidget);
      await tester.tap(find.text('Propose').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Proposed:'), findsOneWidget);
    });

    testWidgets('a query with no matches says so', (tester) async {
      await tester.pumpWidget(_host(const AgentAssistantView()));
      await tester.enterText(find.byType(TextField), 'zzzznomatch');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No products match'), findsOneWidget);
    });

    testWidgets('approving a proposed add moves it to the cart', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const AgentAssistantView()));
      await tester.enterText(find.byType(TextField), 'summit');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Propose').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Added to the cart.'), findsOneWidget);
      expect(find.textContaining('Cart:'), findsOneWidget);
    });

    testWidgets('rejecting a proposed add leaves the cart empty', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const AgentAssistantView()));
      await tester.enterText(find.byType(TextField), 'summit');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Propose').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reject'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Rejected'), findsOneWidget);
    });

    testWidgets('a negative ceiling makes search fail with a typed error', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const AgentAssistantView(maxPriceMinor: -1)),
      );
      await tester.enterText(find.byType(TextField), 'summit');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('max price must be non-negative'),
        findsOneWidget,
      );
    });

    testWidgets('a failing add-to-cart surfaces on approve', (tester) async {
      await tester.pumpWidget(
        _host(AgentAssistantView(concierge: _failingAddToCartConcierge())),
      );
      await tester.enterText(find.byType(TextField), 'summit');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Propose').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not add'), findsOneWidget);
    });

    testWidgets('a failed propose surfaces the error', (tester) async {
      await tester.pumpWidget(
        _host(
          AgentAssistantView(
            proposeOverride: (_) =>
                Err(AppFailure.unexpected(message: 'propose down')),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'summit');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Propose').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('propose down'), findsOneWidget);
    });

    testWidgets('submitting via the field onSubmitted sends the query', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const AgentAssistantView()));
      await tester.enterText(find.byType(TextField), 'summit');
      final input = tester.widget<TextField>(find.byType(TextField));
      input.onSubmitted!('summit');
      await tester.pumpAndSettle();
      expect(find.textContaining('Found'), findsOneWidget);
    });
  });

  group('ToolsView', () {
    testWidgets('the hub lists all six tools', (tester) async {
      await tester.pumpWidget(_host(const ToolsView()));
      expect(find.text('Promo sandbox'), findsOneWidget);
      expect(find.text('Price match'), findsOneWidget);
      expect(find.text('Scanner'), findsOneWidget);
      expect(find.text('Studio'), findsOneWidget);
      expect(find.text('Supplier import'), findsOneWidget);
      expect(find.text('Agent assistant'), findsOneWidget);
    });

    testWidgets('opening a tool pushes its screen', (tester) async {
      await tester.pumpWidget(_host(const ToolsView()));
      await tester.tap(find.text('Studio'));
      await tester.pumpAndSettle();
      expect(find.text('Studio'), findsOneWidget);
      await tester.tap(find.text('Edit & save'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Valid:'), findsOneWidget);
    });
  });

  group('scripted adapters', () {
    test('the rule sandbox rejects an empty script', () async {
      final result = await const ScriptedRuleSandboxPort().evaluate(
        '',
        const <String, int>{'subtotalMinor': 1000},
      );
      expect(result.isErr, isTrue);
    });

    test('the rule sandbox takes a tenth off', () async {
      final result = await const ScriptedRuleSandboxPort().evaluate(
        'wasm:x',
        const <String, int>{'subtotalMinor': 1000},
      );
      expect(result.valueOrNull, 900);
    });

    test('the studio validator accepts a rooted document', () async {
      final result = await const ScriptedStudioPort().validate('{"root":{}}');
      expect(result.isOk, isTrue);
      expect(result.valueOrNull, contains('root'));
    });

    test('the studio validator rejects malformed JSON', () async {
      final result = await const ScriptedStudioPort().validate('not json');
      expect(result.isErr, isTrue);
    });

    test('the studio validator rejects a document without a root', () async {
      final result = await const ScriptedStudioPort().validate('{"a":1}');
      expect(result.isErr, isTrue);
    });

    test(
      'the OCR fixture returns canned text and rejects empty input',
      () async {
        expect(
          (await const FixtureOcrEngine().extractText(const <int>[1]))
              .valueOrNull,
          'ACME STORE\nSKU-001 TOTAL 12999',
        );
        expect(
          (await const FixtureOcrEngine().extractText(const <int>[])).isErr,
          isTrue,
        );
      },
    );

    test(
      'the markdown converter turns a tiny HTML subset into Markdown',
      () async {
        final result = await const ScriptedMarkdownConversionPort().convert(
          id: 'd',
          html: '<h1>T</h1><h2>H</h2><p>B</p><br/>',
          context: ZfaContext.root(),
        );
        expect(result.valueOrNull?.markdown, contains('# T'));
        expect(result.valueOrNull?.markdown, contains('## H'));
        expect(result.valueOrNull?.markdown, contains('B'));
      },
    );

    test('the compute pool runs the work inline', () async {
      final result = await const ScriptedComputePool().run<String, int>(
        '3',
        (input) => int.parse(input),
      );
      expect(result.valueOrNull, 3);
    });

    test('the markdown converter reports support', () async {
      final supported = await const ScriptedMarkdownConversionPort()
          .isSupported(ZfaContext.root());
      expect(supported.valueOrNull, isTrue);
    });

    test('the promo and tools views construct directly', () {
      expect(PromoSandboxView(), isA<PromoSandboxView>());
      expect(ToolsView(), isA<ToolsView>());
      expect(SupplierImportView(), isA<SupplierImportView>());
    });
  });
}

final class _FailingOcrEngine implements OcrEnginePort {
  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async => Err(
    AppFailure.boundaryViolation(
      message: 'ocr boom',
      violations: const <FieldViolation>[],
    ),
  );
}

final class _ErrAgent implements CommerceBrowserAgentPort {
  @override
  Future<Result<CompetitorPrice?, AppFailure>> checkCompetitorPrice(
    Uri productUrl,
  ) async => Err(AppFailure.notFound(message: 'no competitor price'));

  @override
  Future<Result<SupplierStock?, AppFailure>> probeSupplierStock({
    required String sku,
  }) async => const Ok(null);
}

final class _ErrorPicker implements FilePickPort {
  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>>
  pick() async => Err(
    AppFailure.boundaryViolation(
      message: 'picker unavailable',
      violations: const <FieldViolation>[],
    ),
  );
}

ConciergeService _failingAddToCartConcierge() {
  final calls = InMemoryZfaStore<ToolCall>(
    store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
    descriptor: ToolCall.descriptor,
  );
  final prices = <String, int>{
    for (final variant in FakeCatalog.variants())
      variant.sku: variant.price.amountMinor,
  };
  final stocks = <String, int>{
    for (final variant in FakeCatalog.variants()) variant.sku: variant.stock,
  };
  return ConciergeService(
    approvals: ToolApprovalService(
      toolCalls: calls,
      addToCart: (_) async => Err(AppFailure.unexpected(message: 'cart down')),
      stockOf: (sku) => stocks[sku] ?? 0,
      transcript: (_) {},
    ),
    priceOf: (sku) => prices[sku] ?? 0,
    stockOf: (sku) => stocks[sku] ?? 0,
  );
}
