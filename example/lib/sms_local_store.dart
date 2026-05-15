import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_detector/sms_detector.dart';

class SmsLocalStore {
  static const _lastSeenSmsTimestampKey = 'last_seen_sms_timestamp';
  static const _lastOpenedSmsKey = 'last_opened_sms';

  Future<void> saveLastOpenedSms(IncomingSms sms) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastOpenedSmsKey, jsonEncode(sms.toMap()));
    await prefs.setInt(_lastSeenSmsTimestampKey, sms.timestamp);
  }

  Future<int?> getLastSeenTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs.getInt(_lastSeenSmsTimestampKey);
  }

  Future<Map<String, dynamic>?> getLastOpenedSms() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final jsonString = prefs.getString(_lastOpenedSmsKey);
    if (jsonString == null) return null;
    return Map<String, dynamic>.from(jsonDecode(jsonString));
  }

  Future<void> clearAppCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastSeenSmsTimestampKey);
    await prefs.remove(_lastOpenedSmsKey);
  }
}
