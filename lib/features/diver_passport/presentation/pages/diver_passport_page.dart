import 'package:flutter/material.dart';

import 'package:submersion/core/providers/provider.dart';
import 'package:submersion/core/theme/spacing.dart';
import 'package:submersion/features/certifications/presentation/pages/certification_edit_routes.dart';
import 'package:submersion/features/diver_passport/data/services/diver_edit_save_service.dart';
import 'package:submersion/features/diver_passport/presentation/editing/passport_card_ids.dart';
import 'package:submersion/features/diver_passport/presentation/editing/passport_edit_cards.dart';
import 'package:submersion/features/diver_passport/presentation/providers/diver_passport_providers.dart';
import 'package:submersion/features/diver_passport/presentation/widgets/passport_certification_list.dart';
import 'package:submersion/features/diver_passport/presentation/widgets/passport_header.dart';
import 'package:submersion/features/diver_passport/presentation/widgets/passport_personal_details.dart';
import 'package:submersion/features/divers/domain/entities/diver.dart';
import 'package:submersion/features/divers/presentation/providers/diver_providers.dart';
import 'package:submersion/l10n/l10n_extension.dart';
import 'package:submersion/shared/widgets/record_editing/add_strip.dart';
import 'package:submersion/shared/widgets/record_editing/edit_card.dart';
import 'package:submersion/shared/widgets/record_editing/edit_session.dart';
import 'package:submersion/shared/widgets/record_editing/record_card_frame.dart';
import 'package:submersion/shared/widgets/record_editing/record_edit_host.dart';

/// The active diver at a glance, to show when checking in at a dive center:
/// who they are and how to reach them, their experience, and their
/// certifications.
///
/// It opens locked and edits in place, as every record page does: the lock
/// starts a sitting, and one Save writes it.
class DiverPassportPage extends ConsumerWidget {
  const DiverPassportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    Widget plain(Widget body) => Scaffold(
      appBar: AppBar(title: Text(l10n.diverPassport_title)),
      body: body,
    );
    return ref
        .watch(diverPassportProvider)
        .when(
          // A dive or card written meanwhile updates the page in place, and
          // a reload that fails must not take an open sitting with it.
          skipLoadingOnReload: true,
          skipError: true,
          loading: () =>
              plain(const Center(child: CircularProgressIndicator())),
          error: (_, _) => plain(_Message(l10n.common_error_tryAgain)),
          data: (passport) => passport == null
              ? plain(_Message(l10n.diverPassport_noDiver))
              // Another active diver is another record, with its own sitting.
              : _PassportRecord(
                  key: ValueKey(passport.diver.id),
                  passport: passport,
                ),
        );
  }
}

/// One diver's passport, which edits in place.
class _PassportRecord extends ConsumerStatefulWidget {
  final DiverPassport passport;

  const _PassportRecord({super.key, required this.passport});

  @override
  ConsumerState<_PassportRecord> createState() => _PassportRecordState();
}

class _PassportRecordState extends ConsumerState<_PassportRecord>
    with RecordEditHost<_PassportRecord, Diver> {
  @override
  String get hostRecordId => widget.passport.diver.id;

  @override
  String recordIdOf(Diver record) => record.id;

  @override
  Iterable<EditCard<Diver>> get hostEditCards => passportEditCards.values;

  @override
  Diver? get storedForUnlock => widget.passport.diver;

  @override
  String editingTitle(Diver record) =>
      context.l10n.recordEdit_editingTitle(record.name);

  /// Every card is always on the page, so there is none to add.
  @override
  List<AddStripEntry> addStripEntries(Diver working) => const [];

  @override
  Future<void> saveSitting(EditSession<Diver> session) async {
    // Read before the write: the page can be gone by the time it is done.
    final service = ref.read(diverEditSaveServiceProvider);
    final result = await service.save(
      diverId: session.stored.id,
      apply: session.applyTo,
      changedCardIds: session.changedCardIds,
    );
    justSavedRecord = result?.after ?? session.working;
  }

  @override
  Future<Diver?> rereadStored(ProviderContainer container, Diver stored) =>
      container.read(diverRepositoryProvider).getDiverById(stored.id);

  @override
  void dispose() {
    disposeEditing();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // From the passport itself, so the copy just saved is shown until the
    // page has the stored one.
    followStored(
      diverPassportProvider.select((p) => p.whenData((v) => v?.diver)),
    );
    final stored = widget.passport.diver;
    final shown = shownRecord(stored);
    return editScaffold(
      record: stored,
      shown: shown,
      lockedBar: AppBar(
        title: Text(context.l10n.diverPassport_title),
        actions: [lockButton(shown)],
      ),
      content: _PassportBody(passport: widget.passport.withDiver(shown)),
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
                  RecordCardFrame<Diver>(
                    card: passportEditCards[PassportCardId.header]!,
                    child: PassportHeader(passport: passport),
                  ),
                  RecordCardFrame<Diver>(
                    card: passportEditCards[PassportCardId.personalInfo]!,
                    child: PassportPersonalDetails(diver: passport.diver),
                  ),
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
