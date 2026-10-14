import 'package:flutter/material.dart';
import 'package:book_n_go/core/theme/appearance_controller.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';

class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppearanceController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Apariencia', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Horario sigue este teléfono: claro de 7:00 a 19:00 y oscuro el resto.',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 10),
            for (final option in AppearanceChoice.values) ...[
              _AppearanceTile(
                label: switch (option) {
                  AppearanceChoice.light => 'Claro',
                  AppearanceChoice.dark => 'Oscuro',
                  AppearanceChoice.auto => 'Horario',
                },
                icon: switch (option) {
                  AppearanceChoice.light => Icons.light_mode_outlined,
                  AppearanceChoice.dark => Icons.dark_mode_outlined,
                  AppearanceChoice.auto => Icons.schedule,
                },
                selected: controller.choice == option,
                onTap: () => controller.setChoice(option),
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _AppearanceTile extends StatelessWidget {
  const _AppearanceTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.16)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.surfaceVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? AppColors.heading : AppColors.textSecondary),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: AppTextStyles.titleMedium)),
              if (selected) Icon(Icons.check_rounded, color: AppColors.heading),
            ],
          ),
        ),
      ),
    );
  }
}
