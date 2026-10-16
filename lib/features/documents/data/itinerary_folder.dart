import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Deja creada `users/{uid}/itineraries` al entrar la cuenta.
/// El cliente no puede subir los PDF; solo este marcador.
class ItineraryFolder {
  static Future<void> ensureForCurrentUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final ref = FirebaseStorage.instance.ref('users/$uid/itineraries/.keep');
    try {
      await ref.getMetadata();
      return;
    } catch (_) {}
    try {
      await ref.putString(
        'carpeta de boucher',
        metadata: SettableMetadata(contentType: 'text/plain'),
      );
    } catch (error) {
      debugPrint('No se creó la carpeta de boucher: $error');
    }
  }

  static void ensureInBackground() {
    unawaited(ensureForCurrentUser());
  }
}
