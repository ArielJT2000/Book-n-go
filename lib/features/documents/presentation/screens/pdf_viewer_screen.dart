import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';

class PdfViewerScreen extends StatelessWidget {
  const PdfViewerScreen({super.key, required this.document});

  final TravelDocument document;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: document.name,
      body: PdfViewer.asset(
        document.assetPath,
        params: PdfViewerParams(
          backgroundColor: AppColors.background,
          loadingBannerBuilder: (context, bytesDownloaded, totalBytes) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          },
          errorBannerBuilder: (context, error, stackTrace, documentRef) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.picture_as_pdf_outlined,
                      size: 48,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No se pudo abrir el PDF',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
