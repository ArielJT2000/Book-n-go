import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';

/// Abre un PDF guardado en Storage. El título lo pone la app, no el nombre del archivo.
class CloudPdfScreen extends StatefulWidget {
  const CloudPdfScreen({
    super.key,
    required this.storagePath,
    required this.title,
  });

  final String storagePath;
  final String title;

  @override
  State<CloudPdfScreen> createState() => _CloudPdfScreenState();
}

class _CloudPdfScreenState extends State<CloudPdfScreen> {
  Uint8List? _bytes;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await FirebaseStorage.instance.ref(widget.storagePath).getData();
      if (!mounted) return;
      if (data == null || data.isEmpty) {
        setState(() => _error = 'El archivo está vacío.');
        return;
      }
      setState(() => _bytes = data);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'No se pudo bajar el PDF. Entra con tu cuenta e inténtalo de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.title,
      body: _bytes != null
          ? PdfViewer.data(
              _bytes!,
              sourceName: widget.title,
              params: PdfViewerParams(
                backgroundColor: AppColors.background,
              ),
            )
          : Center(
              child: _error == null
                  ? const CircularProgressIndicator(color: AppColors.primary)
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!, textAlign: TextAlign.center),
                    ),
            ),
    );
  }
}
