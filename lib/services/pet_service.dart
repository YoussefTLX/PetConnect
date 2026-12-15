
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:petconnect/models/pet.dart';

class PetService {

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // ADD ANIMAL
  Future<void> addPet(Pet pet) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    await _firestore.collection('pets').add(
      pet.toMap(),
    );
  }

  // GET SHELTER ANIMALS
  Stream<List<Pet>> getShelterPets() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    return _firestore
        .collection('pets')
        .where('shelterId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Pet.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // UPDATE ANIMAL
  Future<void> updatePet(Pet pet) async {
    if (pet.id == null) {
      throw Exception('Pet ID is missing');
    }

    final user = _auth.currentUser;

    if (user == null || user.uid != pet.shelterId) {
      throw Exception('Unauthorized');
    }

    await _firestore
        .collection('pets')
        .doc(pet.id)
        .update({
      'name': pet.name,
      'type': pet.type,
      'breed': pet.breed,
      'age': pet.age,
      'gender': pet.gender,
      'description': pet.description,
      'imageUrl': pet.imageUrl,
      'status': pet.status,
    });
  }

  // DELETE ANIMAL
  Future<void> deletePet(String petId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    final petDoc = await _firestore
        .collection('pets')
        .doc(petId)
        .get();

    if (!petDoc.exists ||
        petDoc.data()?['shelterId'] != user.uid) {
      throw Exception('Unauthorized');
    }

    await _firestore
        .collection('pets')
        .doc(petId)
        .delete();
  }


  Stream<List<Pet>> getAvailablePets() {
    return _firestore
        .collection('pets')
        .where('status', isEqualTo: 'Available')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Pet.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

}
