import 'package:bus_tracker_user_app/ads/support_ad_service.dart';
import 'package:bus_tracker_user_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Explains the optional ad and lets the user choose to watch one.
Future<void> showSupportDialog(BuildContext context) async {
  final watch = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Support BUP Bus Tracker'),
      content: const Text(
        'BUP Bus Tracker has no ads and always will be free to use.\n\n'
        'If you would like to help cover server and map costs, you can watch '
        'one short video ad. It is completely optional.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Not now'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.play_circle_outline),
          label: const Text('Watch ad'),
        ),
      ],
    ),
  );
  if (watch != true || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(
    const SnackBar(
      content: Text('Loading ad...'),
      duration: Duration(seconds: 2),
    ),
  );

  final result = await SupportAdService.instance.watchSupportAd();
  messenger.hideCurrentSnackBar();
  if (!context.mounted) return;

  switch (result) {
    case SupportAdResult.rewarded:
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.favorite, color: Colors.redAccent, size: 40),
          title: const Text('Thank you!'),
          content: const Text(
            'You just helped keep BUP Bus Tracker running for everyone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    case SupportAdResult.closedEarly:
      messenger.showSnackBar(
        const SnackBar(content: Text('No problem. Thanks for thinking of us!')),
      );
    case SupportAdResult.noConsent:
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Ads are off because of your privacy choice.'),
        ),
      );
    case SupportAdResult.unavailable:
      messenger.showSnackBar(
        const SnackBar(
          content: Text('No ad is available right now. Please try later.'),
        ),
      );
  }
}
