import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/vitality_model.dart';
import '../../../data/repositories/vitality_repository.dart';

part 'vitality_event.dart';
part 'vitality_state.dart';

class VitalityBloc extends Bloc<VitalityEvent, VitalityState> {
  VitalityBloc({required VitalityRepository vitalityRepository})
      : _vitalityRepository = vitalityRepository,
        super(const VitalityInitial()) {
    on<VitalityLoadRequested>(_onLoad);
  }

  final VitalityRepository _vitalityRepository;

  Future<void> _onLoad(
    VitalityLoadRequested event,
    Emitter<VitalityState> emit,
  ) async {
    emit(const VitalityLoading());
    try {
      final dashboard =
          await _vitalityRepository.getVitalityDashboard(event.userId);
      emit(VitalityLoaded(dashboard));
    } catch (e) {
      emit(VitalityError(e.toString()));
    }
  }
}
