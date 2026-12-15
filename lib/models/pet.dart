
import 'package:cloud_firestore/cloud_firestore.dart';

class Pet {
  final String? id;
  final String name;
  final String type;
  final String breed;
  final String age;
  final String gender;
  final String description;
  final String imageUrl;
  final String shelterId;
  final String status;
  final DateTime? createdAt;

  Pet({
    this.id,
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
    required this.gender,
    required this.description,
    this.imageUrl = '',
    required this.shelterId,
    this.status = 'Available',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'breed': breed,
      'age': age,
      'gender': gender,
      'description': description,
      'imageUrl': imageUrl,
      'shelterId': shelterId,
      'status': status,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  factory Pet.fromMap(
      Map<String, dynamic> map, String documentId) {
    return Pet(
      id: documentId,
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      breed: map['breed'] ?? '',
      age: map['age'] ?? '',
      gender: map['gender'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      shelterId: map['shelterId'] ?? '',
      status: map['status'] ?? 'Available',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}
