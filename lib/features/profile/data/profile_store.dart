import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:book_n_go/features/profile/domain/traveler_profile.dart';

/// Perfil del viajero en Firestore y su foto en Storage.
class ProfileStore {
  static DocumentReference<Map<String, dynamic>> _doc(String uid) {
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  static Stream<TravelerProfile> watch(User user) {
    return _doc(user.uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return TravelerProfile.fromAuth(user);
      return TravelerProfile.fromMap(data, user);
    });
  }

  static Future<void> saveNames(
    User user, {
    required String firstName,
    required String lastName,
  }) async {
    final name = [firstName, lastName]
        .where((part) => part.isNotEmpty)
        .join(' ');
    await user.updateDisplayName(name);
    await _doc(user.uid).set({
      'firstName': firstName,
      'lastName': lastName,
      'email': user.email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> uploadPhoto(User user, Uint8List bytes) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/profile_${user.uid}.jpg');
    await file.writeAsBytes(bytes, flush: true);

    String? url;
    try {
      final ref = FirebaseStorage.instance.ref('users/${user.uid}/profile.jpg');
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      url = await ref.getDownloadURL();
      await user.updatePhotoURL(url);
    } catch (error, stack) {
      debugPrint('La foto quedó en el teléfono: $error\n$stack');
    }

    await _doc(user.uid).set({
      'localPhotoPath': file.path,
      if (url != null) 'photoUrl': url,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> saveNamesQuietly(
    User user, {
    required String firstName,
    required String lastName,
  }) async {
    try {
      await saveNames(user, firstName: firstName, lastName: lastName);
    } catch (error, stack) {
      debugPrint('No se guardó el perfil: $error\n$stack');
    }
  }
}
