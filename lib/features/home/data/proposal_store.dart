import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:book_n_go/features/home/domain/trip_proposal.dart';

/// Guarda la propuesta en Firestore. El catálogo sigue en datos de prueba.
class ProposalStore {
  static Future<bool> save(TripProposal proposal) async {
    try {
      await FirebaseFirestore.instance.collection('proposals').doc(_documentId(proposal)).set({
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

String _documentId(TripProposal proposal) {
  final cleaned = proposal.name.trim().replaceAll('/', ' ');
  final name = cleaned.isEmpty ? 'Sin nombre' : cleaned;
  final now = DateTime.now();
  const months = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];
  final hour = now.hour.toString().padLeft(2, '0');
  final minute = now.minute.toString().padLeft(2, '0');
  final second = now.second.toString().padLeft(2, '0');
  return '$name · ${now.day} ${months[now.month - 1]} $hour:$minute:$second';
}
