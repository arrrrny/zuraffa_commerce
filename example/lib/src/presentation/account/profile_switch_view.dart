import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/identity/profile_switch_service.dart';
import '../../domain/domain.dart';

/// Profile switcher: one choice chip per registered tenant.
///
/// The active chip is the service's active tenant, so the view never keeps a
/// second copy of that state. A switch failure surfaces as a snackbar and
/// leaves the active tenant unchanged.
class ProfileSwitchView extends StatelessWidget {
  const ProfileSwitchView({
    super.key,
    required this.profiles,
    required this.available,
    required this.onChanged,
  });

  final ProfileSwitchService profiles;
  final List<ProfileTenant> available;

  /// Called after every chip press so the shell can rebuild.
  final VoidCallback onChanged;

  void _select(BuildContext context, ProfileTenant tenant) {
    final result = profiles.switchTo(tenant.tenantId, ZfaContext.root());
    final failure = result.errorOrNull;
    if (failure != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Wrap(
      spacing: 8,
      children: <Widget>[
        for (final tenant in available)
          ChoiceChip(
            label: Text(tenant.displayName),
            selected: profiles.tenants.activeTenantId == tenant.tenantId,
            onSelected: (_) => _select(context, tenant),
          ),
      ],
    ),
  );
}
