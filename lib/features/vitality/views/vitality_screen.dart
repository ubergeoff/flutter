import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/vitality_model.dart';
import '../bloc/vitality_bloc.dart';

class VitalityScreen extends StatefulWidget {
  const VitalityScreen({super.key, required this.userId});

  final String userId;

  @override
  State<VitalityScreen> createState() => _VitalityScreenState();
}

class _VitalityScreenState extends State<VitalityScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<VitalityBloc>().add(VitalityLoadRequested(widget.userId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vitality'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Goals'),
            Tab(text: 'Rewards'),
          ],
        ),
      ),
      body: BlocBuilder<VitalityBloc, VitalityState>(
        builder: (context, state) => switch (state) {
          VitalityInitial() || VitalityLoading() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          VitalityLoaded(:final dashboard) => TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(dashboard: dashboard),
                _GoalsTab(goals: dashboard.goals),
                _RewardsTab(rewards: dashboard.rewards),
              ],
            ),
          VitalityError(:final message) =>
            Center(child: Text(message)),
        },
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.dashboard});

  final VitalityDashboardModel dashboard;

  Color get _tierColor => switch (dashboard.tier.toLowerCase()) {
        'blue' => AppColors.vitalityBlue,
        'bronze' => AppColors.vitalityBronze,
        'silver' => AppColors.vitalitySilver,
        'gold' => AppColors.vitalityGoldTier,
        'diamond' => AppColors.vitalityDiamondTier,
        _ => AppColors.vitalityBlue,
      };

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###');
    final stepsFmt = NumberFormat('#,###');
    final progress = dashboard.totalPoints /
        (dashboard.totalPoints + dashboard.pointsToNextTier);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Tier hero card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_tierColor.withOpacity(0.9), _tierColor],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              CircularPercentIndicator(
                radius: 72,
                lineWidth: 10,
                percent: progress.clamp(0.0, 1.0),
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dashboard.tier,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${fmt.format(dashboard.totalPoints)} pts',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
                progressColor: Colors.white,
                backgroundColor: Colors.white.withOpacity(0.25),
                circularStrokeCap: CircularStrokeCap.round,
              ),
              const SizedBox(height: 20),
              Text(
                '${fmt.format(dashboard.pointsToNextTier)} pts to ${dashboard.nextTier}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Weekly stats
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Weekly Steps',
                value: stepsFmt.format(dashboard.weeklySteps),
                icon: Icons.directions_walk,
                color: AppColors.vitality,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Points This Month',
                value: fmt.format(dashboard.totalPoints % 5000 + 850),
                icon: Icons.star_outline,
                color: AppColors.vitalityGoldTier,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const _SectionLabel('Recent Activity'),
        const SizedBox(height: 12),
        ...dashboard.recentActivities
            .map((a) => _ActivityRow(activity: a))
            .toList(),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.activity});

  final VitalityActivityModel activity;

  Color get _categoryColor => switch (activity.category) {
        ActivityCategory.fitness => AppColors.vitality,
        ActivityCategory.nutrition => AppColors.vitalityGoldTier,
        ActivityCategory.mental => AppColors.accent,
        ActivityCategory.preventative => AppColors.primary,
        ActivityCategory.financial => AppColors.vitalityBronze,
      };

  String get _timeAgo {
    final diff = DateTime.now().difference(activity.completedDate);
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _categoryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              activity.iconCode != null
                  ? IconData(activity.iconCode!, fontFamily: 'MaterialIcons')
                  : Icons.star,
              color: _categoryColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                Text(_timeAgo,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _categoryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '+${activity.points}',
              style: TextStyle(
                color: _categoryColor,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalsTab extends StatelessWidget {
  const _GoalsTab({required this.goals});

  final List<VitalityGoalModel> goals;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _SectionLabel('This Week\'s Goals'),
        const SizedBox(height: 12),
        ...goals.map((g) => _GoalCard(goal: g)),
        const SizedBox(height: 20),
        const _SectionLabel('Coming Soon'),
        const SizedBox(height: 12),
        _LockedGoalCard(
          title: 'Annual Health Check',
          description: 'Complete your annual health assessment',
          points: 2500,
          icon: Icons.health_and_safety_outlined,
        ),
        _LockedGoalCard(
          title: 'Financial Health Assessment',
          description: 'Complete your financial wellness check',
          points: 1000,
          icon: Icons.account_balance_outlined,
        ),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});

  final VitalityGoalModel goal;

  Color get _color => switch (goal.category) {
        ActivityCategory.fitness => AppColors.vitality,
        ActivityCategory.nutrition => AppColors.vitalityGoldTier,
        ActivityCategory.mental => AppColors.accent,
        ActivityCategory.preventative => AppColors.primary,
        ActivityCategory.financial => AppColors.vitalityBronze,
      };

  @override
  Widget build(BuildContext context) {
    final remaining = goal.targetValue - goal.currentValue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(goal.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '+${goal.pointsReward} pts',
                  style: TextStyle(
                    color: _color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(goal.description,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 12),
          LinearPercentIndicator(
            percent: goal.progress,
            lineHeight: 8,
            backgroundColor: AppColors.background,
            progressColor: goal.isCompleted ? AppColors.vitality : _color,
            barRadius: const Radius.circular(4),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${goal.currentValue.toInt()} / ${goal.targetValue.toInt()} ${goal.unit}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
              if (goal.isCompleted)
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.vitality, size: 14),
                    SizedBox(width: 4),
                    Text('Complete!',
                        style: TextStyle(
                            color: AppColors.vitality,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                )
              else
                Text(
                  '${remaining.toInt()} ${goal.unit} to go',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LockedGoalCard extends StatelessWidget {
  const _LockedGoalCard({
    required this.title,
    required this.description,
    required this.points,
    required this.icon,
  });

  final String title;
  final String description;
  final int points;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.textSecondary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14,
                        color: AppColors.textSecondary)),
                Text(description,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text('+$points pts',
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          const Icon(Icons.lock_outline, size: 16, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

class _RewardsTab extends StatelessWidget {
  const _RewardsTab({required this.rewards});

  final List<VitalityRewardModel> rewards;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _SectionLabel('Partner Rewards'),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.1,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: rewards.length,
          itemBuilder: (context, i) => _RewardCard(reward: rewards[i]),
        ),
      ],
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({required this.reward});

  final VitalityRewardModel reward;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: reward.isRedeemable
            ? null
            : Border.all(color: AppColors.divider),
        boxShadow: reward.isRedeemable
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  reward.partner,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: reward.isRedeemable
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!reward.isRedeemable)
                const Icon(Icons.lock_outline,
                    size: 14, color: AppColors.textSecondary),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            reward.discount,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color:
                  reward.isRedeemable ? AppColors.vitality : AppColors.textSecondary,
            ),
          ),
          Text(
            reward.description,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary, height: 1.3),
            maxLines: 2,
          ),
          const Spacer(),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: reward.isRedeemable
                  ? AppColors.vitality.withOpacity(0.1)
                  : AppColors.background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              reward.category,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: reward.isRedeemable
                    ? AppColors.vitality
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 16,
        color: AppColors.textPrimary,
      ),
    );
  }
}
