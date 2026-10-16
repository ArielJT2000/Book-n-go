import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/features/catalog/catalog_categories.dart';
import 'package:book_n_go/features/catalog/presentation/widgets/package_card.dart';
import 'package:book_n_go/features/home/presentation/widgets/category_chip.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';
import 'package:book_n_go/shared/models/travel_package.dart';

/// Catálogo por categoría, ordenado por precio. Sin categoría muestra todos.
class CategoryPackagesScreen extends StatefulWidget {
  const CategoryPackagesScreen({super.key, this.category});

  final String? category;

  @override
  State<CategoryPackagesScreen> createState() => _CategoryPackagesScreenState();
}

class _CategoryPackagesScreenState extends State<CategoryPackagesScreen> {
  late String? _category;
  bool _ascending = true;

  @override
  void initState() {
    super.initState();
    _category = widget.category;
  }

  List<TravelPackage> get _source {
    if (_category == null) return MockData.packages;
    return MockData.packages.where((pkg) => pkg.category == _category).toList();
  }

  bool get _canSortByPrice {
    final packages = _source;
    if (packages.length < 2) return false;
    final currency = packages.first.currency;
    return packages.every((package) => package.currency == currency);
  }

  List<TravelPackage> get _packages {
    if (!_canSortByPrice) return _source;
    return MockData.sortedByPrice(_source, ascending: _ascending);
  }

  @override
  Widget build(BuildContext context) {
    final packages = _packages;
    final title = _category ?? AppStrings.featuredPackages;

    return AppScaffold(
      title: title,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: CategoryChip(
                    label: 'Todos',
                    icon: Icons.grid_view_rounded,
                    isSelected: _category == null,
                    onTap: () => setState(() => _category = null),
                  ),
                ),
                for (final category in CatalogCategories.all)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: CategoryChip(
                      label: category.name,
                      icon: category.icon,
                      color: category.color,
                      isSelected: _category == category.name,
                      onTap: () => setState(() => _category = category.name),
                    ),
                  ),
              ],
            ),
          ),
          if (_canSortByPrice)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => setState(() => _ascending = !_ascending),
                  icon: Icon(
                    _ascending ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 18,
                  ),
                  label: Text(_ascending ? 'Menor precio' : 'Mayor precio'),
                ),
              ),
            ),
          Expanded(
            child: packages.isEmpty
                ? Center(
                    child: Text(
                      'No hay paquetes en esta categoría',
                      style: AppTextStyles.bodyLarge,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: packages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final package = packages[index];
                      return PackageCard(
                        package: package,
                        onTap: () => context.push('/packages/${package.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
