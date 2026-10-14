import 'dart:math' as math;
import 'dart:typed_data';

/// Grado Dream de Book N Go para fotos del viaje.
///
/// Cuatro intensidades de película: grano, calor y textura. Son puntos de
/// partida propios, no parámetros internos de ninguna app de filtros.
class DreamLook {
  const DreamLook({
    required this.id,
    required this.label,
    required this.exposureEv,
    required this.contrast,
    required this.temperatureK,
    required this.saturation,
    required this.fade,
    required this.grain,
    required this.bloom,
    required this.halation,
    required this.monochrome,
    required this.preview,
  });

  final String id;
  final String label;
  final double exposureEv;
  final int contrast;
  final double temperatureK;
  final int saturation;
  final int fade;
  final int grain;
  final double bloom;
  final double halation;
  final bool monochrome;
  final List<double> preview;

  static const mil = DreamLook(
    id: '1000',
    label: '1000',
    exposureEv: 0,
    contrast: 6,
    temperatureK: 5600,
    saturation: -6,
    fade: 8,
    grain: 24,
    bloom: 0.10,
    halation: 0.08,
    monochrome: false,
    preview: <double>[
      1.03, 0.02, 0.00, 0, 6,
      0.01, 1.00, 0.01, 0, 4,
      0.00, 0.01, 0.97, 0, 8,
      0, 0, 0, 1, 0,
    ],
  );

  static const dosMil = DreamLook(
    id: '2000',
    label: '2000',
    exposureEv: -0.08,
    contrast: 12,
    temperatureK: 6100,
    saturation: -2,
    fade: 10,
    grain: 42,
    bloom: 0.16,
    halation: 0.18,
    monochrome: false,
    preview: <double>[
      1.08, 0.04, 0.00, 0, 8,
      0.02, 1.02, 0.01, 0, 4,
      0.00, 0.00, 0.90, 0, 6,
      0, 0, 0, 1, 0,
    ],
  );

  static const tresMil = DreamLook(
    id: '3000',
    label: '3000',
    exposureEv: -0.04,
    contrast: 20,
    temperatureK: 7000,
    saturation: 10,
    fade: 4,
    grain: 62,
    bloom: 0.26,
    halation: 0.36,
    monochrome: false,
    preview: <double>[
      1.16, 0.06, 0.00, 0, 10,
      0.02, 1.00, 0.00, 0, 2,
      0.00, 0.00, 0.78, 0, 0,
      0, 0, 0, 1, 0,
    ],
  );

  static const blancoNegro = DreamLook(
    id: 'bn',
    label: 'B/N',
    exposureEv: -0.06,
    contrast: 18,
    temperatureK: 5600,
    saturation: -100,
    fade: 8,
    grain: 50,
    bloom: 0.08,
    halation: 0.04,
    monochrome: true,
    preview: <double>[
      0.33, 0.56, 0.11, 0, 8,
      0.33, 0.56, 0.11, 0, 8,
      0.33, 0.56, 0.11, 0, 8,
      0, 0, 0, 1, 0,
    ],
  );

  static const values = <DreamLook>[mil, dosMil, tresMil, blancoNegro];
}

class DreamGrade {
  static const exposureEv = -0.10;
  static const contrast = 10;
  static const temperatureK = 5900.0;
  static const tint = 3;
  static const saturation = -8;
  static const highlights = -28;
  static const shadows = 16;
  static const whites = -8;
  static const blacks = 7;
  static const fade = 12;
  static const grain = 30;
  static const bloom = 0.18;
  static const halation = 0.22;
  static const vignette = 0.15;

  static final List<double> _toLinear = List<double>.generate(
    256,
    (value) => _srgbToLinear(value / 255),
  );
  static final List<int> _toByte = List<int>.generate(4096, (step) {
    final encoded = _linearToSrgb(step / 4095);
    return (encoded * 255).round().clamp(0, 255);
  });
  static final List<double> _curve = _toneCurve();

