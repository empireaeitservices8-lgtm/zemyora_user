class OtpVerificationParams {
  final bool isEmail;
  final String target;
  final String? dialCode;
  final String? mobileNumber;
  final String? country;
  final String? expiresAt;
  final String? devOtp;

  const OtpVerificationParams({
    required this.isEmail,
    required this.target,
    this.dialCode,
    this.mobileNumber,
    this.country,
    this.expiresAt,
    this.devOtp,
  });
}

class OtpVerifyModel {
  final bool isAlreadyRegistered;
  final String? registrationToken;
  final String? identifier;
  final String? channel;
  final Map<String, dynamic>? tokens;
  final Map<String, dynamic>? user;

  const OtpVerifyModel({
    required this.isAlreadyRegistered,
    this.registrationToken,
    this.identifier,
    this.channel,
    this.tokens,
    this.user,
  });

  factory OtpVerifyModel.fromJson(Map<String, dynamic> json) {
    return OtpVerifyModel(
      isAlreadyRegistered: json['is_already_registered'] == true,
      registrationToken: json['registration_token']?.toString(),
      identifier: json['identifier']?.toString(),
      channel: json['channel']?.toString(),
      tokens: json['tokens'] is Map
          ? Map<String, dynamic>.from(json['tokens'] as Map)
          : null,
      user: json['user'] is Map
          ? Map<String, dynamic>.from(json['user'] as Map)
          : null,
    );
  }
}
