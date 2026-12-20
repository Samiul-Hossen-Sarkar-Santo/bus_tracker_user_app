import 'package:flutter/foundation.dart';

/// AdMob IDs for BUP Bus Tracker.
///
/// Debug builds always use Google's official test ad unit, so tapping
/// through ads while developing can never get the AdMob account flagged.
/// Release builds use the real "Support button - rewarded" unit.
class AdConfig {
  AdConfig._();

  /// Real rewarded unit created in AdMob ("Support button - rewarded").
  static const String _releaseRewardedUnitId =
      'ca-app-pub-3725299020428144/6759319078';

  /// Google's public test rewarded unit for Android.
  static const String _testRewardedUnitId =
      'ca-app-pub-3940256099942544/5224354917';

  static String get rewardedUnitId =>
      kReleaseMode ? _releaseRewardedUnitId : _testRewardedUnitId;
}
