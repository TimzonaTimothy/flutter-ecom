import 'dart:convert';
import 'dart:ui';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../res/base_url.dart';

/// Which currency the shopper sees and pays in.
///
/// Shoppers in Nigeria are priced in Naira; everyone else in US dollars. The
/// country comes from the device region and is sent to the API on every
/// request (X-Country), so the server prices checkout in the same currency.
///
/// Catalogue prices arrive in the base currency (USD) and are converted here
/// with [Money.base]. Amounts the server has already priced (cart summary,
/// quotes, orders, refunds) are in the shopper's currency: use [Money.local].
class Currency {
  Currency._();

  static const _prefsKey = 'currency_config';

  /// ISO country code from the device region, e.g. "NG". Empty if unknown.
  static String country = _deviceCountry();
  static String code = _codeFor(country);
  static double rate = 1;

  static String _deviceCountry() =>
      (PlatformDispatcher.instance.locale.countryCode ?? '').toUpperCase();

  static String _codeFor(String country) => country == 'NG' ? 'NGN' : 'USD';

  static Map<String, String> get headers =>
      country.isEmpty ? const {} : {'X-Country': country};

  static String symbolFor(String currency) =>
      currency == 'NGN' ? '₦' : r'$';

  static String get symbol => symbolFor(code);

  /// The last config this device saw; awaited before the first frame so
  /// Naira prices never flash with a rate of 1.
  static Future<void> loadCached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_prefsKey);
      if (cached != null) _apply(jsonDecode(cached) as Map<String, dynamic>);
    } catch (_) {}
  }

  /// Fetches the current currency and exchange rate from the API.
  static Future<void> refresh() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/products/currency/'), headers: headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        _apply(jsonDecode(response.body) as Map<String, dynamic>);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefsKey, response.body);
      }
    } catch (_) {
      // Offline: keep the cached or default config.
    }
  }

  /// True once a rate is known for a non-dollar currency.
  static bool get isReady => code == 'USD' || rate > 1;

  static void _apply(Map<String, dynamic> json) {
    final serverCode = json['currency'] as String?;
    // Trust the device region for the currency; a cached config from another
    // region must not change what this device is charged in.
    if (serverCode != null && serverCode == _codeFor(country)) {
      code = serverCode;
      rate = double.tryParse('${json['rate']}') ?? rate;
    }
  }

  /// For tests.
  static void configure({required String country, double rate = 1}) {
    Currency.country = country;
    code = _codeFor(country);
    Currency.rate = rate;
  }
}

class Money {
  Money._();

  /// Formats [amount] in [currency]: "₦15,345", "₦15,345.50", "$10.23".
  /// Naira drops ".00"; dollars always show cents.
  static String format(num amount, String currency) {
    final whole = amount == amount.roundToDouble();
    final decimals = currency == 'NGN' && whole ? 0 : 2;
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: Currency.symbolFor(currency),
      decimalDigits: decimals,
    ).format(amount);
  }

  static double? _parse(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('${value ?? ''}');

  /// The shopper's price for a catalogue amount given in USD. Converted per
  /// unit and rounded to the cent, exactly as the server does at checkout.
  static double convertBase(num usd) =>
      (usd * Currency.rate * 100).roundToDouble() / 100;

  /// Formats a catalogue (USD) price in the shopper's currency.
  static String base(Object? usd, {String fallback = '—'}) {
    final value = _parse(usd);
    if (value == null) return fallback;
    // No exchange rate yet (first launch offline): show the true USD price
    // rather than a wrong Naira one.
    if (!Currency.isReady) return format(value, 'USD');
    return format(convertBase(value), Currency.code);
  }

  /// [unitUsd] x [quantity] in the shopper's currency.
  static String baseTimes(Object? unitUsd, int quantity) {
    final value = _parse(unitUsd);
    if (value == null) return '—';
    if (!Currency.isReady) return format(value * quantity, 'USD');
    return format(convertBase(value) * quantity, Currency.code);
  }

  /// Formats an amount the server already priced in [currency] (defaults to
  /// the shopper's currency).
  static String local(Object? amount,
      {String? currency, String fallback = '—'}) {
    final value = _parse(amount);
    return value == null
        ? fallback
        : format(value, currency ?? Currency.code);
  }
}
