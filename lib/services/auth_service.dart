import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _loggedInKey = 'is_logged_in';
  static const _contactKey = 'user_contact';
  static const _nameKey = 'user_name';
  static const _roleKey = 'user_role';
  static const _userIdKey = 'user_id';
  static const _tokenKey = 'user_token';
  static const _clientIdKey = 'client_id';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loggedInKey) ?? false;
  }

  static Future<String?> getSavedContact() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_contactKey);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nameKey);
  }

  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final storedUserId = prefs.getString(_userIdKey);
    if (storedUserId != null && storedUserId.isNotEmpty) {
      return storedUserId;
    }

    final token = prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return null;
    return _extractUserIdFromToken(token);
  }

  static Future<String?> getClientId() async {
    final prefs = await SharedPreferences.getInstance();
    final storedClientId = prefs.getString(_clientIdKey);
    if (storedClientId != null && storedClientId.isNotEmpty) {
      return storedClientId;
    }

    final token = prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return null;
    return _extractClientIdFromToken(token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> login(
    String contact, {
    String? name,
    String? role,
    String? userId,
    String? token,
    String? clientId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, true);
    await prefs.setString(_contactKey, contact);
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_clientIdKey);
    if (name != null && name.isNotEmpty) {
      await prefs.setString(_nameKey, name);
    }
    if (role != null && role.isNotEmpty) {
      await prefs.setString(_roleKey, role);
    }
    if (userId != null && userId.isNotEmpty) {
      await prefs.setString(_userIdKey, userId);
    }
    if (clientId != null && clientId.isNotEmpty) {
      await prefs.setString(_clientIdKey, clientId);
    }
    if (token != null && token.isNotEmpty) {
      await prefs.setString(_tokenKey, token);
      final derivedUserId = _extractUserIdFromToken(token);
      if (derivedUserId != null && derivedUserId.isNotEmpty) {
        await prefs.setString(_userIdKey, derivedUserId);
      }
      final derivedClientId = _extractClientIdFromToken(token);
      if (derivedClientId != null && derivedClientId.isNotEmpty) {
        await prefs.setString(_clientIdKey, derivedClientId);
      }
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInKey);
    await prefs.remove(_contactKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_tokenKey);
    await prefs.remove(_clientIdKey);
  }

  static String? _extractUserIdFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(decoded);
      if (payload is Map<String, dynamic>) {
        final id = payload['id'] ?? payload['userId'] ?? payload['sub'];
        return id?.toString();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static String? _extractClientIdFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(decoded);
      if (payload is Map<String, dynamic>) {
        final clientId = payload['client_id'] ?? payload['clientId'] ?? payload['client']?['id'] ?? payload['client'];
        return clientId?.toString();
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
