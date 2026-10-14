import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/features/profile/data/dream_collage.dart';
import 'package:book_n_go/features/profile/data/dream_grade.dart';
import 'package:book_n_go/features/profile/data/profile_store.dart';

class TripCollageScreen extends StatefulWidget {
  const TripCollageScreen({super.key});

  @override
  State<TripCollageScreen> createState() => _TripCollageScreenState();
}

class _TripCollageScreenState extends State<TripCollageScreen> {
  final _picker = ImagePicker();
  final _photos = <XFile>[];
  String _travelerName = '';
  DreamLook _look = DreamLook.dosMil;
  Uint8List? _collage;
  bool _building = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    ProfileStore.watch(user).first.then((profile) {
      if (!mounted) return;
      setState(() => _travelerName = profile.fullName);
    });
  }

  Future<void> _addPhotos() async {
    final room = DreamCollage.maxPhotos - _photos.length;
    if (room <= 0) return;
    try {
      final picked = await _picker.pickMultiImage(
        limit: room,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked.isEmpty || !mounted) return;
      setState(() {
        _photos.addAll(picked);
        _collage = null;
      });
    } on PlatformException {
      _message('No se pudo abrir la galería. Cierra la app y vuelve a ejecutarla.');
    }
  }

  Future<void> _create() async {
    if (_photos.isEmpty || _building) return;
    setState(() => _building = true);
    try {
      final bytes = <Uint8List>[];
      for (final photo in _photos) {
        bytes.add(await photo.readAsBytes());
      }
      final collage = await DreamCollage.render(
        photos: bytes,
        travelerName: _travelerName,
        look: _look,
      );
      if (!mounted) return;
      setState(() => _collage = collage);
    } catch (_) {
      _message('No se pudo crear el collage.');
    } finally {
      if (mounted) setState(() => _building = false);
    }
  }

  Future<void> _saveAlbum() async {
    if (_photos.isEmpty || _saving || _building) return;
    setState(() => _saving = true);
    try {
      if (!await Gal.hasAccess()) {
        final granted = await Gal.requestAccess();
        if (!granted) {
          _message('Permite el acceso a Fotos para guardar el álbum.');
          return;
        }
      }
      for (var index = 0; index < _photos.length; index++) {
        final bytes = await _photos[index].readAsBytes();
        final still = await DreamCollage.renderPhoto(
          bytes,
          look: _look,
          seed: 9000 + index * 7919,
        );
        await Gal.putImageBytes(still, name: 'bookngo_${_look.id}_$index');
        await Future<void>.delayed(Duration.zero);
      }
      _message('Álbum guardado: ${_photos.length} fotos con filtro ${_look.label}.');
    } on GalException catch (error) {
      _message(_galleryMessage(error));
    } catch (_) {
      _message('No se pudo guardar el álbum.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _galleryMessage(GalException error) {
    return switch (error.type) {
      GalExceptionType.accessDenied => 'Permite el acceso a Fotos para guardar.',
      GalExceptionType.notEnoughSpace => 'No hay espacio para guardar las fotos.',
      GalExceptionType.notSupportedFormat => 'El formato no se pudo guardar.',
      GalExceptionType.unexpected => 'No se pudo guardar.',
    };
  }

  Future<void> _save() async {
    final collage = _collage;
    if (collage == null || _saving) return;
    setState(() => _saving = true);
    try {
      if (!await Gal.hasAccess()) {
        final granted = await Gal.requestAccess();
        if (!granted) {
          _message('Permite el acceso a Fotos para guardar el collage.');
          return;
        }
      }
      await Gal.putImageBytes(collage, name: 'bookngo_collage_${_look.id}');
      _message('Collage guardado en tus fotos.');
    } on GalException catch (error) {
      _message(_galleryMessage(error));
    } catch (_) {
      _message('No se pudo guardar el collage.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final collage = _collage;
    return AppScaffold(
      title: 'Fotos de mi viaje',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Elige el filtro Dream. Guarda cada foto en el álbum o ármalas en un collage. El logo queda sobre la imagen, sin fondo.',
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DreamLook.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final look = DreamLook.values[index];
                final selected = look.id == _look.id;
                return ChoiceChip(
                  label: Text('Dream ${look.label}'),
                  selected: selected,
                  onSelected: _saving || _building
                      ? null
                      : (_) => setState(() {
                          _look = look;
                          _collage = null;
                        }),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (collage != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(collage, fit: BoxFit.fitWidth),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_outlined),
              label: const Text('Guardar en fotos'),
            ),
            const SizedBox(height: 20),
          ],
          Row(
            children: [
              Text(
                '${_photos.length} de ${DreamCollage.maxPhotos}',
                style: AppTextStyles.titleMedium,
              ),
              const Spacer(),
              TextButton(
                onPressed: _photos.isEmpty
                    ? null
                    : () => setState(() {
                        _photos.clear();
                        _collage = null;
                      }),
                child: const Text('Quitar todas'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_photos.isEmpty)
            _EmptyPicker(onTap: _addPhotos)
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _photos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColorFiltered(
                        colorFilter: ColorFilter.matrix(_look.preview),
                        child: Image.file(
                          File(_photos[index].path),
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _photos.removeAt(index);
                            _collage = null;
                          }),
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _photos.length >= DreamCollage.maxPhotos || _saving || _building
                ? null
                : _addPhotos,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Subir fotos'),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _photos.isEmpty || _saving || _building ? null : _saveAlbum,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.photo_album_outlined),
            label: Text(_saving ? 'Guardando álbum…' : 'Guardar álbum'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _photos.isEmpty || _building || _saving ? null : _create,
            icon: _building
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(_building ? 'Creando collage…' : 'Crear collage'),
          ),
        ],
      ),
    );
  }
}

class _EmptyPicker extends StatelessWidget {
  const _EmptyPicker({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: const SizedBox(
          height: 160,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.photo_library_outlined, color: AppColors.primary, size: 32),
              SizedBox(height: 8),
              Text('Elige hasta 10 fotos de tu viaje'),
            ],
          ),
        ),
      ),
    );
  }
}
