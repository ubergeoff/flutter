import 'package:equatable/equatable.dart';

enum PolicyType { life, disability, dread, income }

enum PolicyStatus { active, lapsed, cancelled, pending }

class BeneficiaryModel extends Equatable {
  const BeneficiaryModel({
    required this.name,
    required this.relationship,
    required this.allocation,
    required this.idNumber,
  });

  final String name;
  final String relationship;
  final double allocation;
  final String idNumber;

  @override
  List<Object?> get props => [name, relationship, allocation, idNumber];
}

class PolicyModel extends Equatable {
  const PolicyModel({
    required this.id,
    required this.policyNumber,
    required this.type,
    required this.status,
    required this.coverAmount,
    required this.monthlyPremium,
    required this.inceptionDate,
    required this.nextPremiumDate,
    required this.beneficiaries,
    this.description,
  });

  final String id;
  final String policyNumber;
  final PolicyType type;
  final PolicyStatus status;
  final double coverAmount;
  final double monthlyPremium;
  final DateTime inceptionDate;
  final DateTime nextPremiumDate;
  final List<BeneficiaryModel> beneficiaries;
  final String? description;

  String get typeLabel => switch (type) {
        PolicyType.life => 'Life Cover',
        PolicyType.disability => 'Disability Cover',
        PolicyType.dread => 'Dread Disease',
        PolicyType.income => 'Income Protection',
      };

  String get statusLabel => switch (status) {
        PolicyStatus.active => 'Active',
        PolicyStatus.lapsed => 'Lapsed',
        PolicyStatus.cancelled => 'Cancelled',
        PolicyStatus.pending => 'Pending',
      };

  static List<PolicyModel> mockList() => [
        PolicyModel(
          id: 'pol_001',
          policyNumber: 'DL-LIF-2019-00391',
          type: PolicyType.life,
          status: PolicyStatus.active,
          coverAmount: 5000000,
          monthlyPremium: 1245.00,
          inceptionDate: DateTime(2019, 3, 1),
          nextPremiumDate: DateTime(2024, 7, 1),
          beneficiaries: const [
            BeneficiaryModel(
              name: 'Nomvula Nkosi',
              relationship: 'Spouse',
              allocation: 70,
              idNumber: '9205120009087',
            ),
            BeneficiaryModel(
              name: 'Sipho Nkosi',
              relationship: 'Child',
              allocation: 30,
              idNumber: '1505010009087',
            ),
          ],
          description:
              'Comprehensive life cover providing financial security for your family.',
        ),
        PolicyModel(
          id: 'pol_002',
          policyNumber: 'DL-DIS-2021-00812',
          type: PolicyType.disability,
          status: PolicyStatus.active,
          coverAmount: 2500000,
          monthlyPremium: 856.50,
          inceptionDate: DateTime(2021, 6, 15),
          nextPremiumDate: DateTime(2024, 7, 15),
          beneficiaries: const [],
          description:
              'Pays a lump sum if you become permanently disabled.',
        ),
        PolicyModel(
          id: 'pol_003',
          policyNumber: 'DL-INC-2022-01147',
          type: PolicyType.income,
          status: PolicyStatus.active,
          coverAmount: 45000,
          monthlyPremium: 612.00,
          inceptionDate: DateTime(2022, 1, 1),
          nextPremiumDate: DateTime(2024, 7, 1),
          beneficiaries: const [],
          description:
              'Monthly income benefit if you\'re unable to work.',
        ),
      ];

  @override
  List<Object?> get props => [
        id,
        policyNumber,
        type,
        status,
        coverAmount,
        monthlyPremium,
        inceptionDate,
        nextPremiumDate,
        beneficiaries,
        description,
      ];
}
