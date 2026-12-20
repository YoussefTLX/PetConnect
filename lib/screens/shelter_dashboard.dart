import 'package:flutter/material.dart';
import 'add_pet_screen.dart';
import 'application_screen.dart';
import 'manage_animals_screen.dart';
import 'profile_screen.dart';

const Color _navy = Color(0xFF202B49);
const Color _coral = Color(0xFFE24832);
const Color _cream = Color(0xFFFFF8F0);

// Shelter tools stay mounted in one shared tab layout.
class ShelterDashboard extends StatefulWidget {
  const ShelterDashboard({super.key});

  @override
  State<ShelterDashboard> createState() => _ShelterDashboardState();
}

class _ShelterDashboardState extends State<ShelterDashboard> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = const [
    ManageAnimalsScreen(),
    ApplicationScreen(),
    AddPetScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        toolbarHeight: 90,
        backgroundColor: _cream,
        surfaceTintColor: Colors.transparent,
        title: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Image.asset(
            'assets/logo.png',
            width: 200,
            height: 60,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Text('PetConnect Shelter'),
          ),
        ),
        actions: [
          _ShelterTab('Animals', Icons.pets_outlined, _selectedIndex == 0,
              () => setState(() => _selectedIndex = 0)),
          _ShelterTab('Applications', Icons.assignment_outlined,
              _selectedIndex == 1, () => setState(() => _selectedIndex = 1)),
          _ShelterTab('Add Animal', Icons.add_circle_outline,
              _selectedIndex == 2, () => setState(() => _selectedIndex = 2)),
          _ShelterTab('Profile', Icons.person_outline, _selectedIndex == 3,
              () => setState(() => _selectedIndex = 3)),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: _pages),
    );
  }
}

class _ShelterTab extends StatelessWidget {
  const _ShelterTab(this.label, this.icon, this.selected, this.onTap);

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? _coral : _navy;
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
              Text(label, style: TextStyle(color: color, fontSize: 14,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
            ],
          ),
        ),
      ),
    );
  }
}
