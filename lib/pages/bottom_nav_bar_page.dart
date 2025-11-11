import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

// Import your page files
import 'azkar.dart';
import 'home_page.dart';
import 'quibla.dart';
import 'quran.dart';

class BottomNavBarPage extends StatefulWidget {
  const BottomNavBarPage({super.key});

  @override
  State<BottomNavBarPage> createState() => _BottomNavBarPageState();
}

class _BottomNavBarPageState extends State<BottomNavBarPage> {
  PageController pageController = PageController(initialPage: 1); // Initialize with home page
  int selectedIndex = 1; // Start with home page

  // Define your pages list
  final List<Widget> pages = [
    const Quran(),
    const HomePage(),
    const QiblaCompass(),
    const AzkarPage()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        physics: const NeverScrollableScrollPhysics(),
        controller: pageController,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D1B2A),
          boxShadow: [
            BoxShadow(
              blurRadius: 20,
              color: Colors.black.withOpacity(.1),
            )
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8),
            child: GNav(
              rippleColor: Colors.grey[300]!,
              hoverColor: Colors.grey[100]!,
              gap: 8,
              activeColor: Colors.white,
              iconSize: 24,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              duration: const Duration(milliseconds: 400),
              tabBackgroundColor: const Color(0xFF00C853),
              color: Colors.white.withOpacity(0.6),
              tabs: [
                GButton(
                  icon: FlutterIslamicIcons.quran2,
                  text: 'القرآن',
                ),
                GButton(
                  icon: Icons.home_rounded,
                  text: 'الرئيسية',
                ),
                GButton(
                  icon: FlutterIslamicIcons.kaaba,
                  text: 'القبلة',
                ),
                GButton(
                  icon: FlutterIslamicIcons.tasbih2,
                  text: 'الأذكار',
                ),
              ],
              selectedIndex: selectedIndex,
              onTabChange: (index) {
                setState(() {
                  selectedIndex = index;
                });
                pageController.animateToPage(
                  selectedIndex,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutQuad,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}