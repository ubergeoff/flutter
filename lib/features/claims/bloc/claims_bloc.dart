import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/claim_model.dart';
import '../../../data/repositories/claims_repository.dart';

part 'claims_event.dart';
part 'claims_state.dart';

class ClaimsBloc extends Bloc<ClaimsEvent, ClaimsState> {
  ClaimsBloc({required ClaimsRepository claimsRepository})
      : _claimsRepository = claimsRepository,
        super(const ClaimsInitial()) {
    on<ClaimsLoadRequested>(_onLoad);
    on<ClaimsSubmitRequested>(_onSubmit);
  }

  final ClaimsRepository _claimsRepository;

  Future<void> _onLoad(
    ClaimsLoadRequested event,
    Emitter<ClaimsState> emit,
  ) async {
    emit(const ClaimsLoading());
    try {
      final claims = await _claimsRepository.getClaims(event.userId);
      emit(ClaimsLoaded(claims));
    } catch (e) {
      emit(ClaimsError(e.toString()));
    }
  }

  Future<void> _onSubmit(
    ClaimsSubmitRequested event,
    Emitter<ClaimsState> emit,
  ) async {
    emit(const ClaimsSubmitting());
    try {
      final claim = await _claimsRepository.submitClaim(
        policyId: event.policyId,
        policyNumber: event.policyNumber,
        type: event.type,
        claimAmount: event.claimAmount,
        notes: event.notes,
      );
      emit(ClaimsSubmitted(claim));
    } catch (e) {
      emit(ClaimsError(e.toString()));
    }
  }
}
