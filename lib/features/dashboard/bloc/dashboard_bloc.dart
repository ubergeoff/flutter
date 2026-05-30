import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/claim_model.dart';
import '../../../data/models/policy_model.dart';
import '../../../data/models/vitality_model.dart';
import '../../../data/repositories/claims_repository.dart';
import '../../../data/repositories/policy_repository.dart';
import '../../../data/repositories/vitality_repository.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({
    required PolicyRepository policyRepository,
    required ClaimsRepository claimsRepository,
    required VitalityRepository vitalityRepository,
  })  : _policyRepository = policyRepository,
        _claimsRepository = claimsRepository,
        _vitalityRepository = vitalityRepository,
        super(const DashboardInitial()) {
    on<DashboardLoadRequested>(_onLoad);
    on<DashboardRefreshRequested>(_onRefresh);
  }

  final PolicyRepository _policyRepository;
  final ClaimsRepository _claimsRepository;
  final VitalityRepository _vitalityRepository;

  Future<void> _onLoad(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());
    await _fetchData(event.userId, emit);
  }

  Future<void> _onRefresh(
    DashboardRefreshRequested event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchData(event.userId, emit);
  }

  Future<void> _fetchData(
    String userId,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final (policies, claims, vitality) = await (
        _policyRepository.getPolicies(userId),
        _claimsRepository.getClaims(userId),
        _vitalityRepository.getVitalityDashboard(userId),
      ).wait;

      emit(DashboardLoaded(
        policies: policies,
        claims: claims,
        vitality: vitality,
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
