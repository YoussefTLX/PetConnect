import 'package:flutter/foundation.dart';

import '../models/pet.dart';

// Temporary in-memory saved pets shared by Discover and Saved.
class SavedPetsStore {
  SavedPetsStore._();

  static final SavedPetsStore instance = SavedPetsStore._();

  final ValueNotifier<List<Pet>> pets = ValueNotifier<List<Pet>>([]);

  bool contains(Pet pet) {
    return pets.value.any((savedPet) => savedPet.id == pet.id);
  }

  void toggle(Pet pet) {
    if (pet.id == null) return;

    final updated = List<Pet>.from(pets.value);
    final index = updated.indexWhere((savedPet) => savedPet.id == pet.id);

    if (index >= 0) {
      updated.removeAt(index);
    } else {
      updated.add(pet);
    }

    pets.value = updated;
  }
}
