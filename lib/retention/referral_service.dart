import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../base/utils/my_request.dart';

/// The shopper's invite code and what invites earn.
class ReferralInfo {
  ReferralInfo({
    required this.code,
    required this.friendReward,
    required this.yourReward,
    required this.joined,
    required this.rewarded,
    required this.canApplyCode,
    this.appliedCoupon,
  });

  final String code;
  final String friendReward;
  final String yourReward;
  final int joined;
  final int rewarded;
  final bool canApplyCode;
  final String? appliedCoupon;

  factory ReferralInfo.fromJson(Map<String, dynamic> json) {
    final rewards = (json['rewards'] as Map?) ?? const {};
    return ReferralInfo(
      code: json['code'] as String,
      friendReward: '${rewards['friend'] ?? ''}',
      yourReward: '${rewards['you'] ?? ''}',
      joined: (json['joined'] as num?)?.toInt() ?? 0,
      rewarded: (json['rewarded'] as num?)?.toInt() ?? 0,
      canApplyCode: json['can_apply_code'] == true,
      appliedCoupon: json['applied_coupon'] as String?,
    );
  }
}

class ReferralService {
  ReferralService._();

  static const _pendingKey = 'pending_invite_code';

  static Future<ReferralInfo?> mine() async {
    final body = await MyRequest('retention/referrals/')
        .init(showToast: false)
        .getApi();
    if (body == null) return null;
    try {
      return ReferralInfo.fromJson(jsonDecode(body) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Uses a friend's code. Returns (success message, error message).
  static Future<(String?, String?)> apply(String code) async {
    final request = MyRequest(
            'retention/referrals/', {'code': code.trim()}, true, 201)
        .init(showToast: false);
    final body = await request.postApi();
    if (body != null) {
      final data = jsonDecode(body) as Map<String, dynamic>;
      return ('${data['description']}. Code ${data['coupon']} is in your cart offers.', null);
    }
    final response = request.returnResponse();
    return (
      null,
      response == null
          ? "Couldn't reach us. Try again."
          : apiErrorMessage(response.body, fallback: "That code didn't work.")
    );
  }

  /// Remembers a code typed at sign-up until the first sign-in (after the
  /// email is verified).
  static Future<void> savePendingCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = code.trim();
    trimmed.isEmpty
        ? await prefs.remove(_pendingKey)
        : await prefs.setString(_pendingKey, trimmed);
  }

  /// Applies a pending code, if any. Returns a message to show on success.
  static Future<String?> applyPendingCode() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_pendingKey);
    if (code == null) return null;
    await prefs.remove(_pendingKey); // one attempt; it can be retried in Invite friends
    final (ok, _) = await apply(code);
    return ok;
  }
}
