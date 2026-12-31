import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';

class IngredientsReaderScreen extends StatefulWidget {
  const IngredientsReaderScreen({super.key});

  @override
  State<IngredientsReaderScreen> createState() =>
      _IngredientsReaderScreenState();
}

class _IngredientsReaderScreenState extends State<IngredientsReaderScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;
  final TextEditingController _ingredientsController = TextEditingController();

  static const List<Map<String, String>> _sampleProducts = [
    {
      'product': 'Whole Wheat Bread (400 g)',
      'ingredients':
          'Whole Wheat Flour (55%), Water, Refined Wheat Flour, Yeast, Sugar, Edible Vegetable Oil (Palm), Iodized Salt, Soya Flour, Emulsifiers (E471, E481), Preservative (E282).',
      'allergens': 'Contains Wheat (Gluten) and Soya.',
    },
    {
      'product': 'Fresh Whole Milk (1 L)',
      'ingredients':
          'Pasteurized Full Cream Milk, Vitamin A, Vitamin D.',
      'allergens': 'Contains Milk.',
    },
    {
      'product': 'Greek Yogurt (90 g)',
      'ingredients':
          'Pasteurized Toned Milk, Milk Solids, Active Lactic Cultures (S. thermophilus, L. bulgaricus).',
      'allergens': 'Contains Milk.',
    },
    {
      'product': 'Oat & Almond Granola (500 g)',
      'ingredients':
          'Rolled Oats (62%), Honey, Roasted Almonds (10%), Sunflower Oil, Flax Seeds, Cinnamon, Sea Salt, Natural Vanilla Flavor.',
      'allergens': 'Contains Tree Nuts (Almonds). May contain traces of Milk and Peanuts.',
    },
  ];

  int _sampleIndex = 0;
  String? _productName;
  String? _allergenNote;

  @override
  void initState() {
    super.initState();
    _reader.addListener(_onReaderChanged);
  }

  @override
  void dispose() {
    _reader.removeListener(_onReaderChanged);
    _ingredientsController.dispose();
    super.dispose();
  }

  void _onReaderChanged() {
    if (mounted) setState(() {});
  }

  void _readIngredientsAloud() {
    final text = _ingredientsController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scan or enter an ingredients list first.')),
      );
      return;
    }

    final prefix = _productName != null ? '$_productName. ' : '';
    final allergenSuffix =
        _allergenNote != null && _allergenNote!.isNotEmpty
            ? ' Allergen warning: $_allergenNote'
            : '';
    final fullSpeech = '${prefix}Ingredients: $text$allergenSuffix';

    _reader.speak(fullSpeech);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reading ingredients aloud at ${_reader.speechRate.toStringAsFixed(1)}x speed...',
        ),
      ),
    );
  }

  void _scanSampleIngredients() {
    final sample = _sampleProducts[_sampleIndex % _sampleProducts.length];
    _sampleIndex++;

    setState(() {
      _productName = sample['product'];
      _ingredientsController.text = sample['ingredients']!;
      _allergenNote = sample['allergens'];
    });

    _readIngredientsAloud();
  }

  void _clear() {
    _reader.stop();
    _ingredientsController.clear();
    setState(() {
      _productName = null;
      _allergenNote = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSpeaking = _reader.isSpeaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingredients Reader'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Container(
              height: 170,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 260,
                    height: 96,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _productName != null
                            ? Colors.greenAccent
                            : colors.primaryContainer,
                        width: 2.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.list_alt,
                        color: Colors.white54,
                        size: 48,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    child: Text(
                      _productName != null
                          ? 'Ingredients captured'
                          : 'Align camera with ingredients list',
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
              onPressed: _scanSampleIngredients,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.document_scanner),
              label: const Text('Scan & Read Ingredients'),
            ),
            const SizedBox(height: 20),
            if (_productName != null) ...[
              Text(
                _productName!,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _ingredientsController,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: 'Complete Ingredients List',
                hintText: 'Scanned or pasted ingredients appear here...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            if (_allergenNote != null) ...[
              const SizedBox(height: 12),
              Card(
                color: colors.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: colors.onErrorContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _allergenNote!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _readIngredientsAloud,
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Read Full List'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: isSpeaking ? _reader.stop : _clear,
                  icon: Icon(isSpeaking ? Icons.stop : Icons.clear),
                  label: Text(isSpeaking ? 'Stop' : 'Clear'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
