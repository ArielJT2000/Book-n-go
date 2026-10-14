import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/router/app_router.dart';
import 'package:book_n_go/core/session/app_session.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/core/widgets/empty_state.dart';
import 'package:book_n_go/features/documents/presentation/widgets/document_tile.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';

/// Boucher propios de Book N Go, guardados en la app para abrirlos sin internet.
class VouchersScreen extends StatelessWidget {
  const VouchersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (AppSession.isGuest) {
      return AppScaffold(
        title: AppStrings.vouchers,
        body: EmptyState(
          icon: Icons.confirmation_number_outlined,
          title: 'Entra para ver tus boucher',
          subtitle:
              'El catálogo está abierto sin registro. '
              'Los boucher de tus compras quedan en tu cuenta, dentro del teléfono.',
          actionLabel: AppStrings.signIn,
          onAction: () => context.go(AppRoutes.login),
        ),
      );
    }

    final documents = MockData.documents;

    return AppScaffold(
      title: AppStrings.vouchers,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Tus archivos de viaje, guardados en el teléfono.',
            style: AppTextStyles.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Son PDF livianos y se abren con o sin internet. '
            'Cuando la agencia entregue tus boucher de Book N Go, '
            'quedan en esta lista. Solo ves los de tu cuenta.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 16),
          ...documents.map(
            (doc) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DocumentTile(
                    document: doc,
                    onTap: () => context.push('/documents/${doc.tripId}/pdf/${doc.id}'),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 12, top: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.offline_pin_outlined,
                          size: 14,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Disponible sin internet',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
