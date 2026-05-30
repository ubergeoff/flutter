part of 'vitality_bloc.dart';

sealed class VitalityState extends Equatable {
  const VitalityState();

  @override
  List<Object?> get props => [];
}

final class VitalityInitial extends VitalityState {
  const VitalityInitial();
}

final class VitalityLoading extends VitalityState {
  const VitalityLoading();
}

final class VitalityLoaded extends VitalityState {
  const VitalityLoaded(this.dashboard);
  final VitalityDashboardModel dashboard;

  @override
  List<Object?> get props => [dashboard];
}

final class VitalityError extends VitalityState {
  const VitalityError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
