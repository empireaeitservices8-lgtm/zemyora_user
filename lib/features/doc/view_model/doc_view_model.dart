import 'package:flutter/material.dart';
import 'package:zemyora/providers/view_model.dart';

class DoctorModel {
  final String id;
  final String name;
  final String specialisation;
  final String availability; // 'Today' or 'Tomorrow'
  final int experienceYears;
  final int consultationFee;
  final List<String> languages;
  final String imageAsset;
  final String profileImageAsset;
  final String qualification;
  final String about;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialisation,
    required this.availability,
    required this.experienceYears,
    required this.consultationFee,
    required this.languages,
    required this.imageAsset,
    required this.profileImageAsset,
    this.qualification = 'BAMS',
    this.about =
        'Ayurveda consultations and personalised wellness guidance, with ongoing follow-ups.',
  });

  String get experienceLabel => '$experienceYears yrs experience';
  String get shortExperienceLabel => '$experienceYears years';
  String get languagesShortLabel => languages.take(2).join(' / ');
  String get feeLabel => '₹$consultationFee';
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

class DocViewModel extends ViewModel {
  final TextEditingController searchController = TextEditingController();

  static const List<String> specialisationOptions = [
    'All',
    'General Ayurveda',
    'Ayurveda physician',
    'Lifestyle care',
    'Wellness care',
  ];

  static const List<String> availabilityOptions = [
    'Any time',
    'Today',
    'Tomorrow',
  ];

  static const List<String> feeOptions = [
    'Any price',
    '₹500 or less',
    'Above ₹500',
  ];

  static const List<String> experienceOptions = [
    'Any',
    '5–10 years',
    'More than 10 yrs',
  ];

  static const List<String> languageOptions = [
    'Any',
    'English',
    'Malayalam',
    'Hindi',
    'Tamil',
  ];

  final List<DoctorModel> _allDoctors = const [
    DoctorModel(
      id: 'doc_1',
      name: 'Dr. Meera Nair',
      specialisation: 'Ayurveda physician',
      availability: 'Tomorrow',
      experienceYears: 12,
      consultationFee: 600,
      languages: ['English', 'Malayalam', 'Hindi'],
      imageAsset: 'assets/images/doc_meera.jpg',
      profileImageAsset: 'assets/images/doc_meera_cutout.png',
    ),
    DoctorModel(
      id: 'doc_2',
      name: 'Dr. Arjun Menon',
      specialisation: 'Lifestyle care',
      availability: 'Today',
      experienceYears: 8,
      consultationFee: 500,
      languages: ['English', 'Malayalam', 'Tamil'],
      imageAsset: 'assets/images/doc_arjun.jpg',
      profileImageAsset: 'assets/images/doc_arjun_cutout.png',
    ),
    DoctorModel(
      id: 'doc_3',
      name: 'Dr. Kavya Rao',
      specialisation: 'Wellness care',
      availability: 'Tomorrow',
      experienceYears: 10,
      consultationFee: 700,
      languages: ['English', 'Hindi', 'Tamil'],
      imageAsset: 'assets/images/doc_kavya.jpg',
      profileImageAsset: 'assets/images/doc_kavya_cutout.png',
    ),
    DoctorModel(
      id: 'doc_4',
      name: 'Dr. Nikhil Varma',
      specialisation: 'General Ayurveda',
      availability: 'Today',
      experienceYears: 6,
      consultationFee: 450,
      languages: ['English', 'Malayalam', 'Hindi'],
      imageAsset: 'assets/images/doc_nikhil.jpg',
      profileImageAsset: 'assets/images/doc_nikhil_cutout.png',
    ),
  ];

  String _searchQuery = '';
  DoctorFilterState _appliedFilter = const DoctorFilterState();
  DoctorFilterState _draftFilter = const DoctorFilterState();

  DoctorFilterState get appliedFilter => _appliedFilter;
  DoctorFilterState get draftFilter => _draftFilter;

  List<DoctorModel> get filteredDoctors => _applyCriteria(_appliedFilter);

  int get draftMatchingCount => _applyCriteria(_draftFilter).length;

