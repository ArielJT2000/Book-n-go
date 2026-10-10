import 'package:flutter/material.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/features/catalog/presentation/widgets/package_card.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';
import 'package:book_n_go/shared/models/travel_package.dart';

/// Lista de paquetes por categoría, o todos los destacados si [category] es null.
class CategoryPackagesScreen extends StatelessWidget {
  const CategoryPackagesScreen({super.key, this.category});

  /// Si es null, muestra todos los paquetes destacados (sin filtro).
  final String? category;

  @override
  Widget build(BuildContext context) {
    final List<TravelPackage> packages = category == null
        ? MockData.packages
        : MockData.packagesForCategory(category!);

    final title = category ?? AppStrings.featuredPackages;

    return AppScaffold(
      title: title,
      body: packages.isEmpty
          ? Center(
              child: Text(
                category == null
                    ? 'No hay paquetes destacados'
                    : 'No hay paquetes en esta categoría',
                style: AppTextStyles.bodyLarge,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: packages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return PackageCard(package: packages[index]);
              },
            ),
    );
  }
}
