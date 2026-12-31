import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';
import 'allergen_detection_screen.dart';
import 'barcode_scanner_screen.dart';
import 'expiry_scanner_screen.dart';
import 'ingredients_reader_screen.dart';
import 'price_reader_screen.dart';
import 'product_comparison_screen.dart';
import 'quantity_reader_screen.dart';
import 'shopping_assistant_screen.dart';
import 'text_scanner_screen.dart';
import 'voice_reader_screen.dart';

class VoiceNavigationScreen extends StatefulWidget {
  const VoiceNavigationScreen({super.key});

  @override
  State<VoiceNavigationScreen> createState() => _VoiceNavigationScreenState();
}

class _VoiceNavigationScreenState extends State<VoiceNavigationScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;
  final TextEditingController _commandController = TextEditingController();

  bool _isListening = false;
  String? _statusMessage;

  static const List<Map<String, String>> _commands = [
    {
      'command': 'Scan barcode',
      'description': 'Open the barcode scanner',
    },
    {
      'command': 'Scan label',
      'description': 'Open the OCR text scanner',
    },
    {
      'command': 'Read price',
      'description': 'Open the price reader',
    },
    {
      'command': 'Read quantity',
      'description': 'Open the quantity, weight & volume reader',
    },
    {
      'command': 'Check expiry',
      'description': 'Open the expiry date scanner',
    },
    {
      'command': 'Read ingredients',
      'description': 'Open the ingredients reader',
    },
    {
      'command': 'Check allergens',
      'description': 'Open allergen detection',
    },
    {
      'command': 'Compare products',
      'description': 'Open product comparison',
    },
    {
      'command': 'Voice reader',
      'description': 'Open text-to-speech reader',
    },
    {
      'command': 'Shopping assistant',
      'description': 'Step-by-step guided scanning assistant',
    },
    {
      'command': 'Go home',
      'description': 'Return to the home screen',
    },
  ];

  @override
  void dispose() {
    _commandController.dispose();
    super.dispose();
  }

  void _openScreen(Widget screen, String spokenLabel) {
    _reader.speak('Opening $spokenLabel.');
    setState(() {
      _isListening = false;
      _statusMessage = 'Opening $spokenLabel...';
    });
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _executeCommand(String rawCommand) {
    final cmd = rawCommand.trim().toLowerCase();
    if (cmd.isEmpty) {
      setState(() => _statusMessage = 'Please speak or enter a voice command.');
      return;
    }

    if (cmd.contains('barcode') || cmd.contains('scan product')) {
      _openScreen(const BarcodeScannerScreen(), 'barcode scanner');
    } else if (cmd.contains('label') || cmd.contains('ocr') || cmd.contains('text')) {
      _openScreen(const TextScannerScreen(), 'text scanner');
    } else if (cmd.contains('price')) {
      _openScreen(const PriceReaderScreen(), 'price reader');
    } else if (cmd.contains('quantity') ||
        cmd.contains('weight') ||
        cmd.contains('volume')) {
      _openScreen(const QuantityReaderScreen(), 'quantity reader');
    } else if (cmd.contains('expiry') || cmd.contains('date')) {
      _openScreen(const ExpiryScannerScreen(), 'expiry date scanner');
    } else if (cmd.contains('ingredient')) {
      _openScreen(const IngredientsReaderScreen(), 'ingredients reader');
    } else if (cmd.contains('allergen')) {
      _openScreen(const AllergenDetectionScreen(), 'allergen detection');
    } else if (cmd.contains('compare')) {
      _openScreen(const ProductComparisonScreen(), 'product comparison');
    } else if (cmd.contains('voice') || cmd.contains('read aloud')) {
      _openScreen(const VoiceReaderScreen(), 'voice reader');
    } else if (cmd.contains('assistant') || cmd.contains('guide')) {
      _openScreen(const ShoppingAssistantScreen(), 'shopping assistant');
    } else if (cmd.contains('home') || cmd.contains('back')) {
      _reader.speak('Returning to home screen.');
      Navigator.of(context).pop();
    } else {
      const msg = 'Command not recognized. Try "scan barcode" or "read price".';
      _reader.speak(msg);
      setState(() {
        _isListening = false;
        _statusMessage = msg;
      });
    }
  }

  void _toggleListening() {
    setState(() {
      _isListening = !_isListening;
      _statusMessage = _isListening
          ? 'Listening for a voice command...'
          : 'Voice listening stopped.';
    });
    _reader.speak(_statusMessage!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Navigation'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            FilledButton.icon(
              onPressed: _toggleListening,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(76),
                backgroundColor:
                    _isListening ? colors.tertiary : colors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              icon: Icon(_isListening ? Icons.mic : Icons.mic_none, size: 32),
              label: Text(
                _isListening ? 'Listening... Tap to Stop' : 'Speak Command',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: _isListening ? colors.onTertiary : colors.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 12),
              Card(
                color: colors.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    _statusMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _commandController,
              decoration: InputDecoration(
                labelText: 'Or type a voice command',
                hintText: 'e.g. "read price" or "check expiry"',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  tooltip: 'Run command',
                  onPressed: () => _executeCommand(_commandController.text),
                ),
              ),
              onSubmitted: _executeCommand,
            ),
            const SizedBox(height: 20),
            Text(
              'Available Voice Commands',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final item in _commands)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.record_voice_over),
                    title: Text(
                      '"${item['command']}"',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(item['description']!),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _executeCommand(item['command']!),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
