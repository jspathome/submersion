import 'package:flutter/material.dart';

import 'package:submersion/core/theme/spacing.dart';
import 'package:submersion/features/divers/domain/entities/diver.dart';
import 'package:submersion/l10n/l10n_extension.dart';
import 'package:submersion/shared/widgets/record_editing/record_card_header.dart';

/// How to reach the diver: the contact details from their profile. A detail
/// left empty is not listed.
///
/// Sex and birth year are left out on purpose: the profile asks for them
/// only to estimate body composition, and this page is shown to others.
class PassportPersonalDetails extends StatelessWidget {
  final Diver diver;

  const PassportPersonalDetails({super.key, required this.diver});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = [
      (Icons.email_outlined, l10n.divers_edit_emailLabel, diver.email),
      (Icons.phone_outlined, l10n.divers_edit_phoneLabel, diver.phone),
      (Icons.alternate_email, l10n.buddyShare_social, diver.socialHandle),
    ].where((d) => (d.$3 ?? '').trim().isNotEmpty);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RecordCardHeader(title: l10n.settings_profileHub_personalInfo),
            const SizedBox(height: Spacing.s8),
            if (details.isEmpty) Text(l10n.common_placeholder_notSet),
            for (final (icon, label, value) in details)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(icon),
                title: Text(value!.trim()),
                subtitle: Text(label),
              ),
          ],
        ),
      ),
    );
  }
}
