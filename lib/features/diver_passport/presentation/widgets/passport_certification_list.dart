import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:submersion/core/providers/provider.dart';
import 'package:submersion/core/theme/spacing.dart';
import 'package:submersion/core/theme/status_colors.dart';
import 'package:submersion/core/utils/unit_formatter.dart';
import 'package:submersion/features/certification_agencies/presentation/providers/certification_catalog_context.dart';
import 'package:submersion/features/certification_agencies/presentation/providers/certification_catalog_providers.dart';
import 'package:submersion/features/certification_agencies/presentation/widgets/agency_logo_tile.dart';
import 'package:submersion/features/certifications/domain/entities/certification.dart';
import 'package:submersion/features/certifications/presentation/certification_title_l10n.dart';
import 'package:submersion/features/certifications/presentation/pages/certification_edit_routes.dart';
import 'package:submersion/l10n/l10n_extension.dart';

/// A titled card listing [certifications], each opening its own page, where
/// it is edited, and a button that adds one.
class PassportCertificationList extends StatelessWidget {
  final String title;
  final List<Certification> certifications;

  const PassportCertificationList({
    super.key,
    required this.title,
    required this.certifications,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.s16,
              Spacing.s16,
              Spacing.s8,
              Spacing.s4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip:
                      context.l10n.certifications_list_fab_addCertification,
                  onPressed: () => openNewCertification(context),
                ),
              ],
            ),
          ),
          for (final c in certifications) _CertificationRow(certification: c),
          const SizedBox(height: Spacing.s8),
        ],
      ),
    );
  }
}

class _CertificationRow extends ConsumerWidget {
  final Certification certification;

  const _CertificationRow({required this.certification});

  static const double _logoSize = 40;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(certificationCatalogSyncProvider);
    final units = ref.watch(unitFormatterProvider);
    final l10n = context.l10n;
    final number = certification.cardNumber?.trim() ?? '';
    final details = [
      if (number.isNotEmpty) l10n.diverPassport_cardNumber(number),
      if (certification.issueDate case final issued?) units.formatDate(issued),
    ];
    return ListTile(
      onTap: () => context.push('/certifications/${certification.id}'),
      leading: AgencyLogoTile(
        agency: context.certificationCatalog.agency(certification.agency),
        width: _logoSize,
        height: _logoSize,
        radius: Radii.r8,
        badgeFontSize: 11,
      ),
      title: Text(
        certificationTitleL10n(certification, l10n, catalog: catalog),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            certificationCredentialsLineL10n(
              certification,
              l10n,
              catalog: catalog,
            ),
          ),
          if (details.isNotEmpty) Text(details.join(' · ')),
          if (certification.isExpired) const _ExpiredLabel(),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class _ExpiredLabel extends StatelessWidget {
  const _ExpiredLabel();

  @override
  Widget build(BuildContext context) {
    final color = StatusColors.of(context).alert.accent;
    return Row(
      children: [
        Icon(Icons.event_busy, size: Spacing.s16, color: color),
        const SizedBox(width: Spacing.s4),
        Flexible(
          child: Text(
            context.l10n.certifications_list_tile_expired,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
