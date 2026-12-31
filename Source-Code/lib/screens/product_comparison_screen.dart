import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';

class ComparableProduct {
  const ComparableProduct({
    required this.name,
    required this.brand,
    required this.price,
    required this.unit,
    required this.ingredients,
    required this.qualityScore,
    required this.qualityNote,
    required this.expiryDate,
  });

  final String name;
  final String brand;
  final double price;
  final String unit;
  final String ingredients;
  final double qualityScore;
  final String qualityNote;
  final String expiryDate;
}

class ProductComparisonScreen extends StatefulWidget {
  const ProductComparisonScreen({super.key});

  @override
  State<ProductComparisonScreen> createState() =>
      _ProductComparisonScreenState();
}

class _ProductComparisonScreenState extends State<ProductComparisonScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;

  static const List<ComparableProduct> _products = [
    ComparableProduct(
      name: 'Fresh Whole Milk',
      brand: 'Amul Gold',
      price: 68,
      unit: '1 L',
      ingredients: 'Pasteurized full cream milk, Vitamin A & D.',
      qualityScore: 4.7,
      qualityNote: 'Rich cream, minimal processing.',
      expiryDate: '2027-01-15',
    ),
    ComparableProduct(
      name: 'Toned Milk',
      brand: 'Mother Dairy',
      price: 56,
      unit: '1 L',
      ingredients: 'Pasteurized toned milk, milk solids, Vitamin A & D.',
      qualityScore: 4.4,
      qualityNote: 'Lower fat, good everyday value.',
      expiryDate: '2027-01-12',
    ),
    ComparableProduct(
      name: 'Whole Wheat Bread',
      brand: 'Harvest Gold',
      price: 45,
      unit: '400 g',
      ingredients: 'Whole wheat flour (55%), water, yeast, salt, soya flour.',
      qualityScore: 4.6,
      qualityNote: 'Higher fiber, less refined flour.',
      expiryDate: '2027-01-05',
    ),
    ComparableProduct(
      name: 'Classic White Bread',
      brand: 'Britannia',
      price: 40,
      unit: '400 g',
      ingredients: 'Refined wheat flour, water, sugar, yeast, vegetable oil.',
      qualityScore: 4.0,
      qualityNote: 'Soft texture, lower fiber.',
      expiryDate: '2027-01-08',
    ),
  ];

  int _leftIndex = 0;
  int _rightIndex = 1;

  @override
  void initState() {
    super.initState();
    _reader.addListener(_onReaderChanged);
  }

  @override
  void dispose() {
    _reader.removeListener(_onReaderChanged);
    super.dispose();
  }

  void _onReaderChanged() {
    if (mounted) setState(() {});
  }

  double _valueScore(ComparableProduct p) => (p.qualityScore / p.price) * 100;

  String _recommendation(ComparableProduct a, ComparableProduct b) {
    final valueA = _valueScore(a);
    final valueB = _valueScore(b);
    final winner = valueA >= valueB ? a : b;
    final loser = valueA >= valueB ? b : a;
    final priceDiff = (loser.price - winner.price).abs().toStringAsFixed(0);

    if (winner.price < loser.price) {
      return '${winner.name} (${winner.brand}) offers better value: ₹$priceDiff cheaper with quality ${winner.qualityScore}/5.';
    }
    if (winner.price > loser.price) {
      return '${winner.name} (${winner.brand}) offers better value for quality (${winner.qualityScore}/5 vs ${loser.qualityScore}/5) despite costing ₹$priceDiff more.';
    }
    return '${winner.name} (${winner.brand}) offers better value at the same price with quality ${winner.qualityScore}/5.';
  }

  void _readComparisonAloud() {
    final a = _products[_leftIndex];
    final b = _products[_rightIndex];
    final message =
        'Comparing ${a.name} by ${a.brand} and ${b.name} by ${b.brand}. '
        '${a.name} costs ${a.price.toStringAsFixed(0)} rupees, quality ${a.qualityScore} out of 5, expiry ${a.expiryDate}. '
        '${b.name} costs ${b.price.toStringAsFixed(0)} rupees, quality ${b.qualityScore} out of 5, expiry ${b.expiryDate}. '
        '${_recommendation(a, b)}';

    _reader.speak(message);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reading product comparison aloud...')),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required String label,
    required String leftValue,
    required String rightValue,
    bool highlightLeft = false,
    bool highlightRight = false,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: highlightLeft
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      leftValue,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            highlightLeft ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: highlightRight
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      rightValue,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            highlightRight ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final left = _products[_leftIndex];
    final right = _products[_rightIndex];
    final isSpeaking = _reader.isSpeaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Comparison'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _leftIndex,
                    decoration: const InputDecoration(
                      labelText: 'Product A',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (var i = 0; i < _products.length; i++)
                        DropdownMenuItem(
                          value: i,
                          child: Text(
                            _products[i].name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _leftIndex = value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _rightIndex,
                    decoration: const InputDecoration(
                      labelText: 'Product B',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (var i = 0; i < _products.length; i++)
                        DropdownMenuItem(
                          value: i,
                          child: Text(
                            _products[i].name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _rightIndex = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildRow(
              context,
              label: 'Price',
              leftValue: '₹${left.price.toStringAsFixed(0)} (${left.unit})',
              rightValue: '₹${right.price.toStringAsFixed(0)} (${right.unit})',
              highlightLeft: left.price < right.price,
              highlightRight: right.price < left.price,
            ),
            _buildRow(
              context,
              label: 'Ingredients',
              leftValue: left.ingredients,
              rightValue: right.ingredients,
            ),
            _buildRow(
              context,
              label: 'Quality',
              leftValue: '${left.qualityScore}/5 — ${left.qualityNote}',
              rightValue: '${right.qualityScore}/5 — ${right.qualityNote}',
              highlightLeft: left.qualityScore > right.qualityScore,
              highlightRight: right.qualityScore > left.qualityScore,
            ),
            _buildRow(
              context,
              label: 'Expiry Date',
              leftValue: left.expiryDate,
              rightValue: right.expiryDate,
              highlightLeft: left.expiryDate.compareTo(right.expiryDate) > 0,
              highlightRight: right.expiryDate.compareTo(left.expiryDate) > 0,
            ),
            _buildRow(
              context,
              label: 'Value Score (Quality per ₹)',
              leftValue: _valueScore(left).toStringAsFixed(2),
              rightValue: _valueScore(right).toStringAsFixed(2),
              highlightLeft: _valueScore(left) >= _valueScore(right),
              highlightRight: _valueScore(right) > _valueScore(left),
            ),
            const SizedBox(height: 6),
            Card(
              color: colors.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: colors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _recommendation(left, right),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _readComparisonAloud,
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Announce Best Value'),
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
    );
  }
}
