import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'data/models/policy_model.dart';
import 'data/models/user_model.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/claims_repository.dart';
import 'data/repositories/policy_repository.dart';
import 'data/repositories/vitality_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/views/login_screen.dart';
import 'features/claims/bloc/claims_bloc.dart';
import 'features/claims/views/claims_screen.dart';
import 'features/dashboard/bloc/dashboard_bloc.dart';
import 'features/dashboard/views/dashboard_screen.dart';
import 'features/policy/bloc/policy_bloc.dart';
import 'features/policy/views/policy_screen.dart';
import 'features/profile/views/profile_screen.dart';
import 'features/vitality/bloc/vitality_bloc.dart';
import 'features/vitality/views/vitality_screen.dart';

class DiscoveryLifeApp extends StatelessWidget {
  const DiscoveryLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(
            authRepository: getIt<AuthRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Discovery Life',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: const _RootNavigator(),
      ),
    );
  }
}

class _RootNavigator extends StatelessWidget {
  const _RootNavigator();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) => switch (state) {
        AuthAuthenticated(:final user) => _AppShell(user: user),
        AuthUnauthenticated() => LoginScreen(
            onAuthenticated: () {},
          ),
        _ => LoginScreen(
            onAuthenticated: () {},
          ),
      },
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.user});

  final UserModel user;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _currentIndex = 0;
  List<PolicyModel> _cachedPolicies = [];

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => DashboardBloc(
            policyRepository: getIt<PolicyRepository>(),
            claimsRepository: getIt<ClaimsRepository>(),
            vitalityRepository: getIt<VitalityRepository>(),
          ),
        ),
        BlocProvider(
          create: (_) => PolicyBloc(
            policyRepository: getIt<PolicyRepository>(),
          ),
        ),
        BlocProvider(
          create: (_) => ClaimsBloc(
            claimsRepository: getIt<ClaimsRepository>(),
          ),
        ),
        BlocProvider(
          create: (_) => VitalityBloc(
            vitalityRepository: getIt<VitalityRepository>(),
          ),
        ),
      ],
      child: BlocListener<PolicyBloc, PolicyState>(
        listener: (context, state) {
          if (state is PolicyLoaded) {
            setState(() => _cachedPolicies = state.policies);
          }
        },
        child: Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: [
              DashboardScreen(
                user: widget.user,
                onNavigateToPolicy: () => setState(() => _currentIndex = 1),
                onNavigateToClaims: () => setState(() => _currentIndex = 2),
                onNavigateToVitality: () => setState(() => _currentIndex = 3),
                onNavigateToProfile: () => setState(() => _currentIndex = 4),
              ),
              PolicyScreen(userId: widget.user.id),
              ClaimsScreen(
                userId: widget.user.id,
                policies: _cachedPolicies,
              ),
              VitalityScreen(userId: widget.user.id),
              ProfileScreen(user: widget.user),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.description_outlined),
                activeIcon: Icon(Icons.description),
                label: 'Policies',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment_outlined),
                activeIcon: Icon(Icons.assignment),
                label: 'Claims',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.monitor_heart_outlined),
                activeIcon: Icon(Icons.monitor_heart),
                label: 'Vitality',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
