import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/doc/model/doctor_model.dart';
import 'package:zemyora/features/doc/repo/doc_repo.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';

export 'package:zemyora/features/doc/model/doctor_model.dart';

/// ViewModel for Doc View Model in the Doctor Consultation & Booking feature.
/// Uses APIs: GET /api/v1/doctors/.
class DocViewModel extends ViewModel {
  final DocRepo _repo = DocRepo();
  final TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;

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

  List<DoctorModel> _allDoctors = [];
  List<DoctorModel> _unfilteredDoctors = [];
  bool _isLoadingDoctors = false;
  String? _errorMessage;
  String _searchQuery = '';
  DoctorFilterState _appliedFilter = const DoctorFilterState();
  DoctorFilterState _draftFilter = const DoctorFilterState();

  DocViewModel({bool autoLoad = true}) {
    if (autoLoad) {
      loadDoctors();
    }
  }

  bool get isLoadingDoctors => _isLoadingDoctors;
  String? get errorMessage => _errorMessage;
  DoctorFilterState get appliedFilter => _appliedFilter;
  DoctorFilterState get draftFilter => _draftFilter;

  List<DoctorModel> get filteredDoctors {
    if (_appliedFilter.consultationFee == 'Above ₹500') {
      return _allDoctors.where((doc) => doc.consultationFee > 500).toList();
    }
    return List.unmodifiable(_allDoctors);
  }

  int get draftMatchingCount =>
      _applyCriteria(_draftFilter, source: _unfilteredDoctors.isNotEmpty ? _unfilteredDoctors : _allDoctors).length;

  /// Handles loadDoctors by calling GET /api/v1/doctors/.
  Future<void> loadDoctors() async {
    _isLoadingDoctors = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? expParam;
      if (_appliedFilter.experience == 'More than 10 yrs') {
        expParam = 'gt_10';
      } else if (_appliedFilter.experience == '5–10 years') {
        expParam = '5_10';
      }

      _allDoctors = await _repo.getDoctors(
        search: _searchQuery,
        specialisation: _appliedFilter.specialisation,
        availability: _appliedFilter.availability,
        maxFee: _appliedFilter.consultationFee == '₹500 or less' ? 500 : null,
        experience: expParam,
        language: _appliedFilter.language,
      );
      if (_searchQuery.trim().isEmpty && _appliedFilter.activeFilterCount == 0) {
        _unfilteredDoctors = List<DoctorModel>.from(_allDoctors);
      }
    } catch (e) {
      _errorMessage = ApiHelper.extractError(
        e,
        fallback: 'Unable to load doctors.',
      );
      debugPrint('DocViewModel.loadDoctors error: $_errorMessage');
    } finally {
      _isLoadingDoctors = false;
      notifyListeners();
    }
  }

  List<DoctorModel> _applyCriteria(
    DoctorFilterState filter, {
    List<DoctorModel>? source,
  }) {
    final query = _searchQuery.trim().toLowerCase();
    final list = source ?? _allDoctors;
    return list.where((doc) {
      if (query.isNotEmpty) {
        final matchesQuery = doc.name.toLowerCase().contains(query) ||
            doc.specialisation.toLowerCase().contains(query);
        if (!matchesQuery) return false;
      }

      if (filter.specialisation != 'All' &&
          doc.specialisation.toLowerCase() !=
              filter.specialisation.toLowerCase()) {
        return false;
      }

      if (filter.availability != 'Any time' &&
          !doc.availability
              .toLowerCase()
              .contains(filter.availability.toLowerCase())) {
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
          !doc.languages
              .any((l) => l.toLowerCase() == filter.language.toLowerCase())) {
        return false;
      }

      return true;
    }).toList();
  }

  /// Handles user action: on search changed.
  void onSearchChanged(String value) {
    _searchQuery = value;
    notifyListeners();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), loadDoctors);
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
    loadDoctors();
  }

  void clearAllFilters() {
    _appliedFilter = const DoctorFilterState();
    _draftFilter = const DoctorFilterState();
    searchController.clear();
    _searchQuery = '';
    loadDoctors();
  }

  void clearAppliedFiltersOnly() {
    _appliedFilter = const DoctorFilterState();
    _draftFilter = const DoctorFilterState();
    loadDoctors();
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
    loadDoctors();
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
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }
}
