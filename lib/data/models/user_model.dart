import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.idNumber,
    required this.phone,
    required this.memberNumber,
    required this.vitalityPoints,
    required this.vitalityTier,
    this.avatarUrl,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String idNumber;
  final String phone;
  final String memberNumber;
  final int vitalityPoints;
  final String vitalityTier;
  final String? avatarUrl;

  String get fullName => '$firstName $lastName';

  factory UserModel.mock() => const UserModel(
        id: 'usr_001',
        firstName: 'Thabo',
        lastName: 'Nkosi',
        email: 'thabo.nkosi@email.co.za',
        idNumber: '9001015009087',
        phone: '+27 82 345 6789',
        memberNumber: 'DL-2024-00391',
        vitalityPoints: 38450,
        vitalityTier: 'Gold',
      );

  @override
  List<Object?> get props => [
        id,
        firstName,
        lastName,
        email,
        idNumber,
        phone,
        memberNumber,
        vitalityPoints,
        vitalityTier,
        avatarUrl,
      ];
}
