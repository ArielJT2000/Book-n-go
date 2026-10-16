import 'package:flutter/material.dart';
import 'package:book_n_go/core/theme/app_colors.dart';

class CatalogCategory {
  const CatalogCategory({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData icon;
  final Color color;
}

abstract final class CatalogCategories {
  static const all = <CatalogCategory>[
    CatalogCategory(
      name: 'Honduras',
      icon: Icons.map_outlined,
      color: AppColors.primary,
    ),
    CatalogCategory(
      name: 'Playa',
      icon: Icons.beach_access_rounded,
      color: AppColors.primaryDark,
    ),
    CatalogCategory(
      name: 'Ciudad',
      icon: Icons.location_city_rounded,
      color: AppColors.secondary,
    ),
    CatalogCategory(
      name: 'Combinados',
      icon: Icons.connecting_airports_rounded,
      color: Color(0xFF6B3DFF),
    ),
  ];

  static CatalogCategory? byName(String name) {
    for (final category in all) {
      if (category.name == name) return category;
    }
    return null;
  }
}
