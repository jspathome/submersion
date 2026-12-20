import 'package:flutter_test/flutter_test.dart';
import 'package:submersion/features/maps/data/services/tile_store_creation.dart';

/// Creating a tile store that already exists makes ObjectBox throw a
/// UniqueViolationException in native code. On some Linux systems that
/// exception aborts the whole process before Dart can catch it, so the app
/// crashed on every launch after the first.
void main() {
  group('ensureTileStore', () {
    test('creates a store that does not exist yet', () async {
      var creates = 0;

      await ensureTileStore(
        exists: () async => false,
        create: () async => creates++,
      );

      expect(creates, 1);
    });

    test('leaves an existing store alone, so create never runs', () async {
      var creates = 0;

      await ensureTileStore(
        exists: () async => true,
        create: () async => creates++,
      );

      expect(creates, 0);
    });

    test('checks existence before it creates', () async {
      final calls = <String>[];

      await ensureTileStore(
        exists: () async {
          calls.add('exists');
          return false;
        },
        create: () async => calls.add('create'),
      );

      expect(calls, ['exists', 'create']);
    });
  });
}
