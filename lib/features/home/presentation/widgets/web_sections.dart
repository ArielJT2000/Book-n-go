import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:book_n_go/core/constants/app_assets.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/brand_logos.dart';

/// Fondo con el pin de la marca, repetido.
class PinPattern extends StatelessWidget {
  const PinPattern({super.key, required this.color, this.opacity = 0.22});

  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const iconW = 36.0;
        const iconH = 48.0;
        const stepX = 52.0;
        const stepY = 58.0;
        final tint = color.withValues(alpha: opacity);
        final rows = (constraints.maxHeight / stepY).ceil() + 1;
        final cols = (constraints.maxWidth / stepX).ceil() + 2;

        return ClipRect(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (var row = 0; row < rows; row++)
                for (var col = 0; col < cols; col++)
                  Positioned(
                    left: col * stepX + (row.isOdd ? stepX / 2 : 0) - stepX / 2,
                    top: row * stepY - 8,
                    child: Image.asset(
                      AppAssets.pin,
                      width: iconW,
                      height: iconH,
                      fit: BoxFit.contain,
                      color: tint,
                      colorBlendMode: BlendMode.srcIn,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

/// Cielo del encabezado. También cubre el rebote al estirar la pantalla.
const dreamSkyTop = Color(0xFFD7E9F8);

class DreamHero extends StatelessWidget {
  const DreamHero({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.viewPaddingOf(context).top;
    final safeTop = top < 54 ? 62.0 : top;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [dreamSkyTop, Color(0xFFF4E4D4), Color(0xFFF6D3B0)],
          ),
        ),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _SkyCloudsPainter()),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, safeTop + 28, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    AppAssets.wordmark,
                    height: 56,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You dream,',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.signature.copyWith(
                      fontSize: 46,
                      height: 1,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'we plan',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 52,
                      height: 0.9,
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.4,
                      shadows: const [
                        Shadow(
                          color: Color(0x33000000),
                          blurRadius: 16,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Material(
                    color: Colors.white.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: onExplore,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Ver destinos',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nubes suaves, como el cielo visto desde la ventanilla.
class _SkyCloudsPainter extends CustomPainter {
  const _SkyCloudsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void puff(Offset center, double rx, double ry, Color color, double blur) {
      canvas.drawOval(
        Rect.fromCenter(center: center, width: rx * 2, height: ry * 2),
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }

    void cloud(Offset origin, double scale, double alpha) {
      final light = Colors.white.withValues(alpha: alpha);
      final shade = const Color(0xFFD5E6F4).withValues(alpha: alpha * 0.72);
      puff(origin + Offset(0, 8 * scale), 78 * scale, 26 * scale, shade, 18);
      puff(
        origin + Offset(-40 * scale, 4 * scale),
        48 * scale,
        22 * scale,
        light,
        14,
      );
      puff(origin + Offset(36 * scale, 0), 54 * scale, 24 * scale, light, 14);
      puff(
        origin + Offset(-4 * scale, -16 * scale),
        36 * scale,
        20 * scale,
        light,
        12,
      );
      puff(
        origin + Offset(22 * scale, -10 * scale),
        28 * scale,
        16 * scale,
        light,
        10,
      );
    }

    cloud(Offset(w * 0.08, h * 0.9), 1.25, 0.72);
    cloud(Offset(w * 0.55, h * 0.98), 1.45, 0.66);
    cloud(Offset(w * 1.02, h * 0.82), 1.05, 0.55);
    cloud(Offset(-w * 0.12, h * 0.48), 0.85, 0.4);
    cloud(Offset(w * 0.98, h * 0.34), 0.72, 0.34);
    cloud(Offset(w * 0.22, h * 0.16), 0.5, 0.22);
    cloud(Offset(w * 0.78, h * 0.1), 0.42, 0.18);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TailorMadeBanner extends StatelessWidget {
  const TailorMadeBanner({
    super.key,
    required this.onDesign,
    required this.onWhatsApp,
  });

  final VoidCallback onDesign;
  final VoidCallback onWhatsApp;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: AppColors.primary,
        child: Stack(
          children: [
            const Positioned.fill(
              child: PinPattern(color: Colors.white, opacity: 0.05),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.mint,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'DISPONIBLE AHORA',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Tailor-made journeys',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.signature.copyWith(
                      fontSize: 34,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      style: AppTextStyles.displayMedium.copyWith(
                        color: Colors.white,
                        fontSize: 30,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                      ),
                      children: const [
                        TextSpan(text: "It's bad manners to keep a vacation "),
                        TextSpan(
                          text: 'waiting.',
                          style: TextStyle(color: AppColors.mint),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Comienza hoy. El mundo no espera — y tú tampoco deberías',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.lavender,
                          foregroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          textStyle: AppTextStyles.titleMedium,
                        ),
                        onPressed: onDesign,
                        icon: const Icon(Icons.flight, size: 18),
                        label: const Text('Diseña tu viaje'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onPressed: onWhatsApp,
                        icon: BrandLogos.whatsApp(size: 16),
                        label: const Text('WhatsApp'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AgentInviteBanner extends StatelessWidget {
  const AgentInviteBanner({super.key, required this.onApply});

  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: AppColors.surface,
        child: Stack(
          children: [
            const Positioned.fill(
              child: PinPattern(color: AppColors.primary, opacity: 0.025),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¿Eres agente de viajes?',
                    style: AppTextStyles.headlineLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Buscamos apasionados de los viajes que deseen elevar sus estándares. '
                    'Únete a la red de agentes de Book n Go y accede a una plataforma global '
                    'de viajes, propuestas branded y respaldo de marca reconocida en el sector Luxury y MICE.',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                    ),
                    onPressed: onApply,
                    child: const Text('Aplicar ahora  ↗'),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Image.asset(
                      AppAssets.agentTraveler,
                      height: 210,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
