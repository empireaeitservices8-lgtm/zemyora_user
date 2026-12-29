class LanguageOptionModel {
  final String code;
  final String name;
  final String nativeName;

  const LanguageOptionModel({
    required this.code,
    required this.name,
    this.nativeName = '',
  });

  factory LanguageOptionModel.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? '').toString().trim();
    return LanguageOptionModel(
      code: (json['code'] ?? 'en').toString().trim().toLowerCase(),
      name: name.isEmpty ? 'English' : name,
      nativeName: (json['native_name'] ?? name).toString().trim(),
    );
  }
}
