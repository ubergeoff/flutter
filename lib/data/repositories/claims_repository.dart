import '../models/claim_model.dart';

abstract interface class ClaimsRepository {
  Future<List<ClaimModel>> getClaims(String userId);
  Future<ClaimModel> getClaimById(String claimId);
  Future<ClaimModel> submitClaim({
    required String policyId,
    required String policyNumber,
    required ClaimType type,
    required double claimAmount,
    String? notes,
  });
}

class ClaimsRepositoryImpl implements ClaimsRepository {
  @override
  Future<List<ClaimModel>> getClaims(String userId) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return ClaimModel.mockList();
  }

  @override
  Future<ClaimModel> getClaimById(String claimId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return ClaimModel.mockList().firstWhere((c) => c.id == claimId);
  }

  @override
  Future<ClaimModel> submitClaim({
    required String policyId,
    required String policyNumber,
    required ClaimType type,
    required double claimAmount,
    String? notes,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    return ClaimModel(
      id: 'clm_new_${DateTime.now().millisecondsSinceEpoch}',
      claimNumber:
          'CLM-${DateTime.now().year}-${(DateTime.now().millisecondsSinceEpoch % 999999).toString().padLeft(6, '0')}',
      policyId: policyId,
      policyNumber: policyNumber,
      type: type,
      status: ClaimStatusType.submitted,
      submittedDate: DateTime.now(),
      claimAmount: claimAmount,
      notes: notes,
    );
  }
}
