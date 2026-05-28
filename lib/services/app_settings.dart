import 'package:flutter/material.dart';
import 'firestore_service.dart';

/// Global application settings singleton.
/// Manages theme, currency, and language with Firestore persistence.
class AppSettings extends ChangeNotifier {
  static final AppSettings _instance = AppSettings._();
  factory AppSettings() => _instance;
  AppSettings._();

  ThemeMode _themeMode = ThemeMode.light;
  String _currency = 'LKR';
  String _language = 'English';
  bool _loaded = false;

  ThemeMode get themeMode => _themeMode;
  String get currency => _currency;
  String get language => _language;
  bool get isDark => _themeMode == ThemeMode.dark;
  bool get loaded => _loaded;

  // Exchange rates relative to LKR (base currency stored in Firestore)
  static const Map<String, double> exchangeRates = {
    'LKR': 1.0,
    'USD': 0.0031,
    'INR': 0.26,
  };

  static const Map<String, String> currencySymbols = {
    'LKR': 'Rs',
    'USD': '\$',
    'INR': '₹',
  };

  String get currSymbol => currencySymbols[_currency] ?? _currency;

  void setTheme(bool dark) {
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    _saveToFirestore();
  }

  void setCurrency(String code) {
    _currency = code;
    notifyListeners();
    _saveToFirestore();
  }

  void setLanguage(String lang) {
    _language = lang;
    notifyListeners();
    _saveToFirestore();
  }

  /// Format a price (stored as LKR) into the selected currency.
  String formatPrice(double priceLKR) {
    final rate = exchangeRates[_currency] ?? 1.0;
    final converted = priceLKR * rate;
    return '$currSymbol ${converted.toStringAsFixed(2)}';
  }

  /// Load settings from a Firestore user-profile map.
  void loadFromProfile(Map<String, dynamic>? data) {
    if (data == null) return;
    final dark = data['isDarkMode'] as bool? ?? false;
    final curr = data['currency'] as String? ?? 'LKR';
    final lang = data['language'] as String? ?? 'English';

    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    _currency = curr;
    _language = lang;
    _loaded = true;
    notifyListeners();
  }

  void _saveToFirestore() {
    try {
      FirestoreService().updateUserSettings(
        isDarkMode: isDark,
        currency: _currency,
        language: _language,
      );
    } catch (_) {}
  }
}
