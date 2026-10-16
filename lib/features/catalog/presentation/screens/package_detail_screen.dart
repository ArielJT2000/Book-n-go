import 'package:flutter/material.dart';
import 'package:book_n_go/core/constants/agency_info.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/utils/external_links.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/features/catalog/presentation/widgets/package_photo.dart';
import 'package:book_n_go/shared/models/travel_package.dart';

class PackageDetailScreen extends StatelessWidget {
  const PackageDetailScreen({super.key, required this.package});

  final TravelPackage package;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: package.category,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child:                   PackagePhoto(
                    source: package.imageUrl,
                    height: 360,
                  ),
                ),
                const SizedBox(height: 16),
                Text(package.title, style: AppTextStyles.headlineLarge),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        package.destination,
                        style: AppTextStyles.bodyMedium,
                      ),
                    ),
                    if (package.rating != null) ...[
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        package.rating!.toStringAsFixed(1),
                        style: AppTextStyles.titleMedium,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '${AppStrings.from} ${package.priceLabel}',
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                    if (package.scheduleLabel != null) ...[
                      const Spacer(),
                      Flexible(
                        child: Text(
                          package.scheduleLabel!,
                          style: AppTextStyles.bodyMedium,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ],
                ),
                if (package.description != null) ...[
                  const SizedBox(height: 16),
                  Text(package.description!, style: AppTextStyles.bodyLarge),
                ],
                if (package.note != null) ...[
                  const SizedBox(height: 16),
                  Text(package.note!, style: AppTextStyles.bodyMedium),
                ],
                if (package.highlights.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: package.highlights
                        .map(
                          (item) => Chip(
                            label: Text(item),
                            labelStyle: AppTextStyles.labelSmall,
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  'El asesor da seguimiento a la compra por WhatsApp. '
                  'No hace falta registrarse para ver el catálogo.',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () => ExternalLinks.advisor(
                    context,
                    message:
                        'Hola, quiero información y seguimiento de compra del paquete '
                        '"${package.title}" (${package.destination}), '
                        'desde ${package.priceLabel} por persona. '
                        'Las fechas las vemos contigo.',
                  ),
                  icon: const Icon(Icons.chat_rounded),
                  label: Text(
                    'Asesor ${AgencyInfo.advisorWhatsAppLabel}',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
