part of 'policy_bloc.dart';

sealed class PolicyEvent {
  const PolicyEvent();
}

final class PolicyLoadRequested extends PolicyEvent {
  const PolicyLoadRequested(this.userId);
  final String userId;
}

final class PolicyDetailRequested extends PolicyEvent {
  const PolicyDetailRequested(this.policyId);
  final String policyId;
}
