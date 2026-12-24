import 'package:flutter/material.dart';

import 'package:submersion/core/providers/provider.dart';
import 'package:submersion/core/theme/spacing.dart';
import 'package:submersion/features/certifications/presentation/pages/certification_edit_routes.dart';
import 'package:submersion/features/diver_passport/presentation/providers/diver_passport_providers.dart';
import 'package:submersion/features/diver_passport/presentation/widgets/passport_certification_list.dart';
import 'package:submersion/features/diver_passport/presentation/widgets/passport_header.dart';
import 'package:submersion/l10n/l10n_extension.dart';

/// The active diver at a glance, to show when checking in at a dive center:
/// who they are, their experience, and their certifications.
class DiverPassportPage extends ConsumerWidget {
  const DiverPassportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.diverPassport_title)),
      body: ref
          .watch(diverPassportProvider)
          .when(
            // A dive or card written meanwhile updates the page in place.
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => _Message(l10n.common_error_tryAgain),
            data: (passport) => passport == null
                ? _Message(l10n.diverPassport_noDiver)
                : _PassportBody(passport: passport),
          ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message(this.text);

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Spacing.s24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

class _PassportBody extends StatelessWidget {
  final DiverPassport passport;

  const _PassportBody({required this.passport});

  /// The page stops widening here, so rows stay readable on a desktop.
  static const double _maxWidth = 960;

  /// From this width the two lists sit side by side.
  static const double _twoColumnWidth = 720;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cards = passport.certifications;
    final lists = [
      if (cards.levels.isNotEmpty)
        PassportCertificationList(
          title: l10n.nav_certifications,
          certifications: cards.levels,
        ),
      if (cards.specialties.isNotEmpty)
        PassportCertificationList(
          title: l10n.certifications_edit_group_specialties,
          certifications: cards.specialties,
        ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.s16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Spacing.s16,
                children: [
                  PassportHeader(passport: passport),
                  if (cards.isEmpty)
                    const _NoCertifications()
                  else if (lists.length == 2 &&
                      constraints.maxWidth >= _twoColumnWidth)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: Spacing.s16,
                      children: [
                        for (final list in lists) Expanded(child: list),
                      ],
                    )
                  else
                    ...lists,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoCertifications extends StatelessWidget {
  const _NoCertifications();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.s24),
        child: Column(
          spacing: Spacing.s16,
          children: [
            Text(
              l10n.certifications_list_empty_title,
              textAlign: TextAlign.center,
            ),
            FilledButton.icon(
              onPressed: () => openNewCertification(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.certifications_list_fab_addCertification),
            ),
          ],
        ),
      ),
    );
  }
}
