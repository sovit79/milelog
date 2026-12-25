import '../../data/app_database.dart';
import '../tracking/tracking_enums.dart';

/// Suggests a category for an unclassified trip from the driver's own history.
///
/// Rule (transparent, no ML): look at already-classified trips that started
/// near the same time of day (within 2h) and on the same weekday/weekend.
/// If at least 2 of them exist and one category has >= 70% share, suggest it.
/// Otherwise return null and leave the trip for the driver.
class TripClassifier {
  const TripClassifier();

  static const int _minSamples = 2;
  static const double _threshold = 0.7;

  TripCategory? suggest(TripRow trip, List<TripRow> history) {
    final hour = trip.startedAt.toLocal().hour;
    final weekend = _isWeekend(trip.startedAt.toLocal());
    var business = 0;
    var personal = 0;
    for (final h in history) {
      if (h.id == trip.id) continue;
      if (h.category == TripCategory.unclassified) continue;
      final local = h.startedAt.toLocal();
      if (_isWeekend(local) != weekend) continue;
      final diff = (local.hour - hour).abs();
      final wrap = diff > 12 ? 24 - diff : diff;
      if (wrap > 2) continue;
      if (h.category == TripCategory.business) {
        business++;
      } else if (h.category == TripCategory.personal) {
        personal++;
      }
    }
    final total = business + personal;
    if (total < _minSamples) return null;
    if (business / total >= _threshold) return TripCategory.business;
    if (personal / total >= _threshold) return TripCategory.personal;
    return null;
  }

  bool _isWeekend(DateTime d) =>
      d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;
}
