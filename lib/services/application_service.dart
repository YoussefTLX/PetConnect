
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/application.dart';

class ApplicationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // SUBMIT APPLICATION
  Future<void> submitApplication(
      AdoptionApplication application,
      ) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    if (user.uid != application.adopterId) {
      throw Exception('Unauthorized');
    }

    await _firestore.collection('applications').add(
      application.toMap(),
    );
  }

  // GET SHELTER APPLICATIONS
  Stream<List<AdoptionApplication>> getShelterApplications() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    return _firestore
        .collection('applications')
        .where('shelterId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AdoptionApplication.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();
    });
  }

  // GET ADOPTER APPLICATIONS
  Stream<List<AdoptionApplication>> getAdopterApplications() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    return _firestore
        .collection('applications')
        .where('adopterId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AdoptionApplication.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();
    });
  }

  // UPDATE APPLICATION STATUS
  Future<void> updateApplicationStatus(
      String applicationId,
      String status,
      ) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    if (status != 'Approved' && status != 'Rejected') {
      throw Exception('Invalid application status');
    }

    await _firestore.runTransaction((transaction) async {
      final applicationRef =
      _firestore.collection('applications').doc(applicationId);

      final applicationDoc = await transaction.get(applicationRef);

      if (!applicationDoc.exists) {
        throw Exception('Application not found');
      }

      final applicationData = applicationDoc.data()!;

      if (applicationData['shelterId'] != user.uid) {
        throw Exception('Unauthorized');
      }

      if (applicationData['status'] != 'Pending') {
        throw Exception('Application already processed');
      }

      final petRef =
      _firestore.collection('pets').doc(applicationData['petId']);

      final petDoc = await transaction.get(petRef);

      if (!petDoc.exists) {
        throw Exception('Pet not found');
      }

      if (status == 'Approved') {
        transaction.update(petRef, {
          'status': 'Adopted',
        });
      }

      transaction.update(applicationRef, {
        'status': status,
      });
    });
  }
}
