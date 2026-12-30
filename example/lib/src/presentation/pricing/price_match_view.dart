import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/testing.dart';

import '../../infrastructure/browser/price_match.dart';

/// Price match: look up a competitor price for a product URL.
///
/// Uses the real [PriceMatchService] over the mock browser-agent port
/// (`MockCommerceBrowserAgentPort`, the same seam the price-match test uses)
/// and shows the matched price or the typed failure.
class PriceMatchView extends StatefulWidget {
  const PriceMatchView({super.key, this.service});

  /// The probe service; defaults to the mock browser-agent happy path.
  final PriceMatchService? service;

  @override
  State<PriceMatchView> createState() => _PriceMatchViewState();
}

class _PriceMatchViewState extends State<PriceMatchView> {
  late final PriceMatchService _service =
      widget.service ??
      PriceMatchService(
        agent: MockCommerceBrowserAgentPort(
          state: CommerceScenarioState.happyPath,
          now: () => DateTime.utc(2026, 12, 18),
        ),
      );
  final TextEditingController _url = TextEditingController(
    text: 'https://shop.example/product/1',
  );
  String? _result;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _match() async {
    final Uri uri;
    try {
      uri = Uri.parse(_url.text);
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Malformed URL: ${e.message}';
        _result = null;
      });
      return;
    }
    final result = await _service.competitorPrice(uri);
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        setState(() {
          _result = '${value.amountMinor} ${value.currencyCode}';
          _error = null;
        });
      case Err(:final failure):
        setState(() {
          _error = failure.message;
          _result = null;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _url,
            decoration: const InputDecoration(
              labelText: 'Product URL',
              hintText: 'https://…',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _match, child: const Text('Match price')),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          if (_result != null) ...<Widget>[
            const SizedBox(height: 12),
            Text('Competitor price (minor): $_result'),
          ],
        ],
      ),
    );
  }
}
