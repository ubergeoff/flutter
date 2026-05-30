part of 'policy_bloc.dart';

sealed class PolicyState extends Equatable {
  const PolicyState();

  @override
  List<Object?> get props => [];
}

final class PolicyInitial extends PolicyState {
  const PolicyInitial();
}

final class PolicyLoading extends PolicyState {
  const PolicyLoading();
}

final class PolicyLoaded extends PolicyState {
  const PolicyLoaded(this.policies);
  final List<PolicyModel> policies;

  @override
  List<Object?> get props => [policies];
}

final class PolicyDetailLoaded extends PolicyState {
  const PolicyDetailLoaded(this.policy);
  final PolicyModel policy;

  @override
  List<Object?> get props => [policy];
}

final class PolicyError extends PolicyState {
  const PolicyError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
