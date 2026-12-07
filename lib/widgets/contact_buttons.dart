import 'package:material_ui/material_ui.dart';

import '../utils/app_strings.dart';
import '../utils/spacing.dart';

/// The five ways to reach the driver from the detail screen: call, WhatsApp,
/// SMS, Google Maps and the system share sheet.
///
/// Stateless on purpose: it draws the buttons and forwards the callbacks —
/// the screen owns the `url_launcher` / `share_plus` code and its error
/// handling. Every action is outlined or text so the single saffron button of
/// the screen stays "Reserve a seat". [Wrap] lets the row flow onto a second
/// line instead of overflowing a 360 dp screen.
class ContactButtons extends StatelessWidget {
  const ContactButtons({
    super.key,
    required this.onCall,
    required this.onWhatsapp,
    required this.onSms,
    required this.onMaps,
    required this.onShare,
  });

  /// Opens the phone dialler (`tel:`).
  final VoidCallback onCall;

  /// Opens WhatsApp with a prefilled message (`wa.me`).
  final VoidCallback onWhatsapp;

  /// Opens the SMS composer (`sms:`).
  final VoidCallback onSms;

  /// Opens the Google Maps directions URL.
  final VoidCallback onMaps;

  /// Opens the system share sheet (share_plus).
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: <Widget>[
        OutlinedButton.icon(
          onPressed: onCall,
          icon: const Icon(Icons.call),
          label: const Text(AppStrings.callDriver),
        ),
        OutlinedButton.icon(
          onPressed: onWhatsapp,
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text(AppStrings.whatsapp),
        ),
        OutlinedButton.icon(
          onPressed: onSms,
          icon: const Icon(Icons.sms_outlined),
          label: const Text(AppStrings.sendSms),
        ),
        OutlinedButton.icon(
          onPressed: onMaps,
          icon: const Icon(Icons.map_outlined),
          label: const Text(AppStrings.openMaps),
        ),
        TextButton.icon(
          onPressed: onShare,
          icon: const Icon(Icons.share),
          label: const Text(AppStrings.shareRide),
        ),
      ],
    );
  }
}
