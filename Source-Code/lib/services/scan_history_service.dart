import 'package:flutter/foundation.dart';

import '../screens/barcode_scanner_screen.dart';

class ScanHistoryEntry {
  const ScanHistoryEntry({
    required this.product,
    required this.scannedAt,
  });

  final GroceryProduct product;
  final DateTime scannedAt;
}

class ScanHistoryService extends ChangeNotifier {
  ScanHistoryService._();

  static final ScanHistoryService instance = ScanHistoryService._();

  final List<ScanHistoryEntry> _entries = [];

  List<ScanHistoryEntry> get entries => List.unmodifiable(_entries);

  void add(GroceryProduct product) {
    _entries.removeWhere((e) => e.product.barcode == product.barcode);
    _entries.insert(
      0,
      ScanHistoryEntry(product: product, scannedAt: DateTime.now()),
    );
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= _entries.length) return;
    _entries.removeAt(index);
    notifyListeners();
  }

  void clear() {
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }
}
