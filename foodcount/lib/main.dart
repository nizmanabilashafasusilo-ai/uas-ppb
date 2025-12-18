import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/food_provider.dart';
import 'services/nutrition_service.dart';
import 'screens/home_screen.dart';

// Custom palette
const _primaryHex = 0xFF0A4174; // #0a4174
const _shade2Hex = 0xFF49769F; // #49769f
const _shade3Hex = 0xFF4E8EA2; // #4e8ea2
const _shade4Hex = 0xFF6EA2B3; // #6ea2b3

MaterialColor _createMaterialColor(Color color) {
  final strengths = <double>[.05];
  final swatch = <int, Color>{};
  final r = color.red, g = color.green, b = color.blue;
  for (int i = 1; i < 10; i++) strengths.add(0.1 * i);
  for (var strength in strengths) {
    final ds = 0.5 - strength;
    swatch[(strength * 1000).round()] = Color.fromRGBO(
      r + ((ds < 0 ? r : (255 - r)) * ds).round(),
      g + ((ds < 0 ? g : (255 - g)) * ds).round(),
      b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      1,
    );
  }
  return MaterialColor(color.value, swatch);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final nutritionService = NutritionService();
  final provider = FoodProvider(nutritionService: nutritionService);
  // Start initialization but don't await — prevents blocking UI on platforms
  // where plugins (sqflite) are unavailable (e.g. web) and causing crashes.
  provider.init();
  runApp(MyApp(provider: provider));
}

class MyApp extends StatelessWidget {
  final FoodProvider provider;
  const MyApp({required this.provider, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primaryColor = Color(_primaryHex);
    final shade2 = Color(_shade2Hex);
    final shade3 = Color(_shade3Hex);
    final primarySwatch = _createMaterialColor(primaryColor);

    return ChangeNotifierProvider<FoodProvider>.value(
      value: provider,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Food Journey Tracker',
        theme: ThemeData(
          primarySwatch: primarySwatch,
          colorScheme: ColorScheme.fromSwatch(primarySwatch: primarySwatch)
              .copyWith(secondary: shade3),
          appBarTheme: AppBarTheme(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            elevation: 1,
          ),
          floatingActionButtonTheme:
              FloatingActionButtonThemeData(backgroundColor: shade2),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: shade3,
              foregroundColor: Colors.white,
            ),
          ),
          cardColor: Colors.white,
          scaffoldBackgroundColor: const Color(0xFFF6F9FB),
        ),
        home: HomeScreen(),
      ),
    );
  }
}
