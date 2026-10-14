import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:book_n_go/core/router/app_router.dart';
import 'package:book_n_go/core/session/app_session.dart';
import 'package:book_n_go/core/theme/appearance_section.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/core/widgets/empty_state.dart';
import 'package:book_n_go/features/profile/data/profile_store.dart';
import 'package:book_n_go/features/profile/domain/traveler_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _picker = ImagePicker();
  StreamSubscription<TravelerProfile>? _profileSub;
  User? _user;
  TravelerProfile? _profile;
  bool _dirty = false;
  bool _savingName = false;
  bool _uploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (AppSession.isGuest || user == null) return;
    _user = user;
    final initial = TravelerProfile.fromAuth(user);
    _profile = initial;
    _firstName.text = initial.firstName;
    _lastName.text = initial.lastName;
    _profileSub = ProfileStore.watch(user).listen((profile) {
      if (!mounted) return;
      setState(() {
        _profile = profile;
        if (!_dirty) {
          _firstName.text = profile.firstName;
          _lastName.text = profile.lastName;
        }
      });
    });
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    final user = _user;
    if (user == null || _uploadingPhoto) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar una foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
    } on PlatformException {
      _message('No se pudo abrir la galería. Cierra la app y vuelve a ejecutarla.');
      return;
    }
    if (file == null || !mounted) return;
    setState(() => _uploadingPhoto = true);
    try {
      await ProfileStore.uploadPhoto(user, await file.readAsBytes());
    } catch (_) {
      _message('No se pudo subir la foto. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _saveNames() async {
    final user = _user;
    if (user == null || _savingName) return;
    final firstName = _firstName.text.trim();
    final lastName = _lastName.text.trim();
    if (firstName.isEmpty || lastName.isEmpty) {
      _message('Escribe tu nombre y tu apellido.');
      return;
    }
    setState(() => _savingName = true);
    try {
      await ProfileStore.saveNames(
        user,
        firstName: firstName,
        lastName: lastName,
      );
      if (!mounted) return;
      setState(() => _dirty = false);
      _message('Nombre guardado.');
    } catch (_) {
      _message('No se pudo guardar el nombre.');
    } finally {
      if (mounted) setState(() => _savingName = false);
    }
  }

  Future<void> _signOut() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Salir de la cuenta'),
        content: const Text('¿Quieres cerrar la sesión en este teléfono?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (leave != true || !mounted) return;
    await FirebaseAuth.instance.signOut();
    AppSession.enterAsGuest();
    if (mounted) context.go(AppRoutes.login);
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (AppSession.isGuest || user == null) {
      return AppScaffold(
        title: 'Perfil',
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            EmptyState(
              icon: Icons.person_outline,
              title: 'Estás como invitado',
              subtitle: 'Inicia sesión para ver tu perfil y guardar tus propuestas.',
              actionLabel: 'Iniciar sesión',
              onAction: () => context.go(AppRoutes.login),
            ),
            const SizedBox(height: 12),
            const AppearanceSection(),
          ],
        ),
      );
    }

    final profile = _profile ?? TravelerProfile.fromAuth(user);
    final displayName = profile.fullName.isEmpty ? 'Tu cuenta' : profile.fullName;
    final email = user.email ?? 'Sin correo';

    return AppScaffold(
      title: 'Perfil',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SizedBox(height: 8),
          Center(child: _Avatar(profile: profile, uploading: _uploadingPhoto, onTap: _changePhoto)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _uploadingPhoto ? null : _changePhoto,
            child: const Text('Cambiar foto'),
          ),
          Text(displayName, textAlign: TextAlign.center, style: AppTextStyles.headlineLarge),
          const SizedBox(height: 4),
          Text(email, textAlign: TextAlign.center, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 24),
          Text('Tus datos', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 10),
          TextField(
            controller: _firstName,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nombre'),
            onChanged: (_) => setState(() => _dirty = true),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _lastName,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Apellido'),
            onChanged: (_) => setState(() => _dirty = true),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _savingName ? null : _saveNames,
            child: Text(_savingName ? 'Guardando…' : 'Guardar nombre'),
          ),
          const SizedBox(height: 24),
          _InfoTile(
            icon: Icons.mail_outline,
            label: 'Correo',
            value: email,
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.login,
            label: 'Ingreso',
            value: _providerLabel(user),
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.luggage_outlined,
            label: 'Viajes',
            value: 'Ver mis viajes',
            onTap: () => context.push(AppRoutes.myTrips),
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.photo_library_outlined,
            label: 'Fotos de mi viaje',
            value: 'Crear collage con filtro Dream',
            onTap: () => context.push(AppRoutes.tripPhotos),
          ),
          const SizedBox(height: 24),
          const AppearanceSection(),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: _signOut,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Salir de la cuenta'),
          ),
        ],
      ),
    );
  }

  String _providerLabel(User user) {
    final ids = user.providerData.map((info) => info.providerId);
    if (ids.contains('google.com')) return 'Google';
    if (ids.contains('password')) return 'Correo y contraseña';
    return 'Cuenta de Book N Go';
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.profile,
    required this.uploading,
    required this.onTap,
  });

  final TravelerProfile profile;
  final bool uploading;
  final VoidCallback onTap;

  ImageProvider? _photo(TravelerProfile profile) {
    final local = profile.localPhotoPath;
    if (local != null && File(local).existsSync()) return FileImage(File(local));
    final remote = profile.photoUrl;
    if (remote != null && remote.isNotEmpty) return NetworkImage(remote);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final image = _photo(profile);
    return GestureDetector(
      onTap: uploading ? null : onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.lavender,
            backgroundImage: image,
            child: image == null
                ? Text(
                    profile.initial,
                    style: AppTextStyles.displayMedium.copyWith(color: AppColors.primary),
                  )
                : null,
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: uploading
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.photo_camera, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.bodySmall),
                    const SizedBox(height: 2),
                    Text(value, style: AppTextStyles.titleMedium),
                  ],
                ),
              ),
              if (onTap != null) Icon(Icons.chevron_right, color: AppColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}
