import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';

/// The Search tab body: a query field over the catalog, one row per match.
/// The query is local view state; the list is filtered client-side.
class SearchView extends StatefulWidget {
  const SearchView({super.key, required this.products});

  /// The catalog to search (the seeded catalog, as the shell provided it).
  final List<StoreProduct> products;

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matches = widget.products
        .where(
          (product) =>
              product.title.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(hintText: 'Search products'),
          ),
        ),
        Expanded(
          child: ListView(
            children: <Widget>[
              for (final product in matches)
                ListTile(title: Text(product.title)),
            ],
          ),
        ),
      ],
    );
  }
}
