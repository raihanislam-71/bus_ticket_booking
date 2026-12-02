import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/booked_ticket.dart';

class BookingStorageService {
  static const String _storageKey = 'saved_booked_tickets';
  static const String _unreadKey = 'has_unread_booking';

  final ValueNotifier<bool> hasNewBooking = ValueNotifier<bool>(false);
  bool _hasExplicitUnreadUpdate = false;

  BookingStorageService() {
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
    final preferences = await SharedPreferences.getInstance();
    final storedTickets = preferences.getStringList(_storageKey) ?? const [];
    return storedTickets
        .map(
          (ticketJson) => BookedTicket.fromJson(
            jsonDecode(ticketJson) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<void> saveTicket(BookedTicket ticket) async {
    _hasExplicitUnreadUpdate = true;
    hasNewBooking.value = true;
    final preferences = await SharedPreferences.getInstance();
    final tickets = await getTickets();
    tickets.removeWhere((saved) => saved.bookingId == ticket.bookingId);
    tickets.insert(0, ticket);
    final stored = await preferences.setStringList(
      _storageKey,
      tickets.map((saved) => jsonEncode(saved.toJson())).toList(),
    );
    if (!stored) {
      throw StateError('The ticket could not be saved on this device.');
    }
    await preferences.setBool(_unreadKey, true);
  }

  Future<void> deleteTicket(String bookingId) async {
    final preferences = await SharedPreferences.getInstance();
    final tickets = await getTickets();
    tickets.removeWhere((saved) => saved.bookingId == bookingId);
    await preferences.setStringList(
      _storageKey,
      tickets.map((saved) => jsonEncode(saved.toJson())).toList(),
    );
  }
}
