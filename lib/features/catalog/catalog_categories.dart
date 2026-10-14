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
      name: 'Safari',
      icon: Icons.pets_rounded,
      color: AppColors.secondary,
    ),
    CatalogCategory(
      name: 'Conciertos',
      icon: Icons.music_note_rounded,
      color: AppColors.secondary,
    ),
    CatalogCategory(
      name: 'Playa',
      icon: Icons.beach_access_rounded,
      color: AppColors.primaryDark,
    ),
    CatalogCategory(
      name: 'Aventura',
      icon: Icons.terrain_rounded,
      color: Color(0xFF6B3DFF),
    ),
    CatalogCategory(
      name: 'Cultura',
      icon: Icons.museum_rounded,
      color: Color(0xFF9B5CFF),
    ),
    CatalogCategory(
      name: 'Cruceros',
      icon: Icons.directions_boat_rounded,
      color: Color(0xFF3949AB),
    ),
  ];

  static CatalogCategory? byName(String name) {
    for (final category in all) {
      if (category.name == name) return category;
    }
    return null;
  }
}
