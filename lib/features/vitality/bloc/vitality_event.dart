part of 'vitality_bloc.dart';

sealed class VitalityEvent {
  const VitalityEvent();
}

final class VitalityLoadRequested extends VitalityEvent {
  const VitalityLoadRequested(this.userId);
  final String userId;
}
