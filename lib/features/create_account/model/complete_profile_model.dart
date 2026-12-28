class CountryOption {
  final String name;
  final String dialCode;
  final String isoCode;
  final String timezone;
  final String currency;

  const CountryOption({
    required this.name,
    required this.dialCode,
    required this.isoCode,
    required this.timezone,
    required this.currency,
  });
}

class CreateAccountParams {
  final String? dialCode;
  final String? mobileNumber;
  final String? registrationToken;
  final String? identifier;
  final String? country;

  const CreateAccountParams({
    this.dialCode,
    this.mobileNumber,
    this.registrationToken,
    this.identifier,
    this.country,
  });
}

class CompleteProfileModel {
  final String? accessToken;
  final String? refreshToken;
  final Map<String, dynamic>? user;

  const CompleteProfileModel({
    this.accessToken,
    this.refreshToken,
    this.user,
  });

  factory CompleteProfileModel.fromJson(Map<String, dynamic> json) {
    final tokensMap = json['tokens'] is Map
        ? Map<String, dynamic>.from(json['tokens'] as Map)
        : null;
    final access = (tokensMap?['access'] ??
            tokensMap?['access_token'] ??
            json['access'] ??
            json['access_token'] ??
            json['token'])
        ?.toString();
    final refresh = (tokensMap?['refresh'] ??
            tokensMap?['refresh_token'] ??
            json['refresh'] ??
            json['refresh_token'])
        ?.toString();
    return CompleteProfileModel(
      accessToken: access,
      refreshToken: refresh,
      user: json['user'] is Map
          ? Map<String, dynamic>.from(json['user'] as Map)
          : null,
    );
  }
}
