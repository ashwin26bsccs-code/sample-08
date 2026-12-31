import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';
import 'allergen_detection_screen.dart';
import 'barcode_scanner_screen.dart';
import 'expiry_scanner_screen.dart';
import 'price_reader_screen.dart';
import 'product_comparison_screen.dart';
import 'quantity_reader_screen.dart';

class ShoppingAssistantScreen extends StatefulWidget {
  const ShoppingAssistantScreen({super.key});

  @override
  State<ShoppingAssistantScreen> createState() =>
      _ShoppingAssistantScreenState();
}

class _ShoppingAssistantScreenState extends State<ShoppingAssistantScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;
  int _currentStep = 0;

  static const List<Map<String, String>> _steps = [
    {
      'title': 'Pick Up the Product',
      'instruction':
          'Hold the product comfortably in front of you and find the flat side with the barcode or printed label.',
    },
    {
      'title': 'Scan the Barcode',
      'instruction':
          'Tap Open Barcode Scanner to identify the product name, brand, and category.',
    },
    {
      'title': 'Check Price & Quantity',
      'instruction':
          'Use Price Reader and Quantity Reader to hear the cost and net weight or volume.',
    },
    {
      'title': 'Check Expiry & Allergens',
      'instruction':
          'Verify the expiry date and check for listed allergens such as peanuts, milk, or gluten.',
    },
    {
      'title': 'Compare & Decide',
      'instruction':
          'Compare with a similar product to choose the best value based on price and quality.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _reader.addListener(_onReaderChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _announceCurrentStep());
  }

  @override
  void dispose() {
    _reader.removeListener(_onReaderChanged);
    super.dispose();
  }

  void _onReaderChanged() {
    if (mounted) setState(() {});
  }

  void _announceCurrentStep() {
    final step = _steps[_currentStep];
    _reader.speak(
      'Step ${_currentStep + 1} of ${_steps.length}: ${step['title']}. ${step['instruction']}',
    );
  }

  void _goToStep(int index) {
    setState(() => _currentStep = index);
    _announceCurrentStep();
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Widget _stepActions(int index) {
    switch (index) {
      case 1:
        return Wrap(
          spacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => _open(const BarcodeScannerScreen()),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Open Barcode Scanner'),
            ),
          ],
        );
      case 2:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => _open(const PriceReaderScreen()),
              icon: const Icon(Icons.price_check),
              label: const Text('Price Reader'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _open(const QuantityReaderScreen()),
              icon: const Icon(Icons.scale),
              label: const Text('Quantity Reader'),
            ),
          ],
        );
      case 3:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => _open(const ExpiryScannerScreen()),
              icon: const Icon(Icons.event_available),
              label: const Text('Expiry Scanner'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _open(const AllergenDetectionScreen()),
              icon: const Icon(Icons.health_and_safety_outlined),
              label: const Text('Allergens'),
            ),
          ],
        );
      case 4:
        return Wrap(
          spacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => _open(const ProductComparisonScreen()),
              icon: const Icon(Icons.compare_arrows),
              label: const Text('Compare Products'),
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSpeaking = _reader.isSpeaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Assistant'),
        actions: [
          IconButton(
            icon: Icon(isSpeaking ? Icons.stop : Icons.volume_up),
            tooltip: isSpeaking ? 'Stop speaking' : 'Repeat current step',
            onPressed: isSpeaking ? _reader.stop : _announceCurrentStep,
          ),
        ],
      ),
      body: SafeArea(
        child: Stepper(
          currentStep: _currentStep,
          onStepTapped: _goToStep,
          onStepContinue: _currentStep < _steps.length - 1
              ? () => _goToStep(_currentStep + 1)
              : () => _reader.speak(
                    'All steps complete. You are ready to add the product to your basket.',
                  ),
          onStepCancel:
              _currentStep > 0 ? () => _goToStep(_currentStep - 1) : null,
          steps: [
            for (var i = 0; i < _steps.length; i++)
              Step(
                title: Text(
                  _steps[i]['title']!,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                isActive: i <= _currentStep,
                state: i < _currentStep
                    ? StepState.complete
                    : (i == _currentStep
                        ? StepState.editing
                        : StepState.indexed),
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_steps[i]['instruction']!),
                    const SizedBox(height: 10),
                    _stepActions(i),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
