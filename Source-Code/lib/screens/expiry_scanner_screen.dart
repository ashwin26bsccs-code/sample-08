import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';

class ExpiryScannerScreen extends StatefulWidget {
  const ExpiryScannerScreen({super.key});

  @override
  State<ExpiryScannerScreen> createState() => _ExpiryScannerScreenState();
}

class _ExpiryScannerScreenState extends State<ExpiryScannerScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;
  final TextEditingController _dateController = TextEditingController();

  static const List<Map<String, String>> _sampleDates = [
    {
      'product': 'Fresh Whole Milk (1 L)',
      'date': '2027-01-15',
    },
    {
      'product': 'Whole Wheat Bread (400 g)',
      'date': '2026-12-20',
    },
    {
      'product': 'Greek Yogurt (90 g)',
      'date': '2027-01-10',
    },
    {
      'product': 'Orange Juice (1 L)',
      'date': '2026-11-30',
    },
  ];

  int _sampleIndex = 0;
  String? _productName;
  DateTime? _expiryDate;
  bool? _isExpired;
  int? _dayDifference;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _reader.addListener(_onReaderChanged);
  }

  @override
  void dispose() {
    _reader.removeListener(_onReaderChanged);
    _dateController.dispose();
    super.dispose();
  }

  void _onReaderChanged() {
    if (mounted) setState(() {});
  }

  DateTime? _parseDate(String raw) {
    final cleaned = raw.trim();
    final isoMatch = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(cleaned);
    if (isoMatch != null) {
      final year = int.tryParse(isoMatch.group(1)!);
      final month = int.tryParse(isoMatch.group(2)!);
      final day = int.tryParse(isoMatch.group(3)!);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }

    final dmyMatch = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(cleaned);
    if (dmyMatch != null) {
      final day = int.tryParse(dmyMatch.group(1)!);
      final month = int.tryParse(dmyMatch.group(2)!);
      final year = int.tryParse(dmyMatch.group(3)!);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }

    return DateTime.tryParse(cleaned);
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _buildAnnouncement() {
    if (_expiryDate == null || _isExpired == null || _dayDifference == null) {
      return '';
    }
    final name = _productName ?? 'This product';
    final dateText = _formatDate(_expiryDate!);
    if (_isExpired!) {
      final daysAgo = _dayDifference!.abs();
      return '$name is expired. Its expiry date was $dateText, $daysAgo days ago.';
    }
    return '$name is still within its stated date. Expiry date is $dateText, $_dayDifference days remaining.';
  }

  void _announceStatus() {
    final message = _buildAnnouncement();
    if (message.isEmpty) return;
    _reader.speak(message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Announcing: $message')),
    );
  }

  void _evaluateDate(String rawDate, {String product = 'Scanned Product'}) {
    final parsed = _parseDate(rawDate);
    if (parsed == null) {
      setState(() {
        _errorMessage = 'Could not read date. Use YYYY-MM-DD or DD/MM/YYYY.';
        _expiryDate = null;
        _isExpired = null;
        _dayDifference = null;
      });
      return;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = parsed.difference(today).inDays;

    setState(() {
      _productName = product;
      _expiryDate = parsed;
      _isExpired = diff < 0;
      _dayDifference = diff;
      _errorMessage = null;
    });

    _announceStatus();
  }

  void _scanSampleExpiryDate() {
    final sample = _sampleDates[_sampleIndex % _sampleDates.length];
    _sampleIndex++;
    _dateController.text = sample['date']!;
    _evaluateDate(sample['date']!, product: sample['product']!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSpeaking = _reader.isSpeaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expiry Date Scanner'),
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
                    width: 250,
                    height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _isExpired == null
                            ? colors.primaryContainer
                            : (_isExpired!
                                ? Colors.redAccent
                                : Colors.greenAccent),
                        width: 2.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        _expiryDate != null
                            ? _formatDate(_expiryDate!)
                            : 'YYYY-MM-DD',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    child: Text(
                      _isExpired == null
                          ? 'Align expiry date inside frame'
                          : (_isExpired!
                              ? 'Expired product detected'
                              : 'Product within stated date'),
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
              onPressed: _scanSampleExpiryDate,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.event_available),
              label: const Text('Scan Expiry Date'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dateController,
              decoration: InputDecoration(
                labelText: 'Or enter expiry date manually',
                hintText: 'e.g. 2027-01-15 or 15/01/2027',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check_circle_outline),
                  tooltip: 'Check expiry date',
                  onPressed: () => _evaluateDate(_dateController.text),
                ),
              ),
              onSubmitted: _evaluateDate,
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
            if (_expiryDate != null && _isExpired != null)
              Card(
                color: _isExpired!
                    ? colors.errorContainer
                    : colors.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isExpired! ? Icons.warning_amber : Icons.verified,
                            color:
                                _isExpired! ? colors.error : colors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isExpired! ? 'EXPIRED' : 'WITHIN DATE',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: _isExpired!
                                  ? colors.onErrorContainer
                                  : colors.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _productName ?? 'Scanned Product',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isExpired!
                            ? 'Expired on ${_formatDate(_expiryDate!)} (${_dayDifference!.abs()} days ago)'
                            : 'Valid until ${_formatDate(_expiryDate!)} ($_dayDifference days left)',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: _announceStatus,
                              icon: const Icon(Icons.volume_up),
                              label: const Text('Repeat Status'),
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
