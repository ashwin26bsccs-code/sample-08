import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';

class VoiceReaderScreen extends StatefulWidget {
  const VoiceReaderScreen({super.key, this.initialText});

  final String? initialText;

  @override
  State<VoiceReaderScreen> createState() => _VoiceReaderScreenState();
}

class _VoiceReaderScreenState extends State<VoiceReaderScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;
  late final TextEditingController _textController;

  static const List<Map<String, String>> _quickItems = [
    {
      'title': 'Product Name',
      'subtitle': 'Fresh Whole Milk by Amul, 1 Liter.',
    },
    {
      'title': 'Label & Ingredients',
      'subtitle':
          'Ingredients: Pasteurized full cream milk, Vitamin A and D. Contains milk. Best before 15 January 2027.',
    },
    {
      'title': 'Shopping Information',
      'subtitle':
          'Price: 68 rupees. Category: Dairy. Store refrigerated at 4 degrees Celsius.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.initialText ?? _quickItems.first['subtitle']!,
    );
    _reader.addListener(_onReaderChanged);
  }

  @override
  void dispose() {
    _reader.removeListener(_onReaderChanged);
    _textController.dispose();
    super.dispose();
  }

  void _onReaderChanged() {
    if (mounted) setState(() {});
  }

  void _readText(String text) {
    final content = text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter text to read aloud.')),
      );
      return;
    }

    _textController.text = content;
    _reader.speak(content);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reading aloud at ${_reader.speechRate.toStringAsFixed(1)}x speed...',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSpeaking = _reader.isSpeaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Reading (TTS)'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Card(
              color: isSpeaking
                  ? colors.primaryContainer
                  : colors.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      isSpeaking ? Icons.graphic_eq : Icons.volume_up_outlined,
                      size: 32,
                      color: isSpeaking
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isSpeaking ? 'Speaking Aloud' : 'Ready to Read',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isSpeaking
                                ? _reader.lastSpokenText
                                : 'Tap any card below or enter custom text.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Quick Read',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final item in _quickItems)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.record_voice_over_outlined),
                    title: Text(
                      item['title']!,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      item['subtitle']!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.play_arrow_rounded),
                      tooltip: 'Read aloud',
                      onPressed: () => _readText(item['subtitle']!),
                    ),
                    onTap: () => _readText(item['subtitle']!),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Text to Read Aloud',
                hintText: 'Product name, label, or shopping details...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Speed: ${_reader.speechRate.toStringAsFixed(1)}x',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _reader.speechRate,
                    min: 0.5,
                    max: 2.0,
                    divisions: 6,
                    label: '${_reader.speechRate.toStringAsFixed(1)}x',
                    onChanged: _reader.setSpeechRate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _readText(_textController.text),
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Read Aloud'),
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
