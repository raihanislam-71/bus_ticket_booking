import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/booked_ticket.dart';
import 'secure_storage_service.dart';

/// Persists booked tickets in encrypted secure storage.
class BookingStorageService {
  static const String _storageKey = 'saved_booked_tickets';
  static const String _unreadKey = 'has_unread_booking';

  final SecureStorageService _secure;
  final ValueNotifier<bool> hasNewBooking = ValueNotifier<bool>(false);
  bool _hasExplicitUnreadUpdate = false;

  BookingStorageService({SecureStorageService? secureStorage})
      : _secure = secureStorage ??
            (Get.isRegistered<SecureStorageService>()
                ? Get.find<SecureStorageService>()
                : SecureStorageService()) {
    _loadUnreadFlag();
  }

  Future<void> _loadUnreadFlag() async {
    final preferences = await SharedPreferences.getInstance();
    if (_hasExplicitUnreadUpdate) return;
    hasNewBooking.value = preferences.getBool(_unreadKey) ?? false;
  }

  Future<void> clearNewBooking() async {
    _hasExplicitUnreadUpdate = true;
    hasNewBooking.value = false;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_unreadKey, false);
  }

  Future<List<BookedTicket>> getTickets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = await _secure.readOrMigrate(
      key: _storageKey,
      legacyRead: () async {
        final legacyList = prefs.getStringList(_storageKey);
        if (legacyList == null) return null;
        return jsonEncode(legacyList.map((e) => jsonDecode(e)).toList());
      },
      legacyDelete: () => prefs.remove(_storageKey),
    );
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => BookedTicket.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTicket(BookedTicket ticket) async {
    _hasExplicitUnreadUpdate = true;
    hasNewBooking.value = true;
    final tickets = await getTickets();
    tickets.removeWhere((saved) => saved.bookingId == ticket.bookingId);
    tickets.insert(0, ticket);
    await _secure.write(
      _storageKey,
      jsonEncode(tickets.map((saved) => saved.toJson()).toList()),
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_unreadKey, true);
  }

  Future<void> deleteTicket(String bookingId) async {
    final tickets = await getTickets();
    tickets.removeWhere((saved) => saved.bookingId == bookingId);
    await _secure.write(
      _storageKey,
      jsonEncode(tickets.map((saved) => saved.toJson()).toList()),
    );
  }
}
