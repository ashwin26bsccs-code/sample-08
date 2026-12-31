import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';

class PriceReaderScreen extends StatefulWidget {
  const PriceReaderScreen({super.key});

  @override
  State<PriceReaderScreen> createState() => _PriceReaderScreenState();
}

class _PriceReaderScreenState extends State<PriceReaderScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;
  final TextEditingController _inputController = TextEditingController();

  static const List<Map<String, String>> _sampleTags = [
    {
      'product': 'Fresh Whole Milk (1 L)',
      'price': '₹68',
      'spoken': 'Fresh Whole Milk, 1 liter, price is 68 rupees.',
    },
    {
      'product': 'Whole Wheat Bread (400 g)',
      'price': '₹45',
      'spoken': 'Whole Wheat Bread, 400 grams, price is 45 rupees.',
    },
    {
      'product': 'Basmati Rice (1 kg)',
      'price': '₹195',
      'spoken': 'Basmati Rice, 1 kilogram, price is 195 rupees.',
    },
    {
      'product': 'Organic Red Apples (500 g)',
      'price': '₹140',
      'spoken': 'Organic Red Apples, 500 grams, price is 140 rupees.',
    },
  ];

  static final RegExp _pricePattern = RegExp(
    r'(?:₹|Rs\.?|\$)\s*(\d+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  int _sampleIndex = 0;
  String? _detectedProduct;
  String? _detectedPrice;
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

  void _announcePrice(String text) {
    _reader.speak(text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Announcing: $text')),
    );
  }

  void _detectSamplePrice() {
    final tag = _sampleTags[_sampleIndex % _sampleTags.length];
    _sampleIndex++;

    setState(() {
      _detectedProduct = tag['product'];
      _detectedPrice = tag['price'];
      _errorMessage = null;
      _inputController.text = '${tag['product']} - MRP ${tag['price']}';
    });

    _announcePrice(tag['spoken']!);
  }

  void _detectFromInput(String rawText) {
    final match = _pricePattern.firstMatch(rawText);
    if (match == null) {
      setState(() {
        _errorMessage = 'No price detected. Try e.g. "Milk MRP ₹68".';
      });
      return;
    }

    final amount = match.group(1)!;
    final symbol = rawText.contains('\$') ? '\$' : '₹';
    final spokenCurrency = symbol == '\$' ? 'dollars' : 'rupees';
    final priceText = '$symbol$amount';

    setState(() {
      _detectedProduct = 'Scanned Price Tag';
      _detectedPrice = priceText;
      _errorMessage = null;
    });

    _announcePrice('Detected price is $amount $spokenCurrency.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSpeaking = _reader.isSpeaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Price Reader'),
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
                        color: _detectedPrice != null
                            ? Colors.greenAccent
                            : colors.primaryContainer,
                        width: 2.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        _detectedPrice ?? '₹ --.--',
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
                      _detectedPrice != null
                          ? 'Price detected and announced'
                          : 'Point camera at a price tag',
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
              onPressed: _detectSamplePrice,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.price_check),
              label: const Text('Detect & Announce Price'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _inputController,
              decoration: InputDecoration(
                labelText: 'Or enter price tag text',
                hintText: 'e.g. Milk MRP ₹68',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: 'Detect price',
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
            if (_detectedPrice != null)
              Card(
                color: colors.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _detectedProduct ?? 'Product',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _detectedPrice!,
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
                              onPressed: () => _announcePrice(
                                '${_detectedProduct ?? 'Product'}, price is $_detectedPrice.',
                              ),
                              icon: const Icon(Icons.volume_up),
                              label: const Text('Repeat Price'),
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
