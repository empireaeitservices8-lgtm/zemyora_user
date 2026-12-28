class OtpRequestModel {
  final String detail;
  final String? expiresAt;
  final String? channel;
  final String? otp;

  const OtpRequestModel({
    required this.detail,
    this.expiresAt,
    this.channel,
    this.otp,
  });

  factory OtpRequestModel.fromJson(Map<String, dynamic> json) {
    return OtpRequestModel(
      detail: (json['detail'] ?? 'OTP sent successfully.').toString(),
      expiresAt: json['expires_at']?.toString(),
      channel: json['channel']?.toString(),
      otp: json['otp']?.toString(),
    );
  }
}