  static void apply(
    Uint8List rgba,
    int width,
    int height, {
    required int seed,
    DreamLook look = DreamLook.dosMil,
  }) {
    final count = width * height;
    final linear = Float32List(count * 3);
    final exposure = math.pow(2, look.exposureEv).toDouble();
    final balance = _kelvinGain(look.temperatureK);
    final contrastGain = 1 + look.contrast / 100;
    const pivot = 0.18;
    final saturationGain = 1 + look.saturation / 100;

    for (var i = 0; i < count; i++) {
      final pixel = i * 4;
      var red = _toLinear[rgba[pixel]] * exposure * balance.$1;
      var green = _toLinear[rgba[pixel + 1]] * exposure * balance.$2;
      var blue = _toLinear[rgba[pixel + 2]] * exposure * balance.$3;
      final tintGain = tint / 100 * 0.04;
      red *= 1 + tintGain;
      blue *= 1 + tintGain;
      green *= 1 - tintGain;

      final luma = _luma(red, green, blue);
      final shadowMask = 1 - _smooth(luma / 0.45);
      final highlightMask = _smooth((luma - 0.55) / 0.45);
      final blackMask = 1 - _smooth(luma / 0.18);
      final whiteMask = _smooth((luma - 0.72) / 0.28);
      final lift = shadowMask * (shadows / 100) * 0.22 + blackMask * (blacks / 100) * 0.12;
      final roll = highlightMask * (-highlights / 100) * 0.28 + whiteMask * (-whites / 100) * 0.12;
      red = (red + lift) * (1 - roll);
      green = (green + lift) * (1 - roll);
      blue = (blue + lift) * (1 - roll);

      red = ((red - pivot) * contrastGain + pivot).clamp(0.0, 1.2);
      green = ((green - pivot) * contrastGain + pivot).clamp(0.0, 1.2);
      blue = ((blue - pivot) * contrastGain + pivot).clamp(0.0, 1.2);

      final tone = _luma(red, green, blue).clamp(0.0, 1.0);
      final mapped = _curve[(tone * 255).round().clamp(0, 255)];
      final scale = tone < 0.0008 ? 1.0 : mapped / tone;
      red = (red * scale).clamp(0.0, 1.2);
      green = (green * scale).clamp(0.0, 1.2);
      blue = (blue * scale).clamp(0.0, 1.2);

      if (look.monochrome) {
        final gray = _luma(red, green, blue);
        red = gray;
        green = gray;
        blue = gray;
      } else {
        final gray = _luma(red, green, blue);
        red = gray + (red - gray) * saturationGain;
        green = gray + (green - gray) * saturationGain;
        blue = gray + (blue - gray) * saturationGain;
        final split = _splitTone(_luma(red, green, blue).clamp(0.0, 1.0));
        red = red * 0.82 + split.$1 * 0.18;
        green = green * 0.82 + split.$2 * 0.18;
        blue = blue * 0.82 + split.$3 * 0.18;
      }

      final fadeMix = look.fade / 100 * 0.28;
      red = red * (1 - fadeMix) + 0.45 * fadeMix;
      green = green * (1 - fadeMix) + 0.43 * fadeMix;
      blue = blue * (1 - fadeMix) + 0.40 * fadeMix;

      final base = i * 3;
      linear[base] = red.clamp(0.0, 1.0);
      linear[base + 1] = green.clamp(0.0, 1.0);
      linear[base + 2] = blue.clamp(0.0, 1.0);
    }

    _bloomAndHalation(linear, width, height, bloom: look.bloom, halation: look.halation);
    _grain(linear, width, height, seed, look.grain, monochrome: look.monochrome);
    _writeBytes(linear, rgba, count);
  }

  static void _bloomAndHalation(
    Float32List linear,
    int width,
    int height, {
    required double bloom,
    required double halation,
  }) {
    final count = width * height;
    final highlights = Float32List(count);
    final cores = Float32List(count);
    for (var i = 0; i < count; i++) {
      final base = i * 3;
      final luma = _luma(linear[base], linear[base + 1], linear[base + 2]);
      highlights[i] = _softKnee(luma, 0.78, 0.15);
      cores[i] = _softKnee(luma, 0.82, 0.20);
    }
    final bloomRadius = math.max(2, (12 * width / 1920).round());
    final haloRadius = math.max(1, (7 * width / 1920).round());
    _blur(highlights, width, height, bloomRadius);
    _blur(cores, width, height, haloRadius);

    for (var i = 0; i < count; i++) {
      final base = i * 3;
      final glow = highlights[i] * bloom;
      linear[base] = _screen(linear[base], glow * 1.0);
      linear[base + 1] = _screen(linear[base + 1], glow * 0.85);
      linear[base + 2] = _screen(linear[base + 2], glow * 0.55);
      final halo = cores[i] * halation;
      linear[base] = _screen(linear[base], halo * 1.0);
      linear[base + 1] = _screen(linear[base + 1], halo * 0.32);
      linear[base + 2] = _screen(linear[base + 2], halo * 0.12);
    }
  }

