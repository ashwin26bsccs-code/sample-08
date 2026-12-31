import 'package:material_ui/material_ui.dart';

import 'screens/allergen_detection_screen.dart';
import 'screens/barcode_scanner_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/expiry_scanner_screen.dart';
import 'screens/home_screen.dart';
import 'screens/ingredients_reader_screen.dart';
import 'screens/price_reader_screen.dart';
import 'screens/product_comparison_screen.dart';
import 'screens/text_scanner_screen.dart';
import 'screens/voice_navigation_screen.dart';
import 'screens/voice_reader_screen.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      Builder(
        builder: (context) => HomeScreen(
          onScanProduct: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const BarcodeScannerScreen(),
              ),
            );
          },
          onScanLabelText: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const TextScannerScreen(),
              ),
            );
          },
          onVoiceReading: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const VoiceReaderScreen(),
              ),
            );
          },
          onPriceReader: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const PriceReaderScreen(),
              ),
            );
          },
          onExpiryScanner: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const ExpiryScannerScreen(),
              ),
            );
          },
          onIngredientsReader: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const IngredientsReaderScreen(),
              ),
            );
          },
          onAllergenDetection: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AllergenDetectionScreen(),
              ),
            );
          },
          onProductComparison: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const ProductComparisonScreen(),
              ),
            );
          },
        ),
      ),
      const CalculatorScreen(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    return MaterialApp(
      title: 'ShopSight',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const VoiceNavigationScreen(),
                ),
              );
            },
            icon: const Icon(Icons.mic),
            label: const Text('Voice Nav'),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Calculate'),
            NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
          ],
        ),
      ),
    );
  }
}
