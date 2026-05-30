import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/claim_model.dart';
import '../../../data/models/policy_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/vitality_model.dart';
import '../../../shared/widgets/vitality_tier_badge.dart';
import '../bloc/dashboard_bloc.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    required this.onNavigateToPolicy,
    required this.onNavigateToClaims,
    required this.onNavigateToVitality,
    required this.onNavigateToProfile,
  });

  final UserModel user;
  final VoidCallback onNavigateToPolicy;
  final VoidCallback onNavigateToClaims;
  final VoidCallback onNavigateToVitality;
  final VoidCallback onNavigateToProfile;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    context
        .read<DashboardBloc>()
        .add(DashboardLoadRequested(widget.user.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) => switch (state) {
          DashboardInitial() || DashboardLoading() => const _LoadingBody(),
          DashboardLoaded(:final policies, :final claims, :final vitality) =>
            RefreshIndicator(
              onRefresh: () async => context
                  .read<DashboardBloc>()
                  .add(DashboardRefreshRequested(widget.user.id)),
              child: CustomScrollView(
                slivers: [
                  _DashboardAppBar(
                    user: widget.user,
                    vitality: vitality,
                    onProfileTap: widget.onNavigateToProfile,
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverList.list(
                      children: [
                        _VitalityCard(
                          vitality: vitality,
                          onTap: widget.onNavigateToVitality,
                        ),
                        const SizedBox(height: 20),
                        _SectionHeader(
                          title: 'My Policies',
                          action: 'View all',
                          onAction: widget.onNavigateToPolicy,
                        ),
                        const SizedBox(height: 12),
                        ...policies.take(2).map(
                              (p) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _PolicyCard(
                                  policy: p,
                                  onTap: widget.onNavigateToPolicy,
                                ),
                              ),
                            ),
                        const SizedBox(height: 8),
                        _SectionHeader(
                          title: 'Quick Actions',
                          onAction: null,
                        ),
                        const SizedBox(height: 12),
                        _QuickActions(
                          onClaims: widget.onNavigateToClaims,
                          onVitality: widget.onNavigateToVitality,
                          onPolicy: widget.onNavigateToPolicy,
                        ),
                        if (claims.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _SectionHeader(
                            title: 'Active Claims',
                            action: 'View all',
                            onAction: widget.onNavigateToClaims,
                          ),
                          const SizedBox(height: 12),
                          ...claims
                              .where((c) =>
                                  c.status != ClaimStatusType.paid &&
                                  c.status != ClaimStatusType.declined)
                              .take(2)
                              .map(
                                (c) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _ClaimCard(claim: c),
                                ),
                              ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          DashboardError(:final message) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context
                        .read<DashboardBloc>()
                        .add(DashboardLoadRequested(widget.user.id)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
        },
      ),
    );
  }
}

class _DashboardAppBar extends StatelessWidget {
  const _DashboardAppBar({
    required this.user,
    required this.vitality,
    required this.onProfileTap,
  });

  final UserModel user;
  final VitalityDashboardModel vitality;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = switch (now.hour) {
      < 12 => 'Good morning',
      < 17 => 'Good afternoon',
      _ => 'Good evening',
    };

    return SliverAppBar(
      expandedHeight: 160,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primary,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () {},
        ),
        GestureDetector(
          onTap: onProfileTap,
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Text(
                user.firstName[0] + user.lastName[0],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryDark, AppColors.primary],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 80, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '$greeting,',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                user.firstName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              VitalityTierBadge(tier: user.vitalityTier, size: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _VitalityCard extends StatelessWidget {
  const _VitalityCard({required this.vitality, required this.onTap});

  final VitalityDashboardModel vitality;
  final VoidCallback onTap;

  Color get _tierColor => switch (vitality.tier.toLowerCase()) {
        'blue' => AppColors.vitalityBlue,
        'bronze' => AppColors.vitalityBronze,
        'silver' => AppColors.vitalitySilver,
        'gold' => AppColors.vitalityGoldTier,
        'diamond' => AppColors.vitalityDiamondTier,
        _ => AppColors.vitalityBlue,
      };

  @override
  Widget build(BuildContext context) {
    final progress = vitality.totalPoints /
        (vitality.totalPoints + vitality.pointsToNextTier);
    final fmt = NumberFormat('#,###');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_tierColor.withOpacity(0.85), _tierColor],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _tierColor.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Vitality Status',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    vitality.tier,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${fmt.format(vitality.totalPoints)} pts',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            LinearPercentIndicator(
              percent: progress.clamp(0.0, 1.0),
              lineHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.25),
              progressColor: Colors.white,
              barRadius: const Radius.circular(4),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            Text(
              '${fmt.format(vitality.pointsToNextTier)} pts to ${vitality.nextTier}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.policy, required this.onTap});

  final PolicyModel policy;
  final VoidCallback onTap;

  IconData get _icon => switch (policy.type) {
        PolicyType.life => Icons.favorite_outline,
        PolicyType.disability => Icons.accessible_outlined,
        PolicyType.dread => Icons.medical_services_outlined,
        PolicyType.income => Icons.account_balance_wallet_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final currencyFmt = NumberFormat.currency(
      locale: 'en_ZA',
      symbol: 'R ',
      decimalDigits: 0,
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    policy.typeLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    policy.policyNumber,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFmt.format(policy.coverAmount),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.vitality.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    policy.statusLabel,
                    style: const TextStyle(
                      color: AppColors.vitality,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClaimCard extends StatelessWidget {
  const _ClaimCard({required this.claim});

  final ClaimModel claim;

  Color get _statusColor => switch (claim.status) {
        ClaimStatusType.submitted => AppColors.accent,
        ClaimStatusType.underReview => AppColors.warning,
        ClaimStatusType.documentsRequired => AppColors.warning,
        ClaimStatusType.approved => AppColors.vitality,
        ClaimStatusType.declined => AppColors.error,
        ClaimStatusType.paid => AppColors.vitality,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
              color: _statusColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  claim.typeLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  claim.claimNumber,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  claim.statusLabel,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onClaims,
    required this.onVitality,
    required this.onPolicy,
  });

  final VoidCallback onClaims;
  final VoidCallback onVitality;
  final VoidCallback onPolicy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionTile(
            icon: Icons.assignment_outlined,
            label: 'Submit\nClaim',
            color: AppColors.error,
            onTap: onClaims,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.monitor_heart_outlined,
            label: 'Vitality\nRewards',
            color: AppColors.vitality,
            onTap: onVitality,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.description_outlined,
            label: 'My\nPolicies',
            color: AppColors.primary,
            onTap: onPolicy,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.support_agent_outlined,
            label: 'Get\nHelp',
            color: AppColors.accent,
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (action != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(action!, style: const TextStyle(fontSize: 13)),
          ),
      ],
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}