  static void _grain(
    Float32List linear,
    int width,
    int height,
    int seed,
    int grain, {
    required bool monochrome,
  }) {
    final random = math.Random(seed);
    final count = width * height;
    final amount = grain / 100 * 0.08;
    final chromaScale = monochrome ? 0.0 : 0.14;
    for (var i = 0; i < count; i++) {
      final base = i * 3;
      final luma = _luma(linear[base], linear[base + 1], linear[base + 2]);
      final midtone = (1 - (2 * luma - 1).abs()).clamp(0.0, 1.0);
      final lumaNoise = _gaussian(random) * amount * (0.25 + 0.75 * midtone);
      final chroma = _gaussian(random) * amount * chromaScale * midtone;
      linear[base] = (linear[base] + lumaNoise + chroma).clamp(0.0, 1.0);
      linear[base + 1] = (linear[base + 1] + lumaNoise).clamp(0.0, 1.0);
      linear[base + 2] = (linear[base + 2] + lumaNoise - chroma).clamp(0.0, 1.0);
    }
  }

  static void _writeBytes(Float32List linear, Uint8List rgba, int count) {
    for (var i = 0; i < count; i++) {
      final pixel = i * 4;
      final base = i * 3;
      rgba[pixel] = _byte(linear[base]);
      rgba[pixel + 1] = _byte(linear[base + 1]);
      rgba[pixel + 2] = _byte(linear[base + 2]);
      rgba[pixel + 3] = 255;
    }
  }

  static int _byte(double linear) {
    final step = (linear.clamp(0.0, 1.0) * 4095).round();
    return _toByte[step];
  }

  static double _softKnee(double luma, double threshold, double knee) {
    final delta = luma - (threshold - knee / 2);
    if (delta <= 0) return 0;
    if (delta >= knee) return ((luma - threshold) / (1 - threshold)).clamp(0.0, 1.0);
    final t = delta / knee;
    return (knee * t * t) / (1 - threshold);
  }

  static double _screen(double base, double glow) {
    final layer = glow.clamp(0.0, 1.0);
    return (1 - (1 - base.clamp(0.0, 1.0)) * (1 - layer)).clamp(0.0, 1.0);
  }

  static void _blur(Float32List pixels, int width, int height, int radius) {
    if (radius <= 0) return;
    final horizontal = Float32List(pixels.length);
    final window = radius * 2 + 1;
    for (var y = 0; y < height; y++) {
      final row = y * width;
      var sum = 0.0;
      for (var i = -radius; i <= radius; i++) {
        sum += pixels[row + i.clamp(0, width - 1)];
      }
      for (var x = 0; x < width; x++) {
        horizontal[row + x] = sum / window;
        sum += pixels[row + (x + radius + 1).clamp(0, width - 1)];
        sum -= pixels[row + (x - radius).clamp(0, width - 1)];
      }
    }
    for (var x = 0; x < width; x++) {
      var sum = 0.0;
      for (var i = -radius; i <= radius; i++) {
        sum += horizontal[i.clamp(0, height - 1) * width + x];
      }
      for (var y = 0; y < height; y++) {
        pixels[y * width + x] = sum / window;
        sum += horizontal[(y + radius + 1).clamp(0, height - 1) * width + x];
        sum -= horizontal[(y - radius).clamp(0, height - 1) * width + x];
      }
    }
  }

  static (double, double, double) _splitTone(double luma) {
    final shadowWeight = math.pow(1 - luma, 1.35).toDouble();
    final highlightWeight = math.pow(luma, 1.35).toDouble() * 1.12;
    final midWeight = math.sin(luma * math.pi) * 0.65;
    final total = shadowWeight + highlightWeight + midWeight;
    final shadow = _hsl(205, 0.08, luma);
    final mid = _hsl(32, 0.04, luma);
    final highlight = _hsl(43, 0.10, luma);
    return (
      (shadow.$1 * shadowWeight + mid.$1 * midWeight + highlight.$1 * highlightWeight) / total,
      (shadow.$2 * shadowWeight + mid.$2 * midWeight + highlight.$2 * highlightWeight) / total,
      (shadow.$3 * shadowWeight + mid.$3 * midWeight + highlight.$3 * highlightWeight) / total,
    );
  }

