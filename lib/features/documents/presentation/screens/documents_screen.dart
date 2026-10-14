import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/core/widgets/empty_state.dart';
import 'package:book_n_go/features/documents/presentation/widgets/document_tile.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final documents = MockData.documentsForTrip(tripId);
    final trip = MockData.tripById(tripId);

    return AppScaffold(
      title: AppStrings.travelDocuments,
      body: documents.isEmpty
          ? const EmptyState(
              icon: Icons.folder_open_outlined,
              title: AppStrings.noDocuments,
              subtitle: AppStrings.noDocumentsSubtitle,
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (trip != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      trip.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text(
                    'PDFs livianos de Book N Go, guardados en el teléfono. Se abren sin internet.',
                  ),
                ),
                ...documents.map(
                  (doc) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: DocumentTile(
                      document: doc,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Abriendo ${doc.name}...'),
                            duration: const Duration(milliseconds: 900),
                          ),
                        );
                        context.push('/documents/$tripId/pdf/${doc.id}');
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
