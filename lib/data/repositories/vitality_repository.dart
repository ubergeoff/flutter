import '../models/vitality_model.dart';

abstract interface class VitalityRepository {
  Future<VitalityDashboardModel> getVitalityDashboard(String userId);
}

class VitalityRepositoryImpl implements VitalityRepository {
  @override
  Future<VitalityDashboardModel> getVitalityDashboard(String userId) async {
    await Future.delayed(const Duration(milliseconds: 700));
    return VitalityDashboardModel.mock();
  }
}
