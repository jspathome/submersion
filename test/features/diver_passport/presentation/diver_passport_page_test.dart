import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:submersion/features/certification_agencies/domain/certification_catalog.dart';
import 'package:submersion/features/certification_agencies/presentation/providers/certification_catalog_providers.dart';
import 'package:submersion/features/certifications/domain/entities/certification.dart';
import 'package:submersion/features/certifications/presentation/providers/certification_providers.dart';
import 'package:submersion/features/dive_log/data/repositories/dive_repository_impl.dart';
import 'package:submersion/features/dive_log/presentation/providers/dive_providers.dart';
import 'package:submersion/features/diver_passport/presentation/pages/diver_passport_page.dart';
import 'package:submersion/features/divers/domain/entities/diver.dart';
import 'package:submersion/features/divers/presentation/providers/diver_providers.dart';
import 'package:submersion/features/settings/presentation/providers/settings_providers.dart';

import '../../../helpers/mock_providers.dart';
import '../../../helpers/test_app.dart';

Certification _cert(
  String id,
  String level, {
  String? number,
  String name = '',
  DateTime? expires,
}) => Certification(
  id: id,
  name: name,
  agency: 'padi',
  level: level,
  cardNumber: number,
  expiryDate: expires,
  createdAt: DateTime(2020),
  updatedAt: DateTime(2020),
);

Diver _diver({String name = 'Sam Reef', int? priorDives, int? priorSeconds}) =>
    Diver(
      id: 'd1',
      name: name,
      priorDiveCount: priorDives,
      priorDiveTimeSeconds: priorSeconds,
      createdAt: DateTime(2020),
      updatedAt: DateTime(2020),
    );

Future<void> _pump(
  WidgetTester tester, {
  Diver? diver,
  List<Certification> certs = const [],
  int dives = 5,
  int seconds = 9000,
  int sites = 3,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool fails = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: const DiverPassportPage(),
        ),
      ),
      GoRoute(
        path: '/certifications/new',
        builder: (_, _) => const Scaffold(body: Text('NEW-CERT')),
      ),
      GoRoute(
        path: '/certifications/:id',
        builder: (_, state) =>
            Scaffold(body: Text('CERT ${state.pathParameters['id']}')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    testAppRouter(
      router: router,
      locale: const Locale('en'),
      overrides: [
        settingsProvider.overrideWith((ref) => MockSettingsNotifier()),
        certificationCatalogSyncProvider.overrideWithValue(
          CertificationCatalog.builtInOnly,
        ),
        currentDiverProvider.overrideWith((ref) async => diver),
        certificationMetadataProvider.overrideWith(
          (ref) async => fails ? throw StateError('boom') : certs,
        ),
        diveStatisticsProvider.overrideWith(
          (ref) async => DiveStatistics(
            totalDives: dives,
            totalTimeSeconds: seconds,
            maxDepth: 0,
            avgMaxDepth: 0,
            totalSites: sites,
          ),
        ),
      ],
    ),
  );
  // Not pumpAndSettle: Riverpod retries a failed provider on a timer.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('shows the diver, totals and both lists', (tester) async {
    await _pump(
      tester,
      diver: _diver(),
      certs: [
        _cert('ow', 'openWater', number: '12345'),
        _cert('nx', 'nitrox', expires: DateTime(2011)),
      ],
    );
    expect(find.text('Sam Reef'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('2h 30m'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.textContaining('prior'), findsNothing);
    expect(find.text('Certifications'), findsOneWidget);
    expect(find.text('Specialties'), findsOneWidget);
    expect(find.text('No. 12345'), findsOneWidget);
    expect(find.text('Expired'), findsOneWidget);
    expect(find.byIcon(Icons.event_busy), findsOneWidget);
  });

  testWidgets('counts dives from before Submersion and says so', (
    tester,
  ) async {
    await _pump(tester, diver: _diver(priorDives: 200, priorSeconds: 3600));
    expect(find.text('205'), findsOneWidget);
    expect(find.text('5 logged + 200 prior'), findsOneWidget);
    expect(find.text('3h 30m'), findsOneWidget);
  });

  testWidgets('tapping a card opens it', (tester) async {
    await _pump(tester, diver: _diver(), certs: [_cert('ow', 'openWater')]);
    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();
    expect(find.text('CERT ow'), findsOneWidget);
  });

  testWidgets('with no cards it offers to add one', (tester) async {
    await _pump(tester, diver: _diver(), dives: 0, seconds: 0, sites: 0);
    expect(find.text('No certifications added yet'), findsOneWidget);
    await tester.tap(find.text('Add Certification'));
    await tester.pumpAndSettle();
    expect(find.text('NEW-CERT'), findsOneWidget);
  });

  testWidgets('no diver profile and a failed read each say so', (tester) async {
    await _pump(tester);
    expect(find.textContaining('Add a diver profile'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, diver: _diver(), fails: true);
    expect(find.textContaining('Something went wrong'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the lists sit side by side on a desktop only', (tester) async {
    final certs = [_cert('ow', 'openWater'), _cert('nx', 'nitrox')];
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    await _pump(
      tester,
      diver: _diver(),
      certs: certs,
      size: const Size(1280, 800),
    );
    expect(top('Certifications'), top('Specialties'));
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, diver: _diver(), certs: certs);
    expect(top('Certifications'), lessThan(top('Specialties')));
  });

  for (final (size, scale) in [
    (const Size(320, 640), 1.0),
    (const Size(320, 640), 2.0),
    (const Size(1280, 800), 1.0),
  ]) {
    testWidgets('fits an experienced diver at ${size.width}, text x$scale', (
      tester,
    ) async {
      await _pump(
        tester,
        size: size,
        textScale: scale,
        diver: _diver(
          name: 'Maximiliana Wolfeschlegelsteinhausenbergerdorff',
          priorDives: 12000,
          priorSeconds: 40000000,
        ),
        dives: 15000,
        seconds: 50000000,
        sites: 2500,
        certs: [
          for (var i = 0; i < 30; i++)
            _cert(
              'c$i',
              i.isEven ? 'openWater' : 'nitrox',
              name: 'A rather long custom certification name number $i',
              number: 'INTL-2019-0000000000-$i',
              expires: DateTime(2011),
            ),
        ],
      );
      expect(tester.takeException(), isNull);
      expect(find.text('27000'), findsOneWidget);
    });
  }
}
