import 'package:flutter/material.dart';
import 'package:book_n_go/core/constants/agency_info.dart';
import 'package:book_n_go/core/constants/app_assets.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/utils/external_links.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/core/widgets/brand_logos.dart';
import 'package:book_n_go/core/widgets/minimal_icons.dart';

/// Pantalla solo de datos de la empresa: contacto y redes.
class AgencyScreen extends StatelessWidget {
  const AgencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const _CompanyHeader(),
          const SizedBox(height: 28),
          const _SectionTitle('Contacto'),
          const SizedBox(height: 10),
          _ContactTile(
            icon: const MinimalIcon(MinimalIconKind.phone),
            label: 'Habla con un experto',
            value: AgencyInfo.expertPhoneLabel,
            onTap: () => ExternalLinks.expertPhone(context),
          ),
          _ContactTile(
            icon: const MinimalIcon(MinimalIconKind.mail),
            label: 'Correo',
            value: AgencyInfo.email,
            onTap: () => ExternalLinks.email(context),
          ),
          _ContactTile(
            icon: BrandLogos.whatsApp(),
            label: 'WhatsApp',
            value: AgencyInfo.agencyWhatsAppLabel,
            onTap: () => ExternalLinks.agencyWhatsApp(context),
          ),
          _ContactTile(
            icon: BrandLogos.whatsApp(),
            label: 'Asesor de compras',
            value: AgencyInfo.advisorWhatsAppLabel,
            onTap: () => ExternalLinks.advisor(context),
          ),
          const SizedBox(height: 22),
          const _SectionTitle('Redes sociales'),
          const SizedBox(height: 10),
          _ContactTile(
            icon: BrandLogos.instagram(),
            label: 'Instagram',
            value: '@bookngohn',
            onTap: () => ExternalLinks.instagram(context),
          ),
          _ContactTile(
            icon: BrandLogos.facebook(),
            label: 'Facebook',
            value: AgencyInfo.pageName,
            onTap: () => ExternalLinks.facebook(context),
          ),
          const SizedBox(height: 22),
          const _SectionTitle('Dónde estamos'),
          const SizedBox(height: 10),
          _ContactTile(
            icon: const MinimalIcon(MinimalIconKind.pin),
            label: 'Dirección',
            value: AgencyInfo.address,
            onTap: () => ExternalLinks.map(context),
          ),
          const _ContactTile(
            icon: MinimalIcon(MinimalIconKind.clock),
            label: 'Horario',
            value: AgencyInfo.hours,
          ),
        ],
      ),
    );
  }
}

class _CompanyHeader extends StatelessWidget {
  const _CompanyHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          AppAssets.wordmark,
          height: 72,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 16),
        Text(
          AgencyInfo.headline,
          style: AppTextStyles.displayMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          AgencyInfo.slogan,
          style: AppTextStyles.signatureSubtitle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          AgencyInfo.description,
          style: AppTextStyles.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        const _StatsRow(),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _Stat(value: '12K', label: 'Viajeros')),
        Expanded(child: _Stat(value: '98%', label: 'Satisfacción')),
        Expanded(child: _Stat(value: '15', label: 'Años')),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.headlineMedium),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTextStyles.headlineMedium);
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final Widget icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: SizedBox(width: 28, height: 28, child: Center(child: icon)),
        title: Text(label, style: AppTextStyles.labelSmall),
        subtitle: Text(value, style: AppTextStyles.titleMedium),
        trailing: onTap == null
            ? null
            : Icon(
                Icons.arrow_outward,
                color: AppColors.textHint,
                size: 16,
              ),
      ),
    );
  }
}
