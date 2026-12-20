import 'package:flutter/material.dart';

import '../models/pet.dart';
import '../services/pet_service.dart';
import '../services/saved_pets_store.dart';
import 'pet_details_screen.dart';

const Color _navy = Color(0xFF202B49);
const Color _coral = Color(0xFFE24832);

// Discover page.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});


  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// Fallback image shown if a pet image is missing or fails to load.
class _PetImagePlaceholder extends StatelessWidget {
  const _PetImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFF1E1D8),
      child: Center(
        child: Icon(Icons.pets, size: 60),
      ),
    );
  }
}

class _HomeScreenState extends State<HomeScreen> {
  // Search field state.
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  // Selected pet category filter.
  String _category = 'All';

  // Create the Firebase pet stream once so it is not restarted while typing.
  late final Stream<List<Pet>> _petsStream =
  PetService().getAvailablePets();

  // Discover opens the full animal and shelter information page.
  void showPetDetails(BuildContext context, Pet pet) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PetDetailsScreen(pet: pet)),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Logo and adopter navigation bar.


      // Existing background asset and light readability overlay.
      body: Stack(
        children: [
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

          // Existing Firebase stream of available pets.
          StreamBuilder<List<Pet>>(
            stream: _petsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text('Error: ${snapshot.error}'),
                );
              }

              final pets = snapshot.data ?? [];
              final query = _searchController.text.trim().toLowerCase();

              // Apply search text and category to the loaded pets.
              final visiblePets = pets.where((pet) {
                final type = pet.type.toLowerCase();

                final matchesCategory = _category == 'All' ||
                    type.contains(_category.toLowerCase());

                final matchesSearch = query.isEmpty ||
                    pet.name.toLowerCase().contains(query) ||
                    type.contains(query) ||
                    pet.breed.toLowerCase().contains(query);

                return matchesCategory && matchesSearch;
              }).toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Find Your New Best Friend!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Meet the animals waiting for a loving home.',
                  ),
                  const SizedBox(height: 20),

                  // Search field filters pets by name, breed, or type.
                  TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search by name, breed, or type',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Category filter chips.
                  Wrap(
                    spacing: 8,
                    children: ['All', 'Dog', 'Cat'].map((category) {
                      return ChoiceChip(
                        label: Text(
                          category == 'All' ? 'All pets' : '${category}s',
                        ),
                        selected: _category == category,
                        onSelected: (_) {
                          setState(() {
                            _category = category;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Responsive card grid: two columns normally, three on wide screens.
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 12.0;
                      final columns = constraints.maxWidth >= 850 ? 3 : 2;
                      final cardWidth =
                          (constraints.maxWidth - gap * (columns - 1)) /
                              columns;

                      if (visiblePets.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 30),
                          child: Center(
                            child: Text('No pets found. Try another search.'),
                          ),
                        );
                      }

                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: visiblePets.map((pet) {
                          // Check whether this pet is currently saved.
                          final isSaved =
                          SavedPetsStore.instance.contains(pet);

                          return SizedBox(
                            width: cardWidth,
                            child: Card(
                              margin: EdgeInsets.zero,
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Pet image with heart save toggle over it.
                                  SizedBox(
                                    width: double.infinity,
                                    height: 190,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        if (pet.imageUrl.isNotEmpty)
                                          Image.network(
                                            pet.imageUrl,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, __, ___) =>
                                            const _PetImagePlaceholder(),
                                          )
                                        else
                                          const _PetImagePlaceholder(),

                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: IconButton(
                                            tooltip: isSaved
                                                ? 'Remove from saved'
                                                : 'Save pet',
                                            style: IconButton.styleFrom(
                                              backgroundColor:
                                              Colors.white.withOpacity(0.92),
                                            ),
                                            icon: Icon(
                                              isSaved
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              color: _coral,
                                            ),
                                            onPressed: () {
                                              // Update shared store so SavedScreen sees it.
                                              SavedPetsStore.instance
                                                  .toggle(pet);
                                              setState(() {});
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Pet name, summary, and details button.
                                  Padding(
                                    padding: const EdgeInsets.all(15),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          pet.name,
                                          style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          '${pet.type} · ${pet.breed} · ${pet.age}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            onPressed: () {
                                              showPetDetails(context, pet);
                                            },
                                            child: const Text('View Details'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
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