  static (double, double, double) _hsl(double hue, double saturation, double light) {
    final sector = (hue % 360) / 60;
    final chroma = (1 - (2 * light - 1).abs()) * saturation;
    final match = chroma * (1 - ((sector % 2) - 1).abs());
    final base = light - chroma / 2;
    final (double red, double green, double blue) = switch (sector.floor()) {
      0 => (chroma, match, 0.0),
      1 => (match, chroma, 0.0),
      2 => (0.0, chroma, match),
      3 => (0.0, match, chroma),
      4 => (match, 0.0, chroma),
      _ => (chroma, 0.0, match),
    };
    return (red + base, green + base, blue + base);
  }

  static List<double> _toneCurve() {
    const xs = [0.0, 0.20, 0.50, 0.80, 1.0];
    const ys = [0.035, 0.17, 0.52, 0.86, 0.97];
    final slopes = _monotoneSlopes(xs, ys);
    return List<double>.generate(256, (index) {
      final x = index / 255;
      var segment = 0;
      while (segment < xs.length - 2 && x > xs[segment + 1]) {
        segment++;
      }
      final span = xs[segment + 1] - xs[segment];
      final t = ((x - xs[segment]) / span).clamp(0.0, 1.0);
      final t2 = t * t;
      final t3 = t2 * t;
      final y = (2 * t3 - 3 * t2 + 1) * ys[segment] +
          (t3 - 2 * t2 + t) * span * slopes[segment] +
          (-2 * t3 + 3 * t2) * ys[segment + 1] +
          (t3 - t2) * span * slopes[segment + 1];
      return y.clamp(0.0, 1.0);
    });
  }

  static List<double> _monotoneSlopes(List<double> xs, List<double> ys) {
    final count = xs.length;
    final delta = List<double>.generate(
      count - 1,
      (index) => (ys[index + 1] - ys[index]) / (xs[index + 1] - xs[index]),
    );
    final slopes = List<double>.filled(count, 0);
    slopes[0] = delta[0];
    slopes[count - 1] = delta[count - 2];
    for (var index = 1; index < count - 1; index++) {
      slopes[index] = delta[index - 1] * delta[index] <= 0
          ? 0
          : (delta[index - 1] + delta[index]) / 2;
    }
    for (var index = 0; index < count - 1; index++) {
      if (delta[index] == 0) {
        slopes[index] = 0;
        slopes[index + 1] = 0;
        continue;
      }
      final a = slopes[index] / delta[index];
      final b = slopes[index + 1] / delta[index];
      final hypotenuse = math.sqrt(a * a + b * b);
      if (hypotenuse > 3) {
        final scale = 3 / hypotenuse;
        slopes[index] = scale * a * delta[index];
        slopes[index + 1] = scale * b * delta[index];
      }
    }
    return slopes;
  }

  static (double, double, double) _kelvinGain(double kelvin) {
    final warm = _kelvinRgb(kelvin);
    final neutral = _kelvinRgb(6500);
    return (warm.$1 / neutral.$1, warm.$2 / neutral.$2, warm.$3 / neutral.$3);
  }

  static (double, double, double) _kelvinRgb(double kelvin) {
    final temp = kelvin / 100;
    final red = temp <= 66
        ? 255.0
        : 329.698727446 * math.pow(temp - 60, -0.1332047592);
    final green = temp <= 66
        ? 99.4708025861 * math.log(temp) - 161.1195681661
        : 288.1221695283 * math.pow(temp - 60, -0.0755148492);
    final blue = temp >= 66
        ? 255.0
        : temp <= 19
        ? 0.0
        : 138.5177312231 * math.log(temp - 10) - 305.0447927307;
    return (
      red.clamp(0, 255) / 255,
      green.clamp(0, 255) / 255,
      blue.clamp(0, 255) / 255,
    );
  }

  static double _gaussian(math.Random random) {
    final u = math.max(random.nextDouble(), 1e-9);
    final v = random.nextDouble();
    return math.sqrt(-2 * math.log(u)) * math.cos(2 * math.pi * v);
  }

  static double _luma(double red, double green, double blue) {
    return 0.2126 * red + 0.7152 * green + 0.0722 * blue;
  }

  static double _smooth(double value) => value.clamp(0.0, 1.0);

  static double _srgbToLinear(double channel) {
    if (channel <= 0.04045) return channel / 12.92;
    return math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  static double _linearToSrgb(double channel) {
    if (channel <= 0.0031308) return 12.92 * channel;
    return 1.055 * math.pow(channel.clamp(0.0, 1.0), 1 / 2.4) - 0.055;
  }
}
