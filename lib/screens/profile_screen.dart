import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/pet.dart';
import '../services/auth_service.dart';
import '../services/pet_service.dart';

const Color _navy = Color(0xFF202B49);
const Color _coral = Color(0xFFE24832);
const Color _cream = Color(0xFFFFF8F0);

// Profile page for adopter and shelter accounts.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});


  // Sign out and return to the app's root login route.
  Future<void> _logout(BuildContext context) async {
    await AuthService().logout();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
          (route) => false,
    );
  }

  // Edit role-specific details and save them into the current user's document.
  Future<void> _editDetails(
    BuildContext context,
    String userId,
    Map<String, dynamic> profile,
    bool isShelter,
  ) async {
    final fields = isShelter
        ? <String, String>{
            'location': profile['location']?.toString() ?? '',
            'openingTimes': profile['openingTimes']?.toString() ?? '',
            'ownerName': profile['ownerName']?.toString() ?? '',
            'establishedDate': profile['establishedDate']?.toString() ?? '',
          }
        : <String, String>{
            'location': profile['location']?.toString() ?? '',
            'age': profile['age']?.toString() ?? '',
            'gender': profile['gender']?.toString() ?? '',
          };
    final controllers = fields.map(
      (key, value) => MapEntry(key, TextEditingController(text: value)),
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isShelter ? 'Edit shelter details' : 'Edit your details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: fields.keys.map((key) {
              final label = switch (key) {
                'location' => 'Location',
                'openingTimes' => 'Opening times',
                'ownerName' => 'Owner name',
                'establishedDate' => 'Established date',
                'age' => 'Age',
                'gender' => 'Gender',
                _ => key,
              };
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: controllers[key],
                  keyboardType: key == 'age'
                      ? TextInputType.number
                      : TextInputType.text,
                  decoration: InputDecoration(
                    labelText: label,
                    border: const OutlineInputBorder(),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      try {
        final updates = <String, dynamic>{
          for (final entry in controllers.entries)
            entry.key: entry.value.text.trim(),
        };
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .update(updates);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated.')),
          );
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not update profile: $error')),
          );
        }
      }
    }

    for (final controller in controllers.values) {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Handle an unexpected signed-out state.
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view your profile.')),
      );
    }

    return Scaffold(
      backgroundColor: _cream,

      body: Stack(
        children: [
          // Existing app background.
          Positioned.fill(
            child: Image.asset(
              'assets/background.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(
              color: Colors.white.withOpacity(0.25),
            ),
          ),

          // Listen to this signed-in user's Firestore profile.
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text('Could not load profile: ${snapshot.error}'),
                );
              }

              final profile = snapshot.data?.data();

              if (profile == null) {
                return const Center(
                  child: Text('Your profile could not be found.'),
                );
              }

              final name = profile['name']?.toString() ?? 'PetConnect member';
              final email = profile['email']?.toString() ?? user.email ?? '';
              final role = profile['role']?.toString() ?? 'adopter';
              final isShelter = role == 'shelter';

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Main profile identity card.
                  Card(
                    color: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: const Color(0xFFF8D8CE),
                            child: Icon(
                              isShelter
                                  ? Icons.home_work_outlined
                                  : Icons.person_outline,
                              color: _navy,
                              size: 34,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: _navy,
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  email,
                                  style: const TextStyle(color: Colors.black54),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  isShelter ? 'Shelter account' : 'Adopter account',
                                  style: const TextStyle(
                                    color: _coral,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Account details section.
                  const Text(
                    'Account details',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(label: 'Name', value: name),
                  _InfoRow(label: 'Email', value: email),
                  _InfoRow(
                    label: 'Account type',
                    value: isShelter ? 'Shelter' : 'Adopter',
                  ),
                  // Adopter-specific details, empty until the user adds them.
                  if (!isShelter) ...[
                    _InfoRow(
                      label: 'Location',
                      value: profile['location']?.toString() ?? 'Not added',
                    ),
                    _InfoRow(
                      label: 'Age',
                      value: profile['age']?.toString() ?? 'Not added',
                    ),
                    _InfoRow(
                      label: 'Gender',
                      value: profile['gender']?.toString() ?? 'Not added',
                    ),
                  ],
                  // Shelter-specific details, empty until the shelter adds them.
                  if (isShelter) ...[
                    _InfoRow(
                      label: 'Location',
                      value: profile['location']?.toString() ?? 'Not added',
                    ),
                    _InfoRow(
                      label: 'Opening times',
                      value: profile['openingTimes']?.toString() ?? 'Not added',
                    ),
                    _InfoRow(
                      label: 'Owner name',
                      value: profile['ownerName']?.toString() ?? 'Not added',
                    ),
                    _InfoRow(
                      label: 'Established date',
                      value: profile['establishedDate']?.toString() ?? 'Not added',
                    ),
                  ],
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () => _editDetails(
                        context,
                        user.uid,
                        profile,
                        isShelter,
                      ),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit profile details'),
                    ),
                  ),

                  // Shelter accounts see animals belonging to this shelter.
                  if (isShelter) ...[
                    const SizedBox(height: 22),
                    const Text(
                      'Your animals',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    StreamBuilder<List<Pet>>(
                      stream: PetService().getShelterPets(),
                      builder: (context, petSnapshot) {
                        if (petSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(18),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (petSnapshot.hasError) {
                          return Text(
                            'Could not load your animals: ${petSnapshot.error}',
                          );
                        }

                        final pets = petSnapshot.data ?? [];

                        if (pets.isEmpty) {
                          return const Card(
                            color: Colors.white,
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'You have not added any animals yet.',
                              ),
                            ),
                          );
                        }

                        return Column(
                          children: pets.map(_ShelterPetTile.new).toList(),
                        );
                      },
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Logout action belongs on the Profile page.
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _coral,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => _logout(context),
                    icon: const Icon(Icons.logout),
                    label: const Text('Log out'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// One account detail row.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            color: _navy,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// Compact row showing one shelter animal.
class _ShelterPetTile extends StatelessWidget {
  const _ShelterPetTile(this.pet);

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFF8E6DF),
          child: Icon(Icons.pets, color: _coral),
        ),
        title: Text(
          pet.name,
          style: const TextStyle(
            color: _navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text('${pet.type} · ${pet.breed} · ${pet.age}'),
        trailing: Text(pet.status),
      ),
    );
  }
}
