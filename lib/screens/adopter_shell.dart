import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'my_applications_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';

const Color _shellNavy = Color(0xFF202B49);
const Color _shellCoral = Color(0xFFE24832);
const Color _shellCream = Color(0xFFFFF8F0);

// Holds the adopter pages under one persistent app bar.
class AdopterShell extends StatefulWidget {
  const AdopterShell({super.key});

  @override
  State<AdopterShell> createState() => _AdopterShellState();
}

class _AdopterShellState extends State<AdopterShell> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = const [
    HomeScreen(),
    SavedScreen(),
    MyApplicationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _shellCream,
      appBar: AppBar(
        toolbarHeight: 90,
        backgroundColor: _shellCream,
        surfaceTintColor: Colors.transparent,
        title: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Image.asset(
            'assets/logo.png',
            width: 200,
            height: 60,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Text(
              'PetConnect',
              style: TextStyle(
                color: _shellNavy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        actions: [
          _TabButton(
            label: 'Discover',
            icon: Icons.explore_outlined,
            selected: _selectedIndex == 0,
            onTap: () => setState(() => _selectedIndex = 0),
          ),
          _TabButton(
            label: 'Saved',
            icon: Icons.favorite_border,
            selected: _selectedIndex == 1,
            onTap: () => setState(() => _selectedIndex = 1),
          ),
          _TabButton(
            label: 'Applications',
            icon: Icons.assignment_outlined,
            selected: _selectedIndex == 2,
            onTap: () => setState(() => _selectedIndex = 2),
          ),
          _TabButton(
            label: 'Profile',
            icon: Icons.person_outline,
            selected: _selectedIndex == 3,
            onTap: () => setState(() => _selectedIndex = 3),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // IndexedStack keeps all pages mounted while switching tabs.
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? _shellCoral : _shellNavy;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
