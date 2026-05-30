part of 'dashboard_bloc.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

final class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

final class DashboardLoaded extends DashboardState {
  const DashboardLoaded({
    required this.policies,
    required this.claims,
    required this.vitality,
  });

  final List<PolicyModel> policies;
  final List<ClaimModel> claims;
  final VitalityDashboardModel vitality;

  @override
  List<Object?> get props => [policies, claims, vitality];
}

final class DashboardError extends DashboardState {
  const DashboardError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
