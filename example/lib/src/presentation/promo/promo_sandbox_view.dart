import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/pricing/promo_engine.dart';
import '../tools/scripted_adapters.dart';

/// The promo sandbox: evaluate a promo/VAT rule against a subtotal and region.
///
/// Uses the real [PromoEngine] (tier/vat computed natively, `wasm:` rules in
/// the scripted [RuleSandboxPort]) and shows the resulting total, discount and
/// tax, or the typed failure.
class PromoSandboxView extends StatefulWidget {
  const PromoSandboxView({super.key});

  @override
  State<PromoSandboxView> createState() => _PromoSandboxViewState();
}

class _PromoSandboxViewState extends State<PromoSandboxView> {
  final PromoEngine _engine = PromoEngine(
    sandbox: const ScriptedRuleSandboxPort(),
  );
  final TextEditingController _source = TextEditingController(text: 'tier:10');
  final TextEditingController _subtotal = TextEditingController(text: '10000');
  String _region = 'DE';
  String? _result;
  String? _error;

  @override
  void dispose() {
    _source.dispose();
    _subtotal.dispose();
    super.dispose();
  }

  Future<void> _evaluate() async {
    final subtotal = int.tryParse(_subtotal.text.trim());
    if (subtotal == null) {
      if (!mounted) return;
      setState(() {
        _error = 'Subtotal must be a number';
        _result = null;
      });
      return;
    }
    final result = await _engine.evaluate(
      source: _source.text,
      subtotalMinor: subtotal,
      regionCode: _region,
    );
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        setState(() {
          _result = value.toString();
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
            controller: _source,
            decoration: const InputDecoration(
              labelText: 'Rule source',
              hintText: 'tier:10, vat:DE, or wasm:<script>',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _subtotal,
                  decoration: const InputDecoration(
                    labelText: 'Subtotal (minor)',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _region,
                onChanged: (region) =>
                    setState(() => _region = region ?? _region),
                items: <DropdownMenuItem<String>>[
                  for (final region in const <String>[
                    'DE',
                    'TR',
                    'GB',
                    'JP',
                    'US',
                  ])
                    DropdownMenuItem<String>(
                      value: region,
                      child: Text(region),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _evaluate, child: const Text('Evaluate')),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          if (_result != null) ...<Widget>[
            const SizedBox(height: 12),
            Text('Result (minor): $_result'),
          ],
        ],
      ),
    );
  }
}
