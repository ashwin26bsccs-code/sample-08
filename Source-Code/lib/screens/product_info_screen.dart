import 'package:material_ui/material_ui.dart';

import '../services/voice_reader_service.dart';
import 'barcode_scanner_screen.dart';

class ProductInfoScreen extends StatefulWidget {
  const ProductInfoScreen({
    super.key,
    required this.product,
  });

  final GroceryProduct product;

  @override
  State<ProductInfoScreen> createState() => _ProductInfoScreenState();
}

class _ProductInfoScreenState extends State<ProductInfoScreen> {
  final VoiceReaderService _reader = VoiceReaderService.instance;

  @override
  void initState() {
    super.initState();
    _reader.addListener(_onReaderChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _announceDetails());
  }

  @override
  void dispose() {
    _reader.removeListener(_onReaderChanged);
    super.dispose();
  }

  void _onReaderChanged() {
    if (mounted) setState(() {});
  }

  String _buildAnnouncement() {
    final p = widget.product;
    return '${p.name}, by ${p.brand}. '
        'Category: ${p.category}. '
        'Size: ${p.unit}. '
        'Price: ${p.price}. '
        'Barcode: ${p.barcode}.';
  }

  void _announceDetails() {
    _reader.speak(_buildAnnouncement());
  }

  Widget _detailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          leading: Icon(icon, color: colors.primary),
          title: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          subtitle: Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final p = widget.product;
    final isSpeaking = _reader.isSpeaking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Information'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Card(
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.category.toUpperCase(),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.brand,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _detailRow(
              context,
              icon: Icons.storefront_outlined,
              label: 'Brand',
              value: p.brand,
            ),
            _detailRow(
              context,
              icon: Icons.category_outlined,
              label: 'Category',
              value: p.category,
            ),
            _detailRow(
              context,
              icon: Icons.sell_outlined,
              label: 'Price',
              value: p.price,
            ),
            _detailRow(
              context,
              icon: Icons.scale_outlined,
              label: 'Unit / Size',
              value: p.unit,
            ),
            _detailRow(
              context,
              icon: Icons.qr_code_2,
              label: 'Barcode',
              value: p.barcode,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _announceDetails,
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Read Details Aloud'),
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
