import '../models/policy_model.dart';

abstract interface class PolicyRepository {
  Future<List<PolicyModel>> getPolicies(String userId);
  Future<PolicyModel> getPolicyById(String policyId);
}

class PolicyRepositoryImpl implements PolicyRepository {
  @override
  Future<List<PolicyModel>> getPolicies(String userId) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return PolicyModel.mockList();
  }

  @override
  Future<PolicyModel> getPolicyById(String policyId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return PolicyModel.mockList().firstWhere((p) => p.id == policyId);
  }
}
