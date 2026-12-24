import 'package:flutter/material.dart';

import 'package:submersion/core/presentation/widgets/ocean_background.dart';
import 'package:submersion/core/providers/provider.dart';
import 'package:submersion/core/theme/spacing.dart';
import 'package:submersion/core/utils/unit_formatter.dart';
import 'package:submersion/features/dashboard/presentation/widgets/hero_stats_row.dart';
import 'package:submersion/features/diver_passport/presentation/editing/passport_card_ids.dart';
import 'package:submersion/features/diver_passport/presentation/providers/diver_passport_providers.dart';
import 'package:submersion/features/divers/domain/entities/diver.dart';
import 'package:submersion/features/equipment/domain/services/equipment_usage_builder.dart';
import 'package:submersion/features/equipment/presentation/widgets/exposure_usage_section.dart';
import 'package:submersion/l10n/l10n_extension.dart';
import 'package:submersion/shared/widgets/profile_photo/profile_avatar.dart';
import 'package:submersion/shared/widgets/record_editing/record_card_pencil.dart';

/// The top of the passport, in the look of Home's welcome banner: the
/// diver's photo, name and last dive, with the totals beside them, or below
/// them on a phone.
class PassportHeader extends StatelessWidget {
  final DiverPassport passport;

  const PassportHeader({super.key, required this.passport});

  /// From this width the totals sit beside the name.
  static const double _oneRowWidth = 640;

  @override
  Widget build(BuildContext context) {
    final identity = _Identity(passport: passport);
    final totals = _Totals(passport: passport);
    return OceanBackground(
      borderRadius: BorderRadius.circular(Radii.r20),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.s16),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth >= _oneRowWidth
              ? Row(
                  spacing: Spacing.s24,
                  children: [
                    Expanded(child: identity),
                    Expanded(child: totals),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Spacing.s16,
                  children: [identity, totals],
                ),
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  final DiverPassport passport;

  const _Identity({required this.passport});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final diver = passport.diver;
    return Row(
      spacing: Spacing.s12,
      children: [
        _Photo(diver: diver),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.s4,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      diver.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  RecordCardPencil(
                    cardTitle: PassportCardId.header.localizedDisplayName(
                      context.l10n,
                    ),
                  ),
                ],
              ),
              if (passport.lastDive case final lastDive?)
                _LastDive(date: lastDive, today: passport.today),
            ],
          ),
        ),
      ],
    );
  }
}

/// The photo, larger than Home's: a dive center compares it with the diver.
class _Photo extends StatelessWidget {
  final Diver diver;

  const _Photo({required this.diver});

  static const double _radius = 36;

  @override
  Widget build(BuildContext context) => ProfileAvatar(
    photo: diver.photo,
    initials: diver.initials,
    radius: _radius,
    backgroundColor: Colors.white.withValues(alpha: 0.18),
    foregroundColor: Colors.white,
    ringColor: Colors.white.withValues(alpha: 0.7),
    textStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ),
  );
}

class _Totals extends StatelessWidget {
  final DiverPassport passport;

  const _Totals({required this.passport});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final totals = passport.totals;
    final breakdown = [
      if (totals.hasPriorDives)
        l10n.insights_priorBreakdown(
          '${totals.loggedDives}',
          '${totals.priorDives}',
        ),
      if (totals.hasPriorTime)
        l10n.insights_priorBreakdown(
          totals.loggedTimeFormatted,
          totals.priorTimeFormatted,
        ),
    ];
    return Column(
      spacing: Spacing.s4,
      children: [
        HeroStatsRow(
          items: [
            ('${totals.combinedDives}', l10n.dashboard_hero_statDives),
            (
              totals.combinedTimeFormatted,
              l10n.insights_focus_metric_bottomTime,
            ),
            ('${passport.siteCount}', l10n.dashboard_hero_statSites),
          ],
        ),
        for (final line in breakdown)
          Text(line, textAlign: TextAlign.center, style: _quiet(context)),
      ],
    );
  }
}

TextStyle? _quiet(BuildContext context) => Theme.of(
  context,
).textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9));

/// The newest logged dive: its date, and how long ago that is.
class _LastDive extends ConsumerWidget {
  final DateTime date;
  final DateTime today;

  const _LastDive({required this.date, required this.today});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitFormatterProvider);
    final ago = lastDivedText(l10n, lastDivedAgo(lastDive: date, today: today));
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.dashboard_key_lastDive, style: _quiet(context)),
          Text(
            '${units.formatDate(date)} · $ago',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
