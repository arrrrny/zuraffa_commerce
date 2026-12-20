import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/agent/inspector.dart';
import '../../application/operations/dashboard_service.dart';
import '../../domain/domain.dart';

/// The merchant dashboard tab: live snapshot banner, feature-flag switches,
/// the agent inspector feed, and the scenario/stock controls.
///
/// Every control is injected as a callback so the view never owns a service's
/// state; the snapshot it renders is re-read after each flag change.
class DashboardView extends StatefulWidget {
  const DashboardView({
    super.key,
    required this.dashboard,
    required this.inspector,
    this.scenario,
    this.onScenarioChanged,
    this.stock,
    this.onRestock,
  });

  final DashboardService dashboard;
  final AgentInspector inspector;

  /// The selected catalog scenario, when the shell offers the dropdown.
  final CommerceScenarioState? scenario;
  final ValueChanged<CommerceScenarioState>? onScenarioChanged;

  /// The merchant stock ledger, when the shell offers the stock list.
  final Map<String, int>? stock;
  final ValueChanged<String>? onRestock;

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late DashboardSnapshot _snapshot =
      widget.dashboard.snapshot().valueOrNull!;

  Map<String, bool> get _flags => <String, bool>{
    for (final entry in _snapshot.featureFlags)
      entry.split('=').first: entry.split('=').last == 'true',
  };

  Future<void> _toggle(String flag) async {
    await widget.dashboard.toggleFlag(flag);
    if (!mounted) return;
    setState(() => _snapshot = widget.dashboard.snapshot().valueOrNull!);
  }

  @override
  Widget build(BuildContext context) {
    final stock = widget.stock;
    return Column(
      children: <Widget>[
        ListTile(
          dense: true,
          leading: const Icon(Icons.monitor_heart),
          title: Text(
            'gate ${_snapshot.appVersionGate} · breaker '
            '${_snapshot.circuitBreakerState} · ${_snapshot.connectivity}',
          ),
          subtitle: Text(
            'WAL ${_snapshot.walPending} · outbox '
            '${_snapshot.outboxPending} (demo data)',
          ),
        ),
        for (final flag in _flags.entries)
          SwitchListTile(
            dense: true,
            title: Text(flag.key),
            value: flag.value,
            onChanged: (_) => _toggle(flag.key),
          ),
        FutureBuilder<Result<List<String>, AppFailure>>(
          future: widget.inspector.entries(),
          builder: (context, snapshot) {
            final entries = snapshot.data?.valueOrNull ?? const <String>[];
            return Column(
              children: <Widget>[
                for (final entry in entries)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.terminal),
                    title: Text(entry),
                  ),
              ],
            );
          },
        ),
        if (widget.scenario case final scenario?)
          DropdownButton<CommerceScenarioState>(
            value: scenario,
            onChanged: (state) {
              if (state != null) widget.onScenarioChanged?.call(state);
            },
            items: <DropdownMenuItem<CommerceScenarioState>>[
              for (final state in CommerceScenarioState.values)
                DropdownMenuItem<CommerceScenarioState>(
                  value: state,
                  child: Text(state.name),
                ),
            ],
          ),
        if (stock != null)
          Expanded(
            child: ListView(
              children: <Widget>[
                for (final entry in stock.entries.take(6))
                  ListTile(
                    title: Text('${entry.key}: ${entry.value}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_box),
                      onPressed: () => widget.onRestock?.call(entry.key),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
