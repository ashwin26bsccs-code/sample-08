import 'package:material_ui/material_ui.dart';

class TextScannerScreen extends StatefulWidget {
  const TextScannerScreen({super.key});

  @override
  State<TextScannerScreen> createState() => _TextScannerScreenState();
}

class _TextScannerScreenState extends State<TextScannerScreen> {
  static const List<Map<String, String>> _sampleLabels = [
    {
      'title': 'Fresh Whole Milk (1 L)',
      'text':
          'Amul Gold Full Cream Milk\nNet Volume: 1 L\nIngredients: Pasteurized Full Cream Milk, Vitamin A & D.\nAllergen Info: Contains Milk.\nBest Before: 15 Jan 2027\nKeep refrigerated at 4°C.',
    },
    {
      'title': 'Whole Wheat Bread (400 g)',
      'text':
          'Harvest Gold Whole Wheat Bread\nNet Weight: 400 g\nIngredients: Whole Wheat Flour (55%), Water, Yeast, Sugar, Iodized Salt.\nAllergen Info: Contains Wheat (Gluten).\nBest Before: 04 Jan 2027',
    },
    {
      'title': 'Greek Yogurt (90 g)',
      'text':
          'Epigamia Natural Greek Yogurt\nNet Weight: 90 g\nProtein: 7 g per serving | No Added Sugar.\nIngredients: Pasteurized Toned Milk, Milk Solids, Active Cultures.\nBest Before: 10 Jan 2027',
    },
  ];

  final TextEditingController _textController = TextEditingController();
  int _sampleIndex = 0;
  String? _detectedTitle;
  bool _isReadingAloud = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _scanLabelText() {
    final sample = _sampleLabels[_sampleIndex % _sampleLabels.length];
    _sampleIndex++;
    setState(() {
      _detectedTitle = sample['title'];
      _textController.text = sample['text'] ?? '';
      _isReadingAloud = false;
    });
  }

  void _toggleReadAloud() {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scan a product label first.')),
      );
      return;
    }

    setState(() => _isReadingAloud = !_isReadingAloud);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isReadingAloud
              ? 'Reading label text aloud...'
              : 'Stopped reading aloud.',
        ),
      ),
    );
  }

  void _clearResult() {
    _textController.clear();
    setState(() {
      _detectedTitle = null;
      _isReadingAloud = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Scanner (OCR)'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 260,
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _detectedTitle != null
                            ? Colors.greenAccent
                            : colors.primaryContainer,
                        width: 2.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.document_scanner_outlined,
                        color: Colors.white54,
                        size: 48,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    child: Text(
                      _detectedTitle != null
                          ? 'Label text extracted'
                          : 'Point camera at product label text',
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
              onPressed: _scanLabelText,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.document_scanner),
              label: const Text('Scan Label (OCR)'),
            ),
            const SizedBox(height: 20),
            if (_detectedTitle != null) ...[
              Text(
                _detectedTitle!,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _textController,
              maxLines: 7,
              decoration: InputDecoration(
                labelText: 'Recognized Label Text',
                hintText: 'Extracted label text will appear here...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _toggleReadAloud,
                    icon: Icon(
                      _isReadingAloud ? Icons.stop : Icons.volume_up,
                    ),
                    label: Text(
                      _isReadingAloud ? 'Stop Reading' : 'Read Aloud',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _clearResult,
                  icon: const Icon(Icons.clear),
                  label: const Text('Clear'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
