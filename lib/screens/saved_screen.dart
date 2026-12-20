import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/application.dart';
import '../models/pet.dart';
import '../services/application_service.dart';
import '../services/saved_pets_store.dart';
import 'pet_details_screen.dart';

const Color _savedNavy = Color(0xFF202B49);
const Color _savedCoral = Color(0xFFE24832);

// Saved page: review favorites, open details, or begin an adoption request.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});


  Future<void> _apply(BuildContext context, Pet pet) async {
    final controller = TextEditingController();
    final message = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Apply to adopt ${pet.name}'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Message to the shelter',
            hintText: 'Tell the shelter about your home and why you want to adopt.',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Submit application'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (message == null) return;
    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a message first.')),
      );
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || pet.id == null) {
        throw Exception('Please sign in again and try once more.');
      }
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final profile = userDoc.data() ?? {};
      final adopterName = profile['name']?.toString() ?? '';
      if (adopterName.isEmpty) throw Exception('Your profile name is missing.');

      await ApplicationService().submitApplication(
        AdoptionApplication(
          petId: pet.id!,
          petName: pet.name,
          adopterId: user.uid,
          adopterName: adopterName,
          adopterLocation: profile['location']?.toString() ?? '',
          adopterAge: profile['age']?.toString() ?? '',
          adopterGender: profile['gender']?.toString() ?? '',
          shelterId: pet.shelterId,
          message: message,
          status: 'Pending',
        ),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application sent to the shelter.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not submit application: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          const Positioned.fill(
            child: ColoredBox(color: Color(0x33FFFFFF)),
          ),
          ValueListenableBuilder<List<Pet>>(
            valueListenable: SavedPetsStore.instance.pets,
            builder: (context, pets, _) {
              if (pets.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite_border, size: 58, color: _savedCoral),
                        SizedBox(height: 12),
                        Text(
                          'No saved pets yet',
                          style: TextStyle(
                            color: _savedNavy,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Save a pet from Discover to start an adoption application here.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Your saved pets',
                    style: TextStyle(
                      color: _savedNavy,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text('Review a pet and apply when you’re ready.'),
                  const SizedBox(height: 18),
                  ...pets.map(
                    (pet) => _SavedPetCard(
                      pet: pet,
                      onRemove: () => SavedPetsStore.instance.toggle(pet),
                      onDetails: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PetDetailsScreen(pet: pet),
                        ),
                      ),
                      onApply: () => _apply(context, pet),
                    ),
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

// Card for one saved pet, with details, remove, and apply actions.
class _SavedPetCard extends StatelessWidget {
  const _SavedPetCard({
    required this.pet,
    required this.onRemove,
    required this.onDetails,
    required this.onApply,
  });

  final Pet pet;
  final VoidCallback onRemove;
  final VoidCallback onDetails;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 210,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (pet.imageUrl.isNotEmpty)
                  Image.network(
                    pet.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const _SavedImageFallback(),
                  )
                else
                  const _SavedImageFallback(),
                Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton.filledTonal(
                    tooltip: 'Remove from saved',
                    onPressed: onRemove,
                    icon: const Icon(Icons.favorite, color: _savedCoral),
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pet.name,
                  style: const TextStyle(
                    color: _savedNavy,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text('${pet.type} · ${pet.breed} · ${pet.age}'),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onDetails,
                        child: const Text('See details'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: _savedCoral),
                        onPressed: onApply,
                        child: const Text('Apply to adopt'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedImageFallback extends StatelessWidget {
  const _SavedImageFallback();

  @override
  Widget build(BuildContext context) => const ColoredBox(
        color: Color(0xFFF1E1D8),
        child: Center(child: Icon(Icons.pets, size: 60, color: _savedNavy)),
      );
}
