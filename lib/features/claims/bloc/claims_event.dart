part of 'claims_bloc.dart';

sealed class ClaimsEvent {
  const ClaimsEvent();
}

final class ClaimsLoadRequested extends ClaimsEvent {
  const ClaimsLoadRequested(this.userId);
  final String userId;
}

final class ClaimsSubmitRequested extends ClaimsEvent {
  const ClaimsSubmitRequested({
    required this.policyId,
    required this.policyNumber,
    required this.type,
    required this.claimAmount,
    this.notes,
  });

  final String policyId;
  final String policyNumber;
  final ClaimType type;
  final double claimAmount;
  final String? notes;
}
