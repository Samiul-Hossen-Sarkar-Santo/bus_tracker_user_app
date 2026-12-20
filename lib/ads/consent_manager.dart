import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Wraps Google's User Messaging Platform (UMP).
///
/// The consent form only appears for users in regions that need it
/// (EEA, UK, Switzerland), using the message published in AdMob under
/// Privacy & messaging. Everyone else never sees it.
class ConsentManager {
  ConsentManager._();
  static final ConsentManager instance = ConsentManager._();

  /// Refreshes the consent status without showing anything.
  Future<void> refresh() {
    final completer = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => completer.complete(),
      (FormError error) => completer.complete(),
    );
    return completer.future;
  }

  /// Refreshes the status and shows the consent form if the user's region
  /// requires it and they have not answered yet. Returns whether ads may be
  /// requested afterwards.
  Future<bool> gatherConsent() async {
    await refresh();
    final completer = Completer<void>();
    await ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {
      completer.complete();
    });
    await completer.future;
    return ConsentInformation.instance.canRequestAds();
  }

  /// Whether the app must offer a "Privacy choices" entry (EEA/UK users).
  Future<bool> isPrivacyOptionsRequired() async {
    return await ConsentInformation.instance
            .getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
  }

  /// Lets the user review or change their consent choice.
  Future<void> showPrivacyOptions() {
    final completer = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((FormError? error) {
      completer.complete();
    });
    return completer.future;
  }
}
