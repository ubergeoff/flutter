import 'package:get_it/get_it.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/claims_repository.dart';
import '../../data/repositories/policy_repository.dart';
import '../../data/repositories/vitality_repository.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies() {
  // Repositories
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());
  getIt.registerLazySingleton<PolicyRepository>(() => PolicyRepositoryImpl());
  getIt.registerLazySingleton<ClaimsRepository>(() => ClaimsRepositoryImpl());
  getIt.registerLazySingleton<VitalityRepository>(
    () => VitalityRepositoryImpl(),
  );
}
