import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/product.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/product_provider.dart';
import 'screens/home_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/categories_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()), // Exercise 1 & 3
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()), // Exercise 2
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ECOMMERCE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: kBgColor,
        colorScheme: const ColorScheme.dark(
          primary: kGold,
          secondary: kAccent,
          surface: kCardColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: kBgColor,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

// ── Main Screen (Bottom Navigation) ────────────────────────────────────────
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    CategoriesScreen(),
    FavoritesScreen(),
    CartScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().totalItems;
    final favCount  = context.watch<FavoritesProvider>().count;

    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: _BottomNav(
        currentIndex: _index,
        cartCount: cartCount,
        favCount: favCount,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

// ── Bottom Navigation Bar ───────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex, cartCount, favCount;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.cartCount, required this.favCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D1220),
        border: Border(top: BorderSide(color: kBorderColor, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(children: [
            _Item(index: 0, icon: Icons.home_rounded,        label: 'Home',       current: currentIndex, onTap: onTap),
            _Item(index: 1, icon: Icons.grid_view_rounded,   label: 'Categories', current: currentIndex, onTap: onTap),
            _Item(index: 2, icon: Icons.favorite_rounded,    label: 'Favorites',  current: currentIndex, onTap: onTap, badge: favCount),
            _Item(index: 3, icon: Icons.shopping_cart_rounded, label: 'Cart',     current: currentIndex, onTap: onTap, badge: cartCount),
          ]),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final int index, current;
  final IconData icon;
  final String label;
  final int badge;
  final ValueChanged<int> onTap;
  const _Item({required this.index, required this.icon, required this.label, required this.current, required this.onTap, this.badge = 0});

  @override
  Widget build(BuildContext context) {
    final active = index == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Stack(clipBehavior: Clip.none, children: [
            Icon(icon, size: 24, color: active ? kAccent : kTextSecond),
            if (badge > 0)
              Positioned(
                top: -5, right: -9,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(color: kRed, borderRadius: BorderRadius.circular(10)),
                  child: Text('$badge',
                    style: const TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.w800)),
                ),
              ),
          ]),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w600,
            color: active ? kAccent : kTextSecond,
          )),
        ]),
      ),
    );
  }
}
