part of 'claims_bloc.dart';

sealed class ClaimsState extends Equatable {
  const ClaimsState();

  @override
  List<Object?> get props => [];
}

final class ClaimsInitial extends ClaimsState {
  const ClaimsInitial();
}

final class ClaimsLoading extends ClaimsState {
  const ClaimsLoading();
}

final class ClaimsLoaded extends ClaimsState {
  const ClaimsLoaded(this.claims);
  final List<ClaimModel> claims;

  @override
  List<Object?> get props => [claims];
}

final class ClaimsSubmitting extends ClaimsState {
  const ClaimsSubmitting();
}

final class ClaimsSubmitted extends ClaimsState {
  const ClaimsSubmitted(this.claim);
  final ClaimModel claim;

  @override
  List<Object?> get props => [claim];
}

final class ClaimsError extends ClaimsState {
  const ClaimsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
