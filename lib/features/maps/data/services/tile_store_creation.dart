import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';

/// Creates a tile store only when it does not exist yet.
///
/// FMTC's `create()` inserts the store record with `PutMode.insert` and
/// relies on catching the `UniqueViolationException` ObjectBox throws when
/// the store is already there. On some Linux systems (seen on Ubuntu 26.04)
/// that exception aborts the process inside native code before Dart can
/// catch it, so the app crashed on every launch after the first one. Asking
/// first means the exception is never raised.
Future<void> ensureTileStore({
  required Future<bool> Function() exists,
  required Future<void> Function() create,
}) async {
  if (await exists()) return;
  await create();
}

/// [ensureTileStore] for an FMTC store.
extension EnsureTileStore on FMTCStore {
  /// Creates this store with [maxLength] unless it already exists.
  ///
  /// An existing store keeps its own max length: call
  /// `manage.setMaxLength` to change it.
  Future<void> ensureCreated({int? maxLength}) => ensureTileStore(
    exists: () => manage.ready,
    create: () => manage.create(maxLength: maxLength),
  );
}
