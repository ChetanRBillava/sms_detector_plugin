import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'package:sms_detector/sms_detector.dart';

void main() {
  runApp(const MyApp());
}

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
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: SmsHomePage());
  }
}

class SmsHomePage extends StatefulWidget {
  const SmsHomePage({super.key});

  @override
  State<SmsHomePage> createState() => _SmsHomePageState();
}

class _SmsHomePageState extends State<SmsHomePage> {
  final SmsDetector _plugin = SmsDetector();
  final SmsLocalStore _localStore = SmsLocalStore();
  StreamSubscription<IncomingSms>? _subscription;

  String _status = 'Initializing...';
  bool _hasNewSms = false;
  List<IncomingSms> _messages = [];

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    final status = await Permission.sms.request();

    if (!status.isGranted) {
      setState(() {
        _status = 'SMS permission denied';
      });
      return;
    }

    final savedHistory = await _plugin.getSmsHistory(limit: 5);
    final hasNew = await _plugin.hasNewSms();

    setState(() {
      _messages = savedHistory.reversed.toList();
      _hasNewSms = hasNew;
      _status = 'Listening for incoming SMS...';
    });

    _subscription = _plugin.incomingSmsStream.listen((sms) async {
      await _localStore.saveLastOpenedSms(sms);

      setState(() {
        _messages.insert(0, sms);
        _hasNewSms = true;
      });
    });
  }

  Future<void> _markAsRead() async {
    await _plugin.markSmsAsRead();
    setState(() {
      _hasNewSms = false;
    });
  }

  Future<void> _clearHistory() async {
    await _plugin.clearSmsHistory();
    setState(() {
      _messages = [];
      _hasNewSms = false;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  String _formatTime(int millis) {
    final dt = DateTime.fromMillisecondsSinceEpoch(millis);
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Background Detection'),
        actions: [
          if (_hasNewSms)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Center(child: Icon(Icons.mark_email_unread)),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(_status),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _markAsRead,
                    child: const Text('Mark as Read'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _clearHistory,
                    child: const Text('Clear History'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child:
                  _messages.isEmpty
                      ? const Center(child: Text('No SMS received yet'))
                      : ListView.builder(
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final sms = _messages[index];
                          return Card(
                            child: ListTile(
                              title: Text(
                                sms.address?.isNotEmpty == true
                                    ? sms.address!
                                    : 'Unknown sender',
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(sms.body),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Received: ${_formatTime(sms.timestamp)} | Parts: ${sms.partsCount}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
