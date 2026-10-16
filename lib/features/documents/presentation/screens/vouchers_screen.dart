import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/router/app_router.dart';
import 'package:book_n_go/core/session/app_session.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/core/widgets/empty_state.dart';
import 'package:book_n_go/features/documents/presentation/screens/cloud_pdf_screen.dart';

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

    return const _VoucherList();
  }
}

class _VoucherList extends StatefulWidget {
  const _VoucherList();

  @override
  State<_VoucherList> createState() => _VoucherListState();
}

class _VoucherListState extends State<_VoucherList> {
  List<Reference> _cloudFiles = const [];
  Map<String, int> _sizes = const {};
  bool _loading = true;
  String? _cloudError;

  @override
  void initState() {
    super.initState();
    _loadCloud();
  }

  Future<void> _loadCloud() async {
    setState(() {
      _loading = true;
      _cloudError = null;
    });
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _cloudError = 'Entra con tu cuenta para ver tus boucher.';
        });
        return;
      }
      final result = await FirebaseStorage.instance.ref('users/$uid/itineraries').listAll();
      final files = result.items
          .where((item) => item.name.toLowerCase().endsWith('.pdf'))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      final sizes = <String, int>{};
      await Future.wait(files.map((file) async {
        final meta = await file.getMetadata();
        sizes[file.fullPath] = meta.size ?? 0;
      }));
      if (!mounted) return;
      setState(() {
        _cloudFiles = files;
        _sizes = sizes;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _cloudError = 'No se pudo leer la carpeta de la nube.';
      });
    }
  }

  List<(String, List<Reference>)> _groupsByPerson() {
    final groups = <String, List<Reference>>{};
    for (final file in _cloudFiles) {
      final person = _personName(file.name);
      groups.putIfAbsent(person, () => []).add(file);
    }
    final names = groups.keys.toList()..sort();
    return [for (final name in names) (name, groups[name]!)];
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return AppScaffold(
      title: AppStrings.vouchers,
      body: RefreshIndicator(
        onRefresh: _loadCloud,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Solo los boucher de esta cuenta.',
              style: AppTextStyles.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Cada cuenta tiene un código. La agencia sube el PDF en la carpeta de ese código. Otra persona no puede abrirlo.',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 12),
            Text('Código de esta cuenta', style: AppTextStyles.bodySmall),
            const SizedBox(height: 4),
            SelectableText(uid, style: AppTextStyles.titleMedium),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
              )
            else if (_cloudError != null)
              Text(_cloudError!, style: AppTextStyles.bodyMedium)
            else if (_cloudFiles.isEmpty)
              Text(
                'Todavía no hay un PDF en tu carpeta.',
                style: AppTextStyles.bodyMedium,
              )
            else
              for (final group in _groupsByPerson()) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 4),
                  child: Text(group.$1, style: AppTextStyles.titleLarge),
                ),
                for (final file in group.$2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => CloudPdfScreen(
                              storagePath: file.fullPath,
                              title: group.$1,
                            ),
                          ),
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.cloud_done_outlined, color: AppColors.primary),
                        ),
                        title: Text(group.$1, style: AppTextStyles.titleMedium),
                        subtitle: Text(
                          'PDF · ${((_sizes[file.fullPath] ?? 0) / 1024).ceil()} KB',
                          style: AppTextStyles.bodySmall,
                        ),
                        trailing: Icon(Icons.chevron_right, color: AppColors.textHint),
                      ),
                    ),
                  ),
              ],
          ],
        ),
      ),
    );
  }
}

String _personName(String fileName) {
  final words = _voucherTitle(fileName).split(' ');
  return words
      .map((word) {
        if (word.isEmpty) return word;
        return '${word[0].toUpperCase()}${word.substring(1)}';
      })
      .join(' ');
}

String _voucherTitle(String fileName) {
  var name = fileName;
  final dot = name.lastIndexOf('.');
  if (dot > 0) name = name.substring(0, dot);
  name = name.replaceAll(
    RegExp(r'travefly|travefy|travel[\s_-]*fly', caseSensitive: false),
    '',
  );
  name = name.replaceAll(RegExp(r'[_\-]+'), ' ');
  name = name.replaceAll(RegExp(r'\bpaquete\b', caseSensitive: false), '');
  name = name.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (name.isEmpty) return 'Boucher';
  return name;
}
