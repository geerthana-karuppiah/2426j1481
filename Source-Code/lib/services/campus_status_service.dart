import '../data/sample_campus_data.dart';
import '../models/campus_status.dart';
import 'repositories.dart';

/// Offline implementation of [CampusStatusRepository] backed by [SampleCampusData].
class CampusStatusService implements CampusStatusRepository {
  const CampusStatusService();

  CampusStatus getStatus() => SampleCampusData.defaultStatus;

  List<SafetyNotice> getSafetyNotices() => SampleCampusData.importantNotices;

  @override
  Future<CampusStatus> fetchStatus() async => getStatus();

  @override
  Future<List<SafetyNotice>> fetchSafetyNotices() async => getSafetyNotices();
}
