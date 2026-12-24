import 'package:submersion/core/providers/provider.dart';
import 'package:submersion/features/certification_agencies/presentation/providers/certification_catalog_providers.dart';
import 'package:submersion/features/certifications/presentation/providers/certification_providers.dart';
import 'package:submersion/features/dive_log/presentation/providers/dive_providers.dart';
import 'package:submersion/features/diver_passport/domain/passport_certifications.dart';
import 'package:submersion/features/divers/domain/entities/diver.dart';
import 'package:submersion/features/divers/presentation/providers/diver_providers.dart';
import 'package:submersion/features/insights/domain/career_totals.dart';
import 'package:submersion/features/insights/presentation/providers/career_totals_provider.dart';

/// Everything the diver passport shows for one diver.
class DiverPassport {
  final Diver diver;

  /// Logged dives plus those from before Submersion, as elsewhere in the app.
  final CareerTotals totals;

  /// Distinct sites in the logbook. Earlier dives name no site.
  final int siteCount;
  final PassportCertifications certifications;

  const DiverPassport({
    required this.diver,
    required this.totals,
    required this.siteCount,
    required this.certifications,
  });
}

/// The active diver's passport, or null when there is no diver profile.
final diverPassportProvider = FutureProvider.autoDispose<DiverPassport?>((
  ref,
) async {
  // Every watch comes before the first await, so the reads run in parallel.
  final catalog = ref.watch(certificationCatalogSyncProvider);
  final results = await (
    ref.watch(currentDiverProvider.future),
    ref.watch(careerTotalsProvider.future),
    ref.watch(diveStatisticsProvider.future),
    ref.watch(certificationMetadataProvider.future),
  ).wait;
  final (diver, totals, statistics, certifications) = results;
  if (diver == null) return null;
  return DiverPassport(
    diver: diver,
    totals: totals,
    siteCount: statistics.totalSites,
    certifications: PassportCertifications.from(
      certifications,
      catalog: catalog,
    ),
  );
});
