import 'package:flutter/foundation.dart';

class UserSession extends ChangeNotifier {
  static final UserSession _instance = UserSession._internal();
  factory UserSession() => _instance;
  UserSession._internal();

  String _email = 'andi.setiawan@cupangin.id';
  String _displayName = 'Andi Setiawan';
  String _shippingAddress = 'South Jakarta, DKI Jakarta';
  String _shoppingPreference = 'Everything';
  bool _trackingConnected = false;
  bool _notificationsEnabled = true;

  String get email => _email;
  String get displayName => _displayName;
  String get shippingAddress => _shippingAddress;
  String get shoppingPreference => _shoppingPreference;
  bool get trackingConnected => _trackingConnected;
  bool get notificationsEnabled => _notificationsEnabled;

  String get initial {
    final source = _displayName.trim().isNotEmpty ? _displayName.trim() : _email.trim();
    if (source.isEmpty) return 'A';
    return source[0].toUpperCase();
  }

  void setEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;
    _email = trimmed;
    final localPart = trimmed.split('@').first;
    if (localPart.isNotEmpty) {
      final words = localPart
          .split(RegExp(r'[._+\-]+'))
          .where((w) => w.isNotEmpty)
          .take(2)
          .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
          .toList();
      if (words.isNotEmpty) {
        _displayName = words.join(' ');
      }
    }
    notifyListeners();
  }

  void setDisplayName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _displayName = trimmed;
    notifyListeners();
  }

  void setShippingAddress(String address) {
    final trimmed = address.trim();
    if (trimmed.isEmpty) return;
    _shippingAddress = trimmed;
    notifyListeners();
  }

  void setTrackingConnected(bool connected) {
    _trackingConnected = connected;
    notifyListeners();
  }

  void setNotificationsEnabled(bool enabled) {
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  void setShoppingPreference(String preference) {
    _shoppingPreference = preference;
    notifyListeners();
  }
}