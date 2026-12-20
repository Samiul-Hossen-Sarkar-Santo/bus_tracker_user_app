import 'dart:async';

import 'package:bus_tracker_user_app/ads/ad_config.dart';
import 'package:bus_tracker_user_app/ads/consent_manager.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Result of an opt-in "watch an ad to support the app" attempt.
enum SupportAdResult { rewarded, closedEarly, unavailable, noConsent }

/// Loads and shows a rewarded ad only when the user asks for one.
///
/// Nothing is loaded at app start and no ad ever appears on its own: the
/// SDK is only started the first time the user taps the support button.
class SupportAdService {
  SupportAdService._();
  static final SupportAdService instance = SupportAdService._();

  bool _sdkStarted = false;
  bool _busy = false;

  bool get isBusy => _busy;

  Future<SupportAdResult> watchSupportAd() async {
    if (_busy) return SupportAdResult.unavailable;
    _busy = true;
    try {
      final canRequestAds = await ConsentManager.instance.gatherConsent();
      if (!canRequestAds) return SupportAdResult.noConsent;

      if (!_sdkStarted) {
        await MobileAds.instance.initialize();
        _sdkStarted = true;
      }

      final ad = await _loadRewardedAd();
      if (ad == null) return SupportAdResult.unavailable;
      return await _show(ad);
    } catch (_) {
      return SupportAdResult.unavailable;
    } finally {
      _busy = false;
    }
  }

  Future<RewardedAd?> _loadRewardedAd() {
    final completer = Completer<RewardedAd?>();
    RewardedAd.load(
      adUnitId: AdConfig.rewardedUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) => completer.complete(ad),
        onAdFailedToLoad: (LoadAdError error) => completer.complete(null),
      ),
    );
    return completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () => null,
    );
  }

  Future<SupportAdResult> _show(RewardedAd ad) {
    final completer = Completer<SupportAdResult>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        ad.dispose();
        if (!completer.isCompleted) {
          completer.complete(
            earned ? SupportAdResult.rewarded : SupportAdResult.closedEarly,
          );
        }
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        ad.dispose();
        if (!completer.isCompleted) {
          completer.complete(SupportAdResult.unavailable);
        }
      },
    );
    ad.show(onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
      earned = true;
    });
    return completer.future;
  }
}
