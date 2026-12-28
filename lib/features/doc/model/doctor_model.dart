import 'package:zemyora/helpers/url_helpers.dart';

enum ConsultationType { video, audio }

class DoctorModel {
  final String id;
  final String? doctorUserId;
  final String name;
  final String specialisation;
  final String availability;
  final int experienceYears;
  final int consultationFee;
  final String currencySymbol;
  final List<String> languages;
  final String imageUrl;
  final String qualification;
  final String about;

  const DoctorModel({
    required this.id,
    this.doctorUserId,
    required this.name,
    required this.specialisation,
    required this.availability,
    required this.experienceYears,
    required this.consultationFee,
    this.currencySymbol = '₹',
    required this.languages,
    required this.imageUrl,
    this.qualification = 'BAMS',
    this.about = '',
  });

  String get imageAsset => imageUrl;
  String get profileImageAsset => imageUrl;
  bool get hasNetworkImage =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

  String get experienceLabel => '$experienceYears yrs experience';
  String get shortExperienceLabel => '$experienceYears years';
  String get languagesShortLabel =>
      languages.isEmpty ? 'English' : languages.take(2).join(' / ');
  String get feeLabel => '$currencySymbol$consultationFee';

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : null;

    final rawName = (json['full_name'] ??
            json['name'] ??
            json['doctor_name'] ??
            user?['full_name'] ??
            'Doctor')
        .toString();

    final rawSpec = (json['specialisation'] ??
            json['specialization'] ??
            json['specialty'] ??
            'Ayurveda physician')
        .toString();

    final rawAvail = (json['availability_label'] ??
            json['availability'] ??
            json['next_available'] ??
            'Available')
        .toString();

    final rawExp = json['experience_years'] ??
        json['years_of_experience'] ??
        json['experience'] ??
        0;
    final exp = rawExp is num
        ? rawExp.toInt()
        : int.tryParse(rawExp.toString().replaceAll(RegExp(r'\D'), '')) ?? 0;

    final rawFee = json['display_fee'] ??
        json['consultation_fee'] ??
        json['fee_inr'] ??
        json['fee'] ??
        0;
    final fee = rawFee is num
        ? rawFee.round()
        : double.tryParse(rawFee.toString())?.round() ?? 0;

    final rawLangs = json['languages'];
    List<String> langs = [];
    if (rawLangs is List) {
      langs = rawLangs
          .map((e) => e is Map
              ? (e['name'] ?? e['label'] ?? '').toString()
              : e.toString())
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (rawLangs is String && rawLangs.isNotEmpty) {
      langs = rawLangs.split(',').map((e) => e.trim()).toList();
    }

    String img = (json['profile_image'] ??
            json['avatar_url'] ??
            json['photo_url'] ??
            json['image'] ??
            user?['avatar_url'] ??
            '')
        .toString()
        .trim();
    if (img.isNotEmpty && !img.startsWith('http')) {
      final base = UrlHelpers.baseURL.endsWith('/')
          ? UrlHelpers.baseURL.substring(0, UrlHelpers.baseURL.length - 1)
          : UrlHelpers.baseURL;
      img = img.startsWith('/') ? '$base$img' : '$base/$img';
    }

    final rawQual = (json['qualification'] ??
            json['qualifications'] ??
            json['degree'] ??
            'BAMS')
        .toString();

    final rawAbout = (json['about'] ??
            json['bio'] ??
            json['description'] ??
            'Ayurveda consultations and personalised wellness guidance.')
        .toString();

    return DoctorModel(
      id: (json['id'] ?? '').toString(),
      doctorUserId: (json['doctor_user_id'] ?? user?['id'])?.toString(),
      name: rawName,
      specialisation: rawSpec,
      availability: rawAvail,
      experienceYears: exp,
      consultationFee: fee,
      languages: langs.isEmpty ? const ['English'] : langs,
      imageUrl: img,
      qualification: rawQual,
      about: rawAbout,
    );
  }
}

class DoctorFilterState {
  final String specialisation;
  final String availability;
  final String consultationFee;
  final String experience;
  final String language;

  const DoctorFilterState({
    this.specialisation = 'All',
    this.availability = 'Any time',
    this.consultationFee = 'Any price',
    this.experience = 'Any',
    this.language = 'Any',
  });

  int get activeFilterCount {
    int count = 0;
    if (specialisation != 'All') count++;
    if (availability != 'Any time') count++;
    if (consultationFee != 'Any price') count++;
    if (experience != 'Any') count++;
    if (language != 'Any') count++;
    return count;
  }

  String get activeFilterLabel {
    final count = activeFilterCount;
    if (count == 0) return 'No filters selected';
    if (count == 1) return '1 filter selected';
    return '$count filters selected';
  }

  DoctorFilterState copyWith({
    String? specialisation,
    String? availability,
    String? consultationFee,
    String? experience,
    String? language,
  }) {
    return DoctorFilterState(
      specialisation: specialisation ?? this.specialisation,
      availability: availability ?? this.availability,
      consultationFee: consultationFee ?? this.consultationFee,
      experience: experience ?? this.experience,
      language: language ?? this.language,
    );
  }
}
