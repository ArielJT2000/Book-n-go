import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';

class DocumentTile extends StatelessWidget {
  const DocumentTile({
    super.key,
    required this.document,
    this.onTap,
  });

  final TravelDocument document;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM yyyy', 'es');

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.picture_as_pdf,
            color: AppColors.error,
          ),
        ),
        title: Text(document.name, style: AppTextStyles.titleMedium),
        subtitle: Text(
          '${document.type} · ${document.sizeKb} KB · ${dateFormat.format(document.uploadedAt)}',
          style: AppTextStyles.bodySmall,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.download_outlined),
          onPressed: onTap,
        ),
      ),
    );
  }
}
