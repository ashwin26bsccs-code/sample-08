import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';

class QuantityReaderScreen extends StatefulWidget {
  const QuantityReaderScreen({super.key});

  @override
  State<QuantityReaderScreen> createState() => _QuantityReaderScreenState();
}

class _QuantityReaderScreenState extends State<QuantityReaderScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;
  final TextEditingController _inputController = TextEditingController();

  static const List<Map<String, String>> _sampleItems = [
    {
      'product': 'Fresh Whole Milk',
      'value': '1 L',
      'type': 'Volume',
      'spoken': 'Fresh Whole Milk, volume is 1 liter.',
    },
    {
      'product': 'Whole Wheat Bread',
      'value': '400 g',
      'type': 'Weight',
      'spoken': 'Whole Wheat Bread, net weight is 400 grams.',
    },
    {
      'product': 'Basmati Rice',
      'value': '1 kg',
      'type': 'Weight',
      'spoken': 'Basmati Rice, net weight is 1 kilogram.',
    },
    {
      'product': 'Orange Juice',
      'value': '500 ml',
      'type': 'Volume',
      'spoken': 'Orange Juice, volume is 500 milliliters.',
    },
    {
      'product': 'Farm Fresh Eggs',
      'value': '6 pieces',
      'type': 'Count',
      'spoken': 'Farm Fresh Eggs, quantity is 6 pieces.',
    },
  ];

  static final RegExp _quantityPattern = RegExp(
    r'(\d+(?:\.\d+)?)\s*(kg|kilograms?|g|grams?|mg|l|liters?|litres?|ml|oz|lb|pcs|pieces?|pack|count)\b',
    caseSensitive: false,
  );

  int _sampleIndex = 0;
  String? _productName;
  String? _detectedValue;
  String? _measurementType;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _reader.addListener(_onReaderChanged);
  }

  @override
  void dispose() {
    _reader.removeListener(_onReaderChanged);
    _inputController.dispose();
    super.dispose();
  }

  void _onReaderChanged() {
    if (mounted) setState(() {});
  }

  String _classifyUnit(String unit) {
    final u = unit.toLowerCase();
    if (u.startsWith('l') && u != 'lb' || u == 'ml') return 'Volume';
    if (u == 'pcs' || u.startsWith('piece') || u == 'pack' || u == 'count') {
      return 'Count';
    }
    return 'Weight';
  }

  void _announce(String text) {
    _reader.speak(text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Announcing: $text')),
    );
  }

  void _detectSample() {
    final item = _sampleItems[_sampleIndex % _sampleItems.length];
    _sampleIndex++;

    setState(() {
      _productName = item['product'];
      _detectedValue = item['value'];
      _measurementType = item['type'];
      _errorMessage = null;
      _inputController.text = '${item['product']} Net ${item['value']}';
    });

    _announce(item['spoken']!);
  }

  void _detectFromInput(String rawText) {
    final match = _quantityPattern.firstMatch(rawText);
    if (match == null) {
      setState(() {
        _errorMessage =
            'No quantity found. Try e.g. "Rice 1 kg" or "Juice 500 ml".';
      });
      return;
    }

    final amount = match.group(1)!;
    final unit = match.group(2)!;
    final type = _classifyUnit(unit);
    final formatted = '$amount $unit';

    setState(() {
      _productName = 'Scanned Product';
      _detectedValue = formatted;
      _measurementType = type;
      _errorMessage = null;
    });

    _announce('Detected $type is $formatted.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSpeaking = _reader.isSpeaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quantity Reader'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Container(
              height: 190,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 240,
                    height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _detectedValue != null
                            ? Colors.greenAccent
                            : colors.primaryContainer,
                        width: 2.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        _detectedValue ?? '-- kg / ml',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    child: Text(
                      _detectedValue != null
                          ? 'Quantity detected and announced'
                          : 'Point camera at net weight or volume',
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
              onPressed: _detectSample,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.scale),
              label: const Text('Detect & Announce Quantity'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _inputController,
              decoration: InputDecoration(
                labelText: 'Or enter label text',
                hintText: 'e.g. Milk 1 L or Bread 400 g',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: 'Detect quantity',
                  onPressed: () => _detectFromInput(_inputController.text),
                ),
              ),
              onSubmitted: _detectFromInput,
            ),
            const SizedBox(height: 20),
            if (_errorMessage != null)
              Card(
                color: colors.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: colors.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (_detectedValue != null)
              Card(
                color: colors.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_productName ?? 'Product'} • ${_measurementType ?? 'Quantity'}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _detectedValue!,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () => _announce(
                                '${_productName ?? 'Product'}, ${_measurementType ?? 'quantity'} is $_detectedValue.',
                              ),
                              icon: const Icon(Icons.volume_up),
                              label: const Text('Repeat Quantity'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: isSpeaking ? _reader.stop : null,
                            icon: const Icon(Icons.stop),
                            label: const Text('Stop'),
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
