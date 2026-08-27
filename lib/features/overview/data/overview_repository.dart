import '../domain/overview_snapshot.dart';

abstract interface class OverviewRepository {
  Future<OverviewSnapshot> loadSnapshot();
}
