import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/pet.dart';

const Color _detailsNavy = Color(0xFF202B49);
const Color _detailsCoral = Color(0xFFE24832);

// Full animal listing with the associated shelter profile information.
class PetDetailsScreen extends StatelessWidget {
  const PetDetailsScreen({super.key, required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF8F0),
        title: Text(pet.name),
      ),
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
          ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 300,
                  child: pet.imageUrl.isEmpty
                      ? const ColoredBox(
                          color: Color(0xFFF1E1D8),
                          child: Center(
                            child: Icon(Icons.pets, size: 72, color: _detailsNavy),
                          ),
                        )
                      : Image.network(
                          pet.imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const ColoredBox(
                            color: Color(0xFFF1E1D8),
                            child: Center(
                              child: Icon(Icons.pets, size: 72, color: _detailsNavy),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 18),
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        style: const TextStyle(
                          color: _detailsNavy,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _DetailLine(label: 'Type', value: pet.type),
                      _DetailLine(label: 'Breed', value: pet.breed),
                      _DetailLine(label: 'Age', value: pet.age),
                      _DetailLine(label: 'Gender', value: pet.gender),
                      _DetailLine(label: 'Status', value: pet.status),
                      const SizedBox(height: 12),
                      const Text(
                        'About this pet',
                        style: TextStyle(
                          color: _detailsNavy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(pet.description.isEmpty
                          ? 'No description has been added yet.'
                          : pet.description),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _ShelterInformation(
                shelterId: pet.shelterId,
                currentPetId: pet.id,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ],
      ),
    );
  }
}

// Loads the shelter profile belonging to this pet's shelterId.
class _ShelterInformation extends StatelessWidget {
  const _ShelterInformation({
    required this.shelterId,
    required this.currentPetId,
  });

  final String shelterId;
  final String? currentPetId;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(shelterId)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final shelter = snapshot.data?.data();
        final name = shelter?['name']?.toString() ?? 'PetConnect shelter';
        final location = shelter?['location']?.toString() ?? '';
        final hours = shelter?['openingTimes']?.toString() ?? '';
        final owner = shelter?['ownerName']?.toString() ?? '';

        return Column(
          children: [
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Row(
                  children: [
                    Icon(Icons.home_work_outlined, color: _detailsCoral),
                    SizedBox(width: 9),
                    Text(
                      'About the shelter',
                      style: TextStyle(
                        color: _detailsNavy,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _DetailLine(label: 'Shelter', value: name),
                _DetailLine(
                  label: 'Location',
                  value: location.isEmpty ? 'Not added' : location,
                ),
                if (owner.isNotEmpty)
                  _DetailLine(label: 'Owner', value: owner),
                if (hours.isNotEmpty)
                  _DetailLine(label: 'Opening times', value: hours),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('pets')
                  .where('shelterId', isEqualTo: shelterId)
                  .where('status', isEqualTo: 'Available')
                  .snapshots(),
              builder: (context, petSnapshot) {
                final docs = petSnapshot.data?.docs ?? [];
                final others = docs
                    .where((doc) => doc.id != currentPetId)
                    .toList();
                if (others.isEmpty) return const SizedBox.shrink();
                return Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'More pets from this shelter',
                          style: TextStyle(
                            color: _detailsNavy,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...others.map((doc) {
                          final otherPet = Pet.fromMap(doc.data(), doc.id);
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.pets, color: _detailsCoral),
                            title: Text(otherPet.name),
                            subtitle: Text('${otherPet.type} · ${otherPet.breed}'),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? 'Not added' : value)),
        ],
      ),
    );
  }
}
