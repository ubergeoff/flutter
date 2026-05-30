part of 'dashboard_bloc.dart';

sealed class DashboardEvent {
  const DashboardEvent();
}

final class DashboardLoadRequested extends DashboardEvent {
  const DashboardLoadRequested(this.userId);
  final String userId;
}

final class DashboardRefreshRequested extends DashboardEvent {
  const DashboardRefreshRequested(this.userId);
  final String userId;
}
