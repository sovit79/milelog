import '../domain/tracking/fix_source.dart';
import '../domain/tracking/trip_draft.dart';
import 'trip_repository.dart';

/// Routes finalized trips from the tracking engine into SQLite.
///
/// The engine only knows about [TripSink]; this is the only class that couples
/// detection to storage, which keeps the engine testable without a database.
class RepositoryTripSink implements TripSink {
  RepositoryTripSink(this._repository);

  final TripRepository? _repository;

  @override
  Future<void> save(TripDraft draft) async {
    final repo = _repository;
    if (repo == null) {
      throw StateError('RepositoryTripSink was created without a TripRepository');
    }
    await repo.saveDraft(draft);
  }
}
