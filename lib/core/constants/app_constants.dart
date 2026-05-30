abstract final class AppConstants {
  static const appName = 'Discovery Life';
  static const baseUrl = 'https://api.discovery.co.za/v1';
  static const connectTimeout = Duration(seconds: 30);
  static const receiveTimeout = Duration(seconds: 30);
  static const maxRetries = 3;

  static const pinLength = 5;
}

abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const policy = '/policy';
  static const policyDetail = '/policy/:id';
  static const claims = '/claims';
  static const claimDetail = '/claims/:id';
  static const vitality = '/vitality';
  static const profile = '/profile';
}

abstract final class VitalityTier {
  static const blue = 'Blue';
  static const bronze = 'Bronze';
  static const silver = 'Silver';
  static const gold = 'Gold';
  static const diamond = 'Diamond';

  static String fromPoints(int points) {
    if (points >= 50000) return diamond;
    if (points >= 35000) return gold;
    if (points >= 20000) return silver;
    if (points >= 10000) return bronze;
    return blue;
  }
}

abstract final class ClaimStatus {
  static const submitted = 'Submitted';
  static const underReview = 'Under Review';
  static const documentsRequired = 'Documents Required';
  static const approved = 'Approved';
  static const declined = 'Declined';
  static const paid = 'Paid';
}
