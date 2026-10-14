import 'package:firebase_auth/firebase_auth.dart';

/// Nombre, apellido y foto que identifican al viajero.
class TravelerProfile {
  const TravelerProfile({
    required this.firstName,
    required this.lastName,
    this.photoUrl,
    this.localPhotoPath,
  });

  final String firstName;
  final String lastName;
  final String? photoUrl;
  final String? localPhotoPath;

  String get fullName {
    return [firstName, lastName].where((part) => part.trim().isNotEmpty).join(' ');
  }

  String get initial {
    final source = fullName.trim();
    if (source.isEmpty) return '?';
    return source[0].toUpperCase();
  }

  factory TravelerProfile.fromAuth(User user) {
    final parts = (user.displayName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    return TravelerProfile(
      firstName: parts.isEmpty ? '' : parts.first,
      lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
      photoUrl: user.photoURL,
    );
  }

  factory TravelerProfile.fromMap(Map<String, dynamic> data, User user) {
    final fallback = TravelerProfile.fromAuth(user);
    final first = (data['firstName'] as String?)?.trim();
    final last = (data['lastName'] as String?)?.trim();
    final photo = (data['photoUrl'] as String?)?.trim();
    final local = (data['localPhotoPath'] as String?)?.trim();
    return TravelerProfile(
      firstName: first == null || first.isEmpty ? fallback.firstName : first,
      lastName: last ?? fallback.lastName,
      photoUrl: photo == null || photo.isEmpty ? fallback.photoUrl : photo,
      localPhotoPath: local == null || local.isEmpty ? null : local,
    );
  }
}
