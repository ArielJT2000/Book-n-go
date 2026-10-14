import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:book_n_go/features/home/domain/trip_proposal.dart';

/// Guarda la propuesta en Firestore. El catálogo sigue en datos de prueba.
class ProposalStore {
  static Future<bool> save(TripProposal proposal) async {
    try {
      await FirebaseFirestore.instance.collection('proposals').add({
        'experience': proposal.experience,
        'destination': proposal.destination,
        'travelDate': proposal.travelDateLabel,
        'dateUnknown': proposal.dateUnknown,
        'includes': proposal.includes,
        'adults': proposal.adults,
        'children': proposal.children,
        'childAges': proposal.childAges,
        'name': proposal.name,
        'phone': proposal.phone,
        'email': proposal.email,
        'budget': proposal.budget,
        'notes': proposal.notes,
        'uid': FirebaseAuth.instance.currentUser?.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (error, stack) {
      debugPrint('No se guardó la propuesta: $error\n$stack');
      return false;
    }
  }
}
