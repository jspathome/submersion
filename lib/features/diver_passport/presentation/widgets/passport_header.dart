import 'package:flutter/material.dart';

import 'package:submersion/core/theme/spacing.dart';
import 'package:submersion/features/diver_passport/presentation/providers/diver_passport_providers.dart';
import 'package:submersion/l10n/l10n_extension.dart';
import 'package:submersion/shared/widgets/profile_photo/profile_avatar.dart';

/// The top of the passport: the diver's photo, name and totals.
class PassportHeader extends StatelessWidget {
  final DiverPassport passport;

  const PassportHeader({super.key, required this.passport});

  static const double _photoRadius = 48;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final diver = passport.diver;
    final totals = passport.totals;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.s16),
        child: Column(
          children: [
            ProfileAvatar(
              photo: diver.photo,
              initials: diver.initials,
              radius: _photoRadius,
              textStyle: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: Spacing.s12),
            Text(
              diver.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: Spacing.s16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Stat(
                  label: l10n.insights_summary_totalDives,
                  value: '${totals.combinedDives}',
                  detail: totals.hasPriorDives
                      ? l10n.insights_priorBreakdown(
                          '${totals.loggedDives}',
                          '${totals.priorDives}',
                        )
                      : null,
                ),
                _Stat(
                  label: l10n.insights_focus_metric_bottomTime,
                  value: totals.combinedTimeFormatted,
                  detail: totals.hasPriorTime
                      ? l10n.insights_priorBreakdown(
                          totals.loggedTimeFormatted,
                          totals.priorTimeFormatted,
                        )
                      : null,
                ),
                _Stat(
                  label: l10n.insights_summary_sitesVisited,
                  value: '${passport.siteCount}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One total. The value shrinks rather than wraps, so "12345h 40m" stays on
/// one line at phone width.
class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final String? detail;

  const _Stat({required this.label, required this.value, this.detail});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Expanded(
      child: MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.s4),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: theme.textTheme.titleLarge),
              ),
              Text(label, textAlign: TextAlign.center, style: muted),
              if (detail case final detail?)
                Text(detail, textAlign: TextAlign.center, style: muted),
            ],
          ),
        ),
      ),
    );
  }
}
