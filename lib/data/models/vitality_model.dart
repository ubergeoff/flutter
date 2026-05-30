import 'package:equatable/equatable.dart';

enum ActivityCategory { fitness, nutrition, mental, preventative, financial }

class VitalityActivityModel extends Equatable {
  const VitalityActivityModel({
    required this.id,
    required this.title,
    required this.category,
    required this.points,
    required this.completedDate,
    this.iconCode,
  });

  final String id;
  final String title;
  final ActivityCategory category;
  final int points;
  final DateTime completedDate;
  final int? iconCode;

  @override
  List<Object?> get props =>
      [id, title, category, points, completedDate, iconCode];
}

class VitalityRewardModel extends Equatable {
  const VitalityRewardModel({
    required this.id,
    required this.partner,
    required this.description,
    required this.discount,
    required this.category,
    required this.isRedeemable,
    this.logoUrl,
  });

  final String id;
  final String partner;
  final String description;
  final String discount;
  final String category;
  final bool isRedeemable;
  final String? logoUrl;

  @override
  List<Object?> get props =>
      [id, partner, description, discount, category, isRedeemable, logoUrl];
}

class VitalityGoalModel extends Equatable {
  const VitalityGoalModel({
    required this.id,
    required this.title,
    required this.description,
    required this.currentValue,
    required this.targetValue,
    required this.unit,
    required this.pointsReward,
    required this.category,
  });

  final String id;
  final String title;
  final String description;
  final double currentValue;
  final double targetValue;
  final String unit;
  final int pointsReward;
  final ActivityCategory category;

  double get progress =>
      (currentValue / targetValue).clamp(0.0, 1.0);

  bool get isCompleted => currentValue >= targetValue;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        currentValue,
        targetValue,
        unit,
        pointsReward,
        category,
      ];
}

class VitalityDashboardModel extends Equatable {
  const VitalityDashboardModel({
    required this.totalPoints,
    required this.tier,
    required this.pointsToNextTier,
    required this.nextTier,
    required this.recentActivities,
    required this.goals,
    required this.rewards,
    required this.weeklySteps,
  });

  final int totalPoints;
  final String tier;
  final int pointsToNextTier;
  final String nextTier;
  final List<VitalityActivityModel> recentActivities;
  final List<VitalityGoalModel> goals;
  final List<VitalityRewardModel> rewards;
  final int weeklySteps;

  factory VitalityDashboardModel.mock() => VitalityDashboardModel(
        totalPoints: 38450,
        tier: 'Gold',
        pointsToNextTier: 11550,
        nextTier: 'Diamond',
        weeklySteps: 42380,
        recentActivities: [
          VitalityActivityModel(
            id: 'act_001',
            title: 'Gym visit — Virgin Active',
            category: ActivityCategory.fitness,
            points: 150,
            completedDate: DateTime.now().subtract(const Duration(hours: 3)),
            iconCode: 0xe3d3,
          ),
          VitalityActivityModel(
            id: 'act_002',
            title: 'Healthy food purchase',
            category: ActivityCategory.nutrition,
            points: 50,
            completedDate: DateTime.now().subtract(const Duration(days: 1)),
            iconCode: 0xef5b,
          ),
          VitalityActivityModel(
            id: 'act_003',
            title: 'Annual health check',
            category: ActivityCategory.preventative,
            points: 2500,
            completedDate: DateTime.now().subtract(const Duration(days: 3)),
            iconCode: 0xe3f0,
          ),
          VitalityActivityModel(
            id: 'act_004',
            title: 'Mindfulness session',
            category: ActivityCategory.mental,
            points: 75,
            completedDate: DateTime.now().subtract(const Duration(days: 4)),
            iconCode: 0xe81f,
          ),
        ],
        goals: [
          VitalityGoalModel(
            id: 'goal_001',
            title: 'Weekly Steps',
            description: 'Walk 50 000 steps this week',
            currentValue: 42380,
            targetValue: 50000,
            unit: 'steps',
            pointsReward: 250,
            category: ActivityCategory.fitness,
          ),
          VitalityGoalModel(
            id: 'goal_002',
            title: 'Gym Visits',
            description: 'Visit the gym 3 times this week',
            currentValue: 2,
            targetValue: 3,
            unit: 'visits',
            pointsReward: 300,
            category: ActivityCategory.fitness,
          ),
          VitalityGoalModel(
            id: 'goal_003',
            title: 'Healthy Meals',
            description: 'Log 14 healthy meals this week',
            currentValue: 9,
            targetValue: 14,
            unit: 'meals',
            pointsReward: 200,
            category: ActivityCategory.nutrition,
          ),
        ],
        rewards: [
          const VitalityRewardModel(
            id: 'rew_001',
            partner: 'Virgin Active',
            description: '75% off gym membership',
            discount: '75%',
            category: 'Fitness',
            isRedeemable: true,
          ),
          const VitalityRewardModel(
            id: 'rew_002',
            partner: 'Woolworths',
            description: '25% back on healthy food',
            discount: '25%',
            category: 'Nutrition',
            isRedeemable: true,
          ),
          const VitalityRewardModel(
            id: 'rew_003',
            partner: 'British Airways',
            description: 'Up to 50% off flights',
            discount: '50%',
            category: 'Travel',
            isRedeemable: false,
          ),
          const VitalityRewardModel(
            id: 'rew_004',
            partner: 'Clicks',
            description: '20% off health products',
            discount: '20%',
            category: 'Health',
            isRedeemable: true,
          ),
        ],
      );

  @override
  List<Object?> get props => [
        totalPoints,
        tier,
        pointsToNextTier,
        nextTier,
        recentActivities,
        goals,
        rewards,
        weeklySteps,
      ];
}
