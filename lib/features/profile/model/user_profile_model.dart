class PatientProfileDetail {
  final String id;
  final String fullName;
  final String? dateOfBirth;
  final String? gender;
  final String? bloodGroup;
  final String country;
  final String? emergencyContact;
  final bool isInternational;
  final bool isFamilyMember;

  const PatientProfileDetail({
    required this.id,
    required this.fullName,
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
    required this.country,
    this.emergencyContact,
    required this.isInternational,
    required this.isFamilyMember,
  });

  factory PatientProfileDetail.fromJson(Map<String, dynamic> json) {
    return PatientProfileDetail(
      id: (json['id'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      dateOfBirth: json['date_of_birth']?.toString(),
      gender: json['gender']?.toString(),
      bloodGroup: json['blood_group']?.toString(),
      country: (json['country'] ?? 'IN').toString(),
      emergencyContact: json['emergency_contact']?.toString(),
      isInternational: json['is_international'] == true,
      isFamilyMember: json['is_family_member'] == true,
    );
  }
}

class UserProfileModel {
  final String id;
  final String email;
  final String phoneE164;
  final String fullName;
  final String avatarUrl;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final String country;
  final String timezone;
  final String language;
  final String preferredCurrency;
  final bool isInternational;
  final List<String> roles;
  final PatientProfileDetail? patientProfile;
  final List<String> fcmTokens;
  final String? createdAt;

  const UserProfileModel({
    required this.id,
    required this.email,
    required this.phoneE164,
    required this.fullName,
    this.avatarUrl = '',
    required this.isEmailVerified,
    required this.isPhoneVerified,
    required this.country,
    required this.timezone,
    required this.language,
    required this.preferredCurrency,
    required this.isInternational,
    required this.roles,
    this.patientProfile,
    required this.fcmTokens,
    this.createdAt,
  });

  String get countryDisplayName {
    switch (country.toUpperCase()) {
      case 'IN':
        return 'India';
      case 'AE':
        return 'UAE';
      case 'GB':
      case 'UK':
        return 'United Kingdom';
      case 'US':
        return 'United States';
      case 'AU':
        return 'Australia';
      case 'SG':
        return 'Singapore';
      default:
        return country.isEmpty ? 'India' : country;
    }
  }

  String get languageDisplayName {
    switch (language.toLowerCase()) {
      case 'en':
        return 'English';
      case 'ml':
        return 'Malayalam';
      case 'hi':
        return 'Hindi';
      case 'ta':
        return 'Tamil';
      default:
        return language.isEmpty ? 'English' : language;
    }
  }

  String get countryLanguageLabel => '$countryDisplayName · $languageDisplayName';

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final ppRaw = json['patient_profile'];
    final rolesRaw = json['roles'];
    final fcmRaw = json['fcm_tokens'];

    return UserProfileModel(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneE164: (json['phone_number'] ?? json['phone_e164'] ?? json['phone'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['name'] ?? '').toString(),
      avatarUrl: (json['avatar_url'] ?? '').toString().trim(),
      isEmailVerified: json['is_email_verified'] == true,
      isPhoneVerified: json['is_phone_verified'] == true,
      country: (json['country'] ?? 'IN').toString(),
      timezone: (json['timezone'] ?? 'Asia/Kolkata').toString(),
      language: (json['language'] ?? 'en').toString(),
      preferredCurrency: (json['preferred_currency'] ?? 'INR').toString(),
      isInternational: json['is_international'] == true,
      roles: rolesRaw is List ? rolesRaw.map((e) => e.toString()).toList() : const [],
      patientProfile: ppRaw is Map
          ? PatientProfileDetail.fromJson(Map<String, dynamic>.from(ppRaw))
          : null,
      fcmTokens:
          fcmRaw is List ? fcmRaw.map((e) => e.toString()).toList() : const [],
      createdAt: json['created_at']?.toString(),
    );
  }
}
