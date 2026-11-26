//lib/pages/main_navigation_page.dart
import 'package:flutter/material.dart';
import '../widgets/components/navigation/app_bottom_navbar.dart';
import 'home_page.dart';
import 'monthly_log_page.dart';
import 'user_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  late final PageController _pageController;
  final GlobalKey<HomePageState> _homeKey = GlobalKey<HomePageState>();
  final GlobalKey<MonthlyLogPageState> _monthlyKey = GlobalKey<MonthlyLogPageState>();
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    HomePage(key: _homeKey),
    MonthlyLogPage(key: _monthlyKey),
    const UserPage(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNavbarTapped(int index) {
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() => _selectedIndex = index);
          if (index == 0) {
            _homeKey.currentState?.reloadSilent();
          } else if (index == 1) {
            _monthlyKey.currentState?.reloadSilent();
          }
        },
        children: _pages,
      ),
      bottomNavigationBar: AppBottomNavbar(
        currentIndex: _selectedIndex,
        onDestinationSelected: _onNavbarTapped,
      ),
    );
  }
}