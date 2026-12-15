
import 'package:cloud_firestore/cloud_firestore.dart';

class AdoptionApplication {
  final String? id;
  final String petId;
  final String petName;
  final String adopterId;
  final String adopterName;
  final String shelterId;
  final String message;
  final String status;
  final DateTime? createdAt;

  AdoptionApplication({
    this.id,
    required this.petId,
    required this.petName,
    required this.adopterId,
    required this.adopterName,
    required this.shelterId,
    required this.message,
    this.status = 'Pending',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'petId': petId,
      'petName': petName,
      'adopterId': adopterId,
      'adopterName': adopterName,
      'shelterId': shelterId,
      'message': message,
      'status': status,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  factory AdoptionApplication.fromMap(
      Map<String, dynamic> map,
      String documentId,
      ) {
    return AdoptionApplication(
      id: documentId,
      petId: map['petId'] ?? '',
      petName: map['petName'] ?? '',
      adopterId: map['adopterId'] ?? '',
      adopterName: map['adopterName'] ?? '',
      shelterId: map['shelterId'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'Pending',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}
