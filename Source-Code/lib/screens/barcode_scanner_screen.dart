import 'package:material_ui/material_ui.dart';

import '../services/scan_history_service.dart';
import '../services/voice_reader_service.dart';
import 'product_info_screen.dart';

class GroceryProduct {
  const GroceryProduct({
    required this.barcode,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.unit,
  });

  final String barcode;
  final String name;
  final String brand;
  final String category;
  final String price;
  final String unit;
}

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  static const List<GroceryProduct> _catalog = [
    GroceryProduct(
      barcode: '8901058852429',
      name: 'Fresh Whole Milk',
      brand: 'Amul',
      category: 'Dairy',
      price: '₹68',
      unit: '1 L',
    ),
    GroceryProduct(
      barcode: '8901491101837',
      name: 'Whole Wheat Bread',
      brand: 'Harvest Gold',
      category: 'Bakery',
      price: '₹45',
      unit: '400 g',
    ),
    GroceryProduct(
      barcode: '8901030865411',
      name: 'Basmati Rice',
      brand: 'India Gate',
      category: 'Grains',
      price: '₹195',
      unit: '1 kg',
    ),
    GroceryProduct(
      barcode: '8901262150112',
      name: 'Greek Yogurt',
      brand: 'Epigamia',
      category: 'Dairy',
      price: '₹60',
      unit: '90 g',
    ),
    GroceryProduct(
      barcode: '0123456789012',
      name: 'Organic Red Apples',
      brand: 'FreshFarm',
      category: 'Produce',
      price: '₹140',
      unit: '500 g',
    ),
  ];

  final TextEditingController _barcodeController = TextEditingController();
  GroceryProduct? _identifiedProduct;
  String? _errorMessage;
  int _sampleIndex = 0;

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  void _lookupBarcode(String rawCode) {
    final code = rawCode.trim();
    if (code.isEmpty) {
      setState(() {
        _identifiedProduct = null;
        _errorMessage = 'Please scan or enter a barcode number.';
      });
      return;
    }

    final match = _catalog.where((item) => item.barcode == code).firstOrNull;
    setState(() {
      _identifiedProduct = match;
      _errorMessage = match == null
          ? 'No grocery product found for barcode "$code".'
          : null;
    });

    if (match != null) {
      ScanHistoryService.instance.add(match);
      VoiceReaderService.instance.speak(
        '${match.name}, by ${match.brand}. Category: ${match.category}. Price: ${match.price}, ${match.unit}.',
      );
    }
  }

  void _simulateCameraScan() {
    final sample = _catalog[_sampleIndex % _catalog.length];
    _sampleIndex++;
    _barcodeController.text = sample.barcode;
    _lookupBarcode(sample.barcode);
  }

  void _resetScanner() {
    _barcodeController.clear();
    setState(() {
      _identifiedProduct = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Barcode Scanner'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 240,
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _identifiedProduct != null
                            ? Colors.greenAccent
                            : colors.primaryContainer,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  Container(
                    width: 220,
                    height: 2,
                    color: _identifiedProduct != null
                        ? Colors.greenAccent
                        : Colors.redAccent,
                  ),
                  Positioned(
                    bottom: 16,
                    child: Text(
                      _identifiedProduct != null
                          ? 'Barcode detected'
                          : 'Align grocery barcode inside frame',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _simulateCameraScan,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan Grocery Barcode'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _barcodeController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Or enter barcode manually',
                hintText: 'e.g. 8901058852429',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                suffixIcon: IconButton(
                  onPressed: () => _lookupBarcode(_barcodeController.text),
                  icon: const Icon(Icons.search),
                  tooltip: 'Identify product',
                ),
              ),
              onSubmitted: _lookupBarcode,
            ),
            const SizedBox(height: 20),
            if (_errorMessage != null)
              Card(
                color: colors.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _errorMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (_identifiedProduct != null)
              Card(
                color: colors.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Product Identified',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _identifiedProduct!.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_identifiedProduct!.brand} • ${_identifiedProduct!.category} • ${_identifiedProduct!.unit}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Price: ${_identifiedProduct!.price}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Barcode: ${_identifiedProduct!.barcode}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ProductInfoScreen(
                                      product: _identifiedProduct!,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.info_outline),
                              label: const Text('Full Details'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: _resetScanner,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Scan Another'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
