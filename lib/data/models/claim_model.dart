import 'package:equatable/equatable.dart';

enum ClaimType { death, disability, dreadDisease, income, retrenchment }

enum ClaimStatusType {
  submitted,
  underReview,
  documentsRequired,
  approved,
  declined,
  paid,
}

class ClaimModel extends Equatable {
  const ClaimModel({
    required this.id,
    required this.claimNumber,
    required this.policyId,
    required this.policyNumber,
    required this.type,
    required this.status,
    required this.submittedDate,
    required this.claimAmount,
    this.approvedAmount,
    this.lastUpdated,
    this.notes,
    this.documents = const [],
  });

  final String id;
  final String claimNumber;
  final String policyId;
  final String policyNumber;
  final ClaimType type;
  final ClaimStatusType status;
  final DateTime submittedDate;
  final double claimAmount;
  final double? approvedAmount;
  final DateTime? lastUpdated;
  final String? notes;
  final List<String> documents;

  String get typeLabel => switch (type) {
        ClaimType.death => 'Death Claim',
        ClaimType.disability => 'Disability Claim',
        ClaimType.dreadDisease => 'Dread Disease Claim',
        ClaimType.income => 'Income Protection Claim',
        ClaimType.retrenchment => 'Retrenchment Claim',
      };

  String get statusLabel => switch (status) {
        ClaimStatusType.submitted => 'Submitted',
        ClaimStatusType.underReview => 'Under Review',
        ClaimStatusType.documentsRequired => 'Documents Required',
        ClaimStatusType.approved => 'Approved',
        ClaimStatusType.declined => 'Declined',
        ClaimStatusType.paid => 'Paid',
      };

  static List<ClaimModel> mockList() => [
        ClaimModel(
          id: 'clm_001',
          claimNumber: 'CLM-2024-003912',
          policyId: 'pol_002',
          policyNumber: 'DL-DIS-2021-00812',
          type: ClaimType.disability,
          status: ClaimStatusType.underReview,
          submittedDate: DateTime(2024, 6, 10),
          claimAmount: 2500000,
          lastUpdated: DateTime(2024, 6, 18),
          notes: 'Your claim is being assessed by our medical underwriters.',
          documents: ['medical_report.pdf', 'doctors_letter.pdf'],
        ),
        ClaimModel(
          id: 'clm_002',
          claimNumber: 'CLM-2023-009814',
          policyId: 'pol_003',
          policyNumber: 'DL-INC-2022-01147',
          type: ClaimType.income,
          status: ClaimStatusType.paid,
          submittedDate: DateTime(2023, 11, 5),
          claimAmount: 135000,
          approvedAmount: 135000,
          lastUpdated: DateTime(2023, 12, 2),
          notes: 'Claim approved and payment processed.',
          documents: ['payslip.pdf', 'sick_certificate.pdf'],
        ),
      ];

  @override
  List<Object?> get props => [
        id,
        claimNumber,
        policyId,
        policyNumber,
        type,
        status,
        submittedDate,
        claimAmount,
        approvedAmount,
        lastUpdated,
        notes,
        documents,
      ];
}
