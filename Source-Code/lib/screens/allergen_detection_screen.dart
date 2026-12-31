import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';

class AllergenDetectionScreen extends StatefulWidget {
  const AllergenDetectionScreen({super.key});

  @override
  State<AllergenDetectionScreen> createState() =>
      _AllergenDetectionScreenState();
}

class _AllergenDetectionScreenState extends State<AllergenDetectionScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;
  final TextEditingController _labelController = TextEditingController();

  static const Map<String, List<String>> _allergenKeywords = {
    'Peanuts': ['peanut', 'peanuts', 'groundnut'],
    'Milk': ['milk', 'dairy', 'lactose', 'whey', 'butter', 'cheese', 'cream'],
    'Gluten': ['gluten', 'wheat', 'barley', 'rye'],
    'Tree Nuts': ['almond', 'almonds', 'cashew', 'walnut', 'hazelnut', 'tree nut'],
    'Soy': ['soy', 'soya', 'soybean'],
    'Eggs': ['egg', 'eggs'],
  };

  static const List<Map<String, String>> _sampleLabels = [
    {
      'product': 'Peanut Butter Cookies (200 g)',
      'text':
          'Ingredients: Wheat flour (gluten), roasted peanuts, butter (milk), sugar, eggs, soya lecithin. Expiry Date: 2027-02-10.',
    },
    {
      'product': 'Whole Wheat Bread (400 g)',
      'text':
          'Ingredients: Whole wheat flour (gluten), water, yeast, salt, soya flour. Best Before: 2026-12-20.',
    },
    {
      'product': 'Fresh Whole Milk (1 L)',
      'text':
          'Ingredients: Pasteurized full cream milk, Vitamin A & D. Expiry Date: 2027-01-15.',
    },
    {
      'product': 'Plain Basmati Rice (1 kg)',
      'text':
          'Ingredients: 100% aged basmati rice. Expiry Date: 2027-08-30.',
    },
  ];

  int _sampleIndex = 0;
  String? _productName;
  List<String> _detectedAllergens = [];
  String? _expiryDateText;
  bool? _isExpired;
  bool _hasScanned = false;

  @override
  void initState() {
    super.initState();
    _reader.addListener(_onReaderChanged);
  }

  @override
  void dispose() {
    _reader.removeListener(_onReaderChanged);
    _labelController.dispose();
    super.dispose();
  }

  void _onReaderChanged() {
    if (mounted) setState(() {});
  }

  DateTime? _parseDate(String raw) {
    final cleaned = raw.trim();
    final iso = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(cleaned);
    if (iso != null) {
      return DateTime(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }
    final dmy = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(cleaned);
    if (dmy != null) {
      return DateTime(
        int.parse(dmy.group(3)!),
        int.parse(dmy.group(2)!),
        int.parse(dmy.group(1)!),
      );
    }
    return null;
  }

  void _analyzeText(String rawText, {String? productName}) {
    final lower = rawText.toLowerCase();
    final found = <String>[];

    for (final entry in _allergenKeywords.entries) {
      if (entry.value.any((kw) => lower.contains(kw))) {
        found.add(entry.key);
      }
    }

    final dateMatch = RegExp(
      r'\b(\d{4}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[-/]\d{1,2}[-/]\d{4})\b',
    ).firstMatch(rawText);

    String? expiryText;
    bool? expired;
    if (dateMatch != null) {
      expiryText = dateMatch.group(1)!;
      final parsed = _parseDate(expiryText);
      if (parsed != null) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        expired = parsed.isBefore(today);
      }
    }

    setState(() {
      _productName = productName;
      _detectedAllergens = found;
      _expiryDateText = expiryText;
      _isExpired = expired;
      _hasScanned = true;
    });

    _announceAlert();
  }

  void _scanSampleLabel() {
    final sample = _sampleLabels[_sampleIndex % _sampleLabels.length];
    _sampleIndex++;
    _labelController.text = sample['text']!;
    _analyzeText(sample['text']!, productName: sample['product']);
  }

  String _buildSpeechAlert() {
    final name = _productName ?? 'This product';
    final allergenPart = _detectedAllergens.isEmpty
        ? 'No common allergens detected.'
        : 'Allergens detected: ${_detectedAllergens.join(', ')}.';

    String expiryPart = 'No expiry date found.';
    if (_expiryDateText != null) {
      if (_isExpired == true) {
        expiryPart = 'Warning: product is expired. Date was $_expiryDateText.';
      } else if (_isExpired == false) {
        expiryPart = 'Expiry date is $_expiryDateText, still within date.';
      } else {
        expiryPart = 'Listed date is $_expiryDateText.';
      }
    }

    return '$name. $allergenPart $expiryPart';
  }

  void _announceAlert() {
    final message = _buildSpeechAlert();
    _reader.speak(message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Announcing: $message')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSpeaking = _reader.isSpeaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Allergen Detection'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            FilledButton.icon(
              onPressed: _scanSampleLabel,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.health_and_safety),
              label: const Text('Scan Label for Allergens & Expiry'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _labelController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Product Label Text',
                hintText: 'Paste ingredients and expiry date here...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: 'Analyze label',
                  onPressed: () => _analyzeText(_labelController.text),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_hasScanned) ...[
              Card(
                color: _detectedAllergens.isNotEmpty
                    ? colors.errorContainer
                    : colors.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _detectedAllergens.isNotEmpty
                                ? Icons.warning_amber_rounded
                                : Icons.check_circle_outline,
                            color: _detectedAllergens.isNotEmpty
                                ? colors.onErrorContainer
                                : colors.onSecondaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _detectedAllergens.isNotEmpty
                                ? 'Allergens Detected'
                                : 'No Common Allergens Found',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: _detectedAllergens.isNotEmpty
                                  ? colors.onErrorContainer
                                  : colors.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                      if (_detectedAllergens.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final allergen in _detectedAllergens)
                              Chip(
                                label: Text(
                                  allergen,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: _isExpired == true
                    ? colors.errorContainer
                    : colors.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(
                        _isExpired == true
                            ? Icons.event_busy
                            : Icons.event_available,
                        color: _isExpired == true
                            ? colors.onErrorContainer
                            : colors.onSecondaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _expiryDateText == null
                              ? 'No expiry date detected in label text.'
                              : _isExpired == true
                                  ? 'EXPIRED ($_expiryDateText)'
                                  : 'Within stated date ($_expiryDateText)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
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
                    child: FilledButton.tonalIcon(
                      onPressed: _announceAlert,
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Read Alert Aloud'),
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
          ],
        ),
      ),
    );
  }
}
