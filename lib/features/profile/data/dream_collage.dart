import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:book_n_go/core/constants/app_assets.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/features/profile/data/dream_grade.dart';

/// Collage con el filtro Dream de Book N Go y el logo como marca.
class DreamCollage {
  static const name = 'Dream';
  static const maxPhotos = 10;

  /// Aproximación para la cuadrícula. La foto guardada usa [DreamGrade].
  static const matrix = <double>[
    1.06, 0.03, 0.00, 0, 8,
    0.02, 1.01, 0.01, 0, 6,
    0.00, 0.01, 0.94, 0, 10,
    0, 0, 0, 1, 0,
  ];

  static Future<Uint8List> render({
    required List<Uint8List> photos,
    required String travelerName,
    DreamLook look = DreamLook.dosMil,
  }) async {
    if (photos.isEmpty) {
      throw StateError('El collage necesita al menos una foto.');
    }
    final selected = photos.take(maxPhotos).toList();
    final images = <ui.Image>[];
    ui.Image? logo;
    try {
      for (final bytes in selected) {
        images.add(await _decode(bytes, 900));
      }
      logo = await _loadLogo();
      return await _compose(images, logo, travelerName.trim(), look);
    } finally {
      for (final image in images) {
        image.dispose();
      }
      logo?.dispose();
    }
  }

