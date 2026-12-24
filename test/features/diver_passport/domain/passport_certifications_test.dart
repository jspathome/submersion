import 'package:flutter_test/flutter_test.dart';
import 'package:submersion/features/certification_agencies/domain/certification_catalog.dart';
import 'package:submersion/features/certifications/domain/entities/certification.dart';
import 'package:submersion/features/diver_passport/domain/passport_certifications.dart';

Certification _cert(
  String id, {
  String? level,
  String agency = 'padi',
  String name = '',
  DateTime? issued,
  DateTime? expires,
  bool archived = false,
  List<CertificationCredential> extra = const [],
}) => Certification(
  id: id,
  name: name,
  agency: agency,
  level: level,
  issueDate: issued,
  expiryDate: expires,
  isArchived: archived,
  additionalCredentials: extra,
  createdAt: DateTime(2020),
  updatedAt: DateTime(2020),
);

PassportCertifications _split(List<Certification> certs) =>
    PassportCertifications.from(
      certs,
      catalog: CertificationCatalog.builtInOnly,
    );

List<String> _ids(List<Certification> certs) => [for (final c in certs) c.id];

void main() {
  test('ladder levels come highest first, specialties apart', () {
    final result = _split([
      _cert('ow', level: 'openWater', issued: DateTime(2010)),
      _cert('nitrox', level: 'nitrox', issued: DateTime(2012)),
      _cert('rescue', level: 'rescue', issued: DateTime(2014)),
      _cert('wreck', level: 'wreck', issued: DateTime(2016)),
    ]);
    expect(_ids(result.levels), ['rescue', 'ow']);
    expect(_ids(result.specialties), ['wreck', 'nitrox']);
  });

  test('a card without a telling level follows the ranked ones', () {
    final result = _split([
      _cert('none', name: 'Club card', issued: DateTime(2024)),
      _cert('other', name: 'Snorkel', level: 'other', issued: DateTime(2023)),
      _cert('ow', level: 'openWater', issued: DateTime(2010)),
    ]);
    expect(_ids(result.levels), ['ow', 'none', 'other']);
    expect(result.specialties, isEmpty);
  });

  test('a card counts by its best credential', () {
    final result = _split([
      _cert(
        'dual',
        level: 'nitrox',
        extra: const [
          CertificationCredential(agency: 'padi', level: 'openWater'),
        ],
      ),
    ]);
    expect(_ids(result.levels), ['dual']);
  });

  test('archived and superseded cards are left out, expired ones stay', () {
    final result = _split([
      _cert('archived', level: 'rescue', archived: true),
      _cert('old', level: 'nitrox', issued: DateTime(2010)),
      _cert('renewed', level: 'nitrox', issued: DateTime(2020)),
      _cert('expired', level: 'openWater', expires: DateTime(2011)),
    ]);
    expect(_ids(result.levels), ['expired']);
    expect(_ids(result.specialties), ['renewed']);
  });

  test('undated cards come last, by title', () {
    final result = _split([
      _cert('wreck', level: 'wreck'),
      _cert('nitrox', level: 'nitrox'),
      _cert('sidemount', level: 'sidemount', issued: DateTime(2001)),
    ]);
    expect(result.specialties.first.id, 'sidemount');
    expect(result.specialties, hasLength(3));
    expect(result.isEmpty, isFalse);
    expect(_split(const []).isEmpty, isTrue);
  });
}