  List<DoctorModel> _applyCriteria(DoctorFilterState filter) {
    final query = _searchQuery.trim().toLowerCase();
    return _allDoctors.where((doc) {
      if (query.isNotEmpty) {
        final matchesQuery = doc.name.toLowerCase().contains(query) ||
            doc.specialisation.toLowerCase().contains(query);
        if (!matchesQuery) return false;
      }

      if (filter.specialisation != 'All' &&
          doc.specialisation != filter.specialisation) {
        return false;
      }

      if (filter.availability != 'Any time' &&
          doc.availability != filter.availability) {
        return false;
      }

      if (filter.consultationFee == '₹500 or less' &&
          doc.consultationFee > 500) {
        return false;
      } else if (filter.consultationFee == 'Above ₹500' &&
          doc.consultationFee <= 500) {
        return false;
      }

      if (filter.experience == '5–10 years' &&
          (doc.experienceYears < 5 || doc.experienceYears > 10)) {
        return false;
      } else if (filter.experience == 'More than 10 yrs' &&
          doc.experienceYears <= 10) {
        return false;
      }

      if (filter.language != 'Any' &&
          !doc.languages.contains(filter.language)) {
        return false;
      }

      return true;
    }).toList();
  }

  void onSearchChanged(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void startEditingFilters() {
    _draftFilter = _appliedFilter;
    notifyListeners();
  }

  void setDraftSpecialisation(String value) {
    _draftFilter = _draftFilter.copyWith(specialisation: value);
    notifyListeners();
  }

  void setDraftAvailability(String value) {
    _draftFilter = _draftFilter.copyWith(availability: value);
    notifyListeners();
  }

  void setDraftFee(String value) {
    _draftFilter = _draftFilter.copyWith(consultationFee: value);
    notifyListeners();
  }

  void setDraftExperience(String value) {
    _draftFilter = _draftFilter.copyWith(experience: value);
    notifyListeners();
  }

  void setDraftLanguage(String value) {
    _draftFilter = _draftFilter.copyWith(language: value);
    notifyListeners();
  }

  void resetDraftFilters() {
    _draftFilter = const DoctorFilterState();
    notifyListeners();
  }

  void applyDraftFilters() {
    _appliedFilter = _draftFilter;
    notifyListeners();
  }

  void clearAllFilters() {
    _appliedFilter = const DoctorFilterState();
    _draftFilter = const DoctorFilterState();
    searchController.clear();
    _searchQuery = '';
    notifyListeners();
  }

  void clearAppliedFiltersOnly() {
    _appliedFilter = const DoctorFilterState();
    _draftFilter = const DoctorFilterState();
    notifyListeners();
  }

  void removeFilterChip(String chipType) {
    switch (chipType) {
      case 'specialisation':
        _appliedFilter = _appliedFilter.copyWith(specialisation: 'All');
        break;
      case 'availability':
        _appliedFilter = _appliedFilter.copyWith(availability: 'Any time');
        break;
      case 'fee':
        _appliedFilter = _appliedFilter.copyWith(consultationFee: 'Any price');
        break;
      case 'experience':
        _appliedFilter = _appliedFilter.copyWith(experience: 'Any');
        break;
      case 'language':
        _appliedFilter = _appliedFilter.copyWith(language: 'Any');
        break;
    }
    _draftFilter = _appliedFilter;
    notifyListeners();
  }

  List<MapEntry<String, String>> get activeFilterChips {
    final chips = <MapEntry<String, String>>[];
    if (_appliedFilter.specialisation != 'All') {
      chips.add(MapEntry('specialisation', _appliedFilter.specialisation));
    }
    if (_appliedFilter.availability != 'Any time') {
      chips.add(MapEntry('availability', _appliedFilter.availability));
    }
    if (_appliedFilter.consultationFee != 'Any price') {
      chips.add(MapEntry('fee', _appliedFilter.consultationFee));
    }
    if (_appliedFilter.experience != 'Any') {
      chips.add(MapEntry('experience', _appliedFilter.experience));
    }
    if (_appliedFilter.language != 'Any') {
      chips.add(MapEntry('language', _appliedFilter.language));
    }
    return chips;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
