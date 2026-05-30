import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/policy_model.dart';
import '../../../data/repositories/policy_repository.dart';

part 'policy_event.dart';
part 'policy_state.dart';

class PolicyBloc extends Bloc<PolicyEvent, PolicyState> {
  PolicyBloc({required PolicyRepository policyRepository})
      : _policyRepository = policyRepository,
        super(const PolicyInitial()) {
    on<PolicyLoadRequested>(_onLoad);
    on<PolicyDetailRequested>(_onDetail);
  }

  final PolicyRepository _policyRepository;

  Future<void> _onLoad(
    PolicyLoadRequested event,
    Emitter<PolicyState> emit,
  ) async {
    emit(const PolicyLoading());
    try {
      final policies = await _policyRepository.getPolicies(event.userId);
      emit(PolicyLoaded(policies));
    } catch (e) {
      emit(PolicyError(e.toString()));
    }
  }

  Future<void> _onDetail(
    PolicyDetailRequested event,
    Emitter<PolicyState> emit,
  ) async {
    emit(const PolicyLoading());
    try {
      final policy = await _policyRepository.getPolicyById(event.policyId);
      emit(PolicyDetailLoaded(policy));
    } catch (e) {
      emit(PolicyError(e.toString()));
    }
  }
}