  static Future<ui.Image> _decode(Uint8List bytes, int targetWidth) async {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: targetWidth);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  static Future<ui.Image?> _loadLogo() async {
    try {
      final data = await rootBundle.load(AppAssets.logo);
      return _decode(data.buffer.asUint8List(), 520);
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List> renderPhoto(
    Uint8List bytes, {
    required DreamLook look,
    required int seed,
  }) async {
    final image = await _decode(bytes, 1400);
    ui.Image? logo;
    ui.Image? graded;
    try {
      final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final pixels = Uint8List.fromList(raw!.buffer.asUint8List());
      DreamGrade.apply(
        pixels,
        image.width,
        image.height,
        seed: seed,
        look: look,
      );
      graded = await _imageFromPixels(pixels, image.width, image.height);
      logo = await _loadLogo();
      return _composeStill(graded, logo, look);
    } finally {
      image.dispose();
      graded?.dispose();
      logo?.dispose();
    }
  }

  static Future<Uint8List> _composeStill(
    ui.Image photo,
    ui.Image? logo,
    DreamLook look,
  ) async {
    final width = photo.width.toDouble();
    final height = photo.height.toDouble();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImage(photo, Offset.zero, Paint());
    final area = Rect.fromLTWH(0, 0, width, height);
    _paintFinish(canvas, area, leak: look == DreamLook.tresMil ? 1 : 0.65);
    if (logo != null) {
      _paintLogo(canvas, logo, area, widthFactor: 0.28);
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(photo.width, photo.height);
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  static Future<Uint8List> _compose(
    List<ui.Image> images,
    ui.Image? logo,
    String travelerName,
    DreamLook look,
  ) async {
    const width = 1080;
    const height = 1440;
    const footer = 156.0;
    const pad = 32.0;
    const gap = 10.0;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = const Color(0xFFFBF8F4),
    );

    final photoArea = Rect.fromLTWH(
      pad,
      pad,
      width - pad * 2,
      height - footer - pad,
    );
    final cells = _cells(images.length, photoArea, gap);
    final sources = <Uint8List>[];
    for (final image in images) {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      sources.add(bytes!.buffer.asUint8List());
    }

    for (var i = 0; i < images.length; i++) {
      await Future<void>.delayed(Duration.zero);
      final dest = cells[i];
      final cellWidth = math.max(1, dest.width.round());
      final cellHeight = math.max(1, dest.height.round());
      final pixels = _coverPixels(
        sources[i],
        images[i].width,
        images[i].height,
        cellWidth,
        cellHeight,
      );
      DreamGrade.apply(
        pixels,
        cellWidth,
        cellHeight,
        seed: 4100 + i * 7919,
        look: look,
      );
      final graded = await _imageFromPixels(pixels, cellWidth, cellHeight);
      final radius = RRect.fromRectAndRadius(dest, const Radius.circular(14));
      canvas.save();
      canvas.clipRRect(radius);
      canvas.drawImageRect(
        graded,
        Rect.fromLTWH(0, 0, cellWidth.toDouble(), cellHeight.toDouble()),
        dest,
        Paint(),
      );
      canvas.restore();
      graded.dispose();
    }

    _paintFinish(canvas, photoArea, leak: look == DreamLook.tresMil ? 1 : 0.7);

    if (logo != null) {
      _paintLogo(canvas, logo, photoArea, widthFactor: 0.22);
    }
    _paintFooter(canvas, width.toDouble(), height.toDouble(), footer, travelerName);

    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  static void _paintLogo(
    Canvas canvas,
    ui.Image logo,
    Rect area, {
    required double widthFactor,
  }) {
    final logoWidth = (area.width * widthFactor).clamp(120.0, 280.0);
    final logoHeight = logoWidth * logo.height / logo.width;
    final dest = Rect.fromLTWH(
      area.right - logoWidth - 18,
      area.bottom - logoHeight - 16,
      logoWidth,
      logoHeight,
    );
    final source = Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble());
    canvas.drawImageRect(
      logo,
      source,
      dest.shift(const Offset(1.5, 2)),
      Paint()..colorFilter = const ColorFilter.mode(Color(0x66000000), BlendMode.srcIn),
    );
    canvas.drawImageRect(logo, source, dest, Paint());
  }

  static void _paintFooter(
    Canvas canvas,
    double width,
    double height,
    double footer,
    String travelerName,
  ) {
    final dream = TextPainter(
      text: const TextSpan(
        text: 'Dream',
        style: TextStyle(
          fontFamily: 'BrittanySignature',
          fontSize: 42,
          color: AppColors.primary,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final caption = travelerName.isEmpty
        ? 'Filtro Dream · Book N Go'
        : '$travelerName · Filtro Dream';
    final line = TextPainter(
      text: TextSpan(
        text: caption,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF5E5578),
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width - 80);

    final top = height - footer + 28;
    dream.paint(canvas, Offset((width - dream.width) / 2, top));
    line.paint(canvas, Offset((width - line.width) / 2, top + dream.height + 4));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(width / 2 - 28, height - 22, 56, 5),
        const Radius.circular(4),
      ),
      Paint()..color = AppColors.primary,
    );
  }

  static Future<ui.Image> _imageFromPixels(
    Uint8List pixels,
    int width,
    int height,
  ) {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      pixels,
      width,
      height,
      ui.PixelFormat.rgba8888,
      done.complete,
    );
    return done.future;
  }

  static Uint8List _coverPixels(
    Uint8List source,
    int sourceWidth,
    int sourceHeight,
    int destWidth,
    int destHeight,
  ) {
    final src = _cover(
      sourceWidth / sourceHeight,
      destWidth / destHeight,
      sourceWidth,
      sourceHeight,
    );
    final pixels = Uint8List(destWidth * destHeight * 4);
    for (var y = 0; y < destHeight; y++) {
      final sy = src.top + (y + 0.5) * src.height / destHeight;
      final y0 = sy.floor().clamp(0, sourceHeight - 1);
      final y1 = math.min(y0 + 1, sourceHeight - 1);
      final yBlend = sy - y0;
      for (var x = 0; x < destWidth; x++) {
        final sx = src.left + (x + 0.5) * src.width / destWidth;
        final x0 = sx.floor().clamp(0, sourceWidth - 1);
        final x1 = math.min(x0 + 1, sourceWidth - 1);
        final xBlend = sx - x0;
        final dest = (y * destWidth + x) * 4;
        for (var channel = 0; channel < 4; channel++) {
          final a = source[(y0 * sourceWidth + x0) * 4 + channel];
          final b = source[(y0 * sourceWidth + x1) * 4 + channel];
          final c = source[(y1 * sourceWidth + x0) * 4 + channel];
          final d = source[(y1 * sourceWidth + x1) * 4 + channel];
          final top = a + (b - a) * xBlend;
          final bottom = c + (d - c) * xBlend;
          pixels[dest + channel] = (top + (bottom - top) * yBlend).round().clamp(0, 255);
        }
      }
    }
    return pixels;
  }

  static void _paintFinish(Canvas canvas, Rect photoArea, {required double leak}) {
    canvas.save();
    canvas.clipRect(photoArea);
    canvas.drawRect(
      photoArea,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(photoArea.right - photoArea.width * 0.08, photoArea.top + photoArea.height * 0.12),
          photoArea.width * 0.62,
          [
            Color.fromARGB((0x38 * leak).round(), 0xFF, 0x6B, 0x29),
            const Color(0x00FF2E14),
          ],
        )
        ..blendMode = BlendMode.screen,
    );
    final edge = (255 * (1 - DreamGrade.vignette)).round();
    canvas.drawRect(
      photoArea,
      Paint()
        ..shader = ui.Gradient.radial(
          photoArea.center,
          photoArea.shortestSide * 0.72,
          [
            const Color(0xFFFFFFFF),
            Color.fromARGB(255, edge, edge, edge),
          ],
          const [0.55, 1],
        )
        ..blendMode = BlendMode.multiply,
    );
    canvas.restore();
  }

  static Rect _cover(
    double srcAspect,
    double destAspect,
    int sourceWidth,
    int sourceHeight,
  ) {
    if (srcAspect > destAspect) {
      final cropWidth = sourceHeight * destAspect;
      final left = (sourceWidth - cropWidth) / 2;
      return Rect.fromLTWH(left, 0, cropWidth, sourceHeight.toDouble());
    }
    final cropHeight = sourceWidth / destAspect;
    final top = (sourceHeight - cropHeight) / 2;
    return Rect.fromLTWH(0, top, sourceWidth.toDouble(), cropHeight);
  }

  static List<Rect> _cells(int count, Rect area, double gap) {
    final rows = switch (count) {
      1 => const [(1, 1.0)],
      2 => const [(1, 1.0), (1, 1.0)],
      3 => const [(1, 1.15), (2, 1.0)],
      4 => const [(2, 1.0), (2, 1.0)],
      5 => const [(2, 1.0), (3, 1.0)],
      6 => const [(3, 1.0), (3, 1.0)],
      7 => const [(1, 1.2), (3, 1.0), (3, 1.0)],
      8 => const [(2, 1.0), (3, 1.0), (3, 1.0)],
      9 => const [(3, 1.0), (3, 1.0), (3, 1.0)],
      _ => const [(1, 1.25), (3, 1.0), (3, 1.0), (3, 1.0)],
    };

    final weight = rows.fold<double>(0, (sum, row) => sum + row.$2);
    final innerHeight = area.height - gap * (rows.length - 1);
    var y = area.top;
    var index = 0;
    final rects = <Rect>[];

    for (final row in rows) {
      if (index >= count) break;
      final rowHeight = innerHeight * (row.$2 / weight);
      final columns = math.min(row.$1, count - index);
      final cellWidth = (area.width - gap * (columns - 1)) / columns;
      for (var column = 0; column < columns; column++) {
        rects.add(
          Rect.fromLTWH(
            area.left + column * (cellWidth + gap),
            y,
            cellWidth,
            rowHeight,
          ),
        );
        index++;
      }
      y += rowHeight + gap;
    }
    return rects;
  }
}
