import 'dart:convert';
import 'package:web/web.dart' as web;
import '../models/bill.dart';

/// Persists bills to the browser's localStorage so a user's split
/// survives a page refresh. This is intentionally simple — BillBuddy
/// has no backend, so "saved" means "saved on this device/browser".
class StorageService {
  static const _key = 'billbuddy_bills';

  static List<Bill> loadBills() {
    final raw = web.window.localStorage.getItem(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded
          .map((b) => Bill.fromJson(b as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Corrupt or outdated data shouldn't crash the app on load.
      return [];
    }
  }

  static void saveBills(List<Bill> bills) {
    final encoded = jsonEncode(bills.map((b) => b.toJson()).toList());
    web.window.localStorage.setItem(_key, encoded);
  }

  static void saveBill(Bill bill) {
    final bills = loadBills();
    final index = bills.indexWhere((b) => b.id == bill.id);
    if (index >= 0) {
      bills[index] = bill;
    } else {
      bills.add(bill);
    }
    saveBills(bills);
  }

  static void deleteBill(String billId) {
    final bills = loadBills()..removeWhere((b) => b.id == billId);
    saveBills(bills);
  }
}
