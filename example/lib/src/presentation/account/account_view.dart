import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/identity/profile_switch_service.dart';
import '../../application/identity/session_service.dart';
import '../../domain/domain.dart';
import '../../infrastructure/storage/tenant_store.dart';
import 'profile_switch_view.dart';
import 'sign_in_view.dart';

/// The Account tab body: the sign-in surface, the profile (tenant) switcher,
/// and the merchant actions (scan, gift card, Zuraffa Plus, market switch).
///
/// [SignInView] and [ProfileSwitchView] are the two account views; this file
/// places them and adds the merchant rows, all with actions as callbacks so
/// the shell owns the services and the rebuilds.
class AccountView extends StatelessWidget {
  const AccountView({
    super.key,
    required this.session,
    required this.tenants,
    required this.profiles,
    required this.availableProfiles,
    required this.onSignInChanged,
    required this.onProfileChanged,
    required this.onScanPressed,
    required this.onBuyGiftCard,
    required this.giftBalanceText,
    required this.plusActive,
    required this.onSubscribePressed,
    required this.market,
    required this.markets,
    required this.onMarketChanged,
  });

  final ShopperSessionService session;
  final TenantStore tenants;
  final ProfileSwitchService profiles;
  final List<ProfileTenant> availableProfiles;
  final VoidCallback onSignInChanged;
  final VoidCallback onProfileChanged;
  final VoidCallback onScanPressed;
  final VoidCallback onBuyGiftCard;
  final String giftBalanceText;
  final bool plusActive;
  final VoidCallback onSubscribePressed;
  final ZfaMarketContext? market;
  final List<ZfaMarketContext> markets;
  final ValueChanged<ZfaMarketContext> onMarketChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: <Widget>[
        SignInView(
          session: session,
          tenants: tenants,
          onChanged: onSignInChanged,
        ),
        ProfileSwitchView(
          profiles: profiles,
          available: availableProfiles,
          onChanged: onProfileChanged,
        ),
        ListTile(
          leading: const Icon(Icons.qr_code_scanner),
          title: const Text('Scan barcode'),
          subtitle: const Text('asks for the camera permission'),
          trailing: IconButton(
            icon: const Icon(Icons.camera_alt),
            onPressed: onScanPressed,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.card_giftcard),
          title: const Text('Gift card'),
          subtitle: Text(giftBalanceText),
          trailing: FilledButton(
            onPressed: onBuyGiftCard,
            child: const Text('Buy \$25'),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.workspace_premium),
          title: const Text('Zuraffa Plus'),
          subtitle: Text(plusActive ? 'Active membership' : 'Not subscribed'),
          trailing: FilledButton(
            onPressed: plusActive ? null : onSubscribePressed,
            child: Text(plusActive ? 'Member' : 'Subscribe'),
          ),
        ),
        const Divider(),
        Center(
          child: DropdownButton<String>(
            value: market?.countryCode ?? 'US',
            onChanged: (country) {
              final picked = markets.firstWhere(
                (candidate) => candidate.countryCode == country,
              );
              onMarketChanged(picked);
            },
            items: <DropdownMenuItem<String>>[
              for (final candidate in markets)
                DropdownMenuItem<String>(
                  value: candidate.countryCode,
                  child: Text(
                    '${candidate.currencyCode} · ${candidate.countryCode}'
                    '${candidate.isRtl ? ' (RTL)' : ''}',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
