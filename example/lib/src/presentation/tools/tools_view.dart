import 'package:material_ui/material_ui.dart';

import '../pricing/price_match_view.dart';
import '../promo/promo_sandbox_view.dart';
import 'agent_assistant_view.dart';
import 'scanner_view.dart';
import 'studio_view.dart';
import 'supplier_import_view.dart';

/// The Tools hub: the six merchant tool screens (promo sandbox, price match,
/// scanner, studio, supplier import and the agent assistant) reached from one
/// place; tapping a tile opens that screen.
class ToolsView extends StatelessWidget {
  const ToolsView({super.key});

  static const List<_Tool> _tools = <_Tool>[
    _Tool('Promo sandbox', Icons.local_offer, PromoSandboxView.new),
    _Tool('Price match', Icons.price_check, PriceMatchView.new),
    _Tool('Scanner', Icons.qr_code, ScannerView.new),
    _Tool('Studio', Icons.developer_mode, StudioView.new),
    _Tool('Supplier import', Icons.upload_file, SupplierImportView.new),
    _Tool('Agent assistant', Icons.smart_toy, AgentAssistantView.new),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text('Tools', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        for (final tool in _tools)
          Card(
            child: ListTile(
              leading: Icon(tool.icon),
              title: Text(tool.title),
              subtitle: const Text('Open tool'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(body: tool.builder()),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Tool {
  const _Tool(this.title, this.icon, this.builder);

  final String title;
  final IconData icon;
  final Widget Function() builder;
}
