import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/doc/view/doctor_profile_screen.dart';
import 'package:zemyora/features/my_appointments/view/my_appointments_screen.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Doc Screen in the Doctor Consultation & Booking feature.
class DocScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;
  final bool isActive;

  const DocScreen({
    super.key,
    this.onSwitchTab,
    this.isActive = true,
  });

  @override
  State<DocScreen> createState() => _DocScreenState();
}

class _DocScreenState extends State<DocScreen> {
  late final DocViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DocViewModel(autoLoad: widget.isActive);
  }

  @override
  void didUpdateWidget(covariant DocScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _viewModel.loadDoctors();
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Performs open filter sheet action.
  void _openFilterSheet(BuildContext context) {
    _viewModel.startEditingFilters();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.42),
      builder: (_) {
        return ChangeNotifierProvider.value(
          value: _viewModel,
          child: const _FilterDoctorsSheet(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: ZemyoraBackground(
        child: SafeArea(
          top: false,
          bottom: false,
          child: Consumer<DocViewModel>(
            builder: (context, vm, _) {
              final doctors = vm.filteredDoctors;
              final activeFilters = vm.appliedFilter.activeFilterCount;

              return RefreshIndicator(
                color: ZemyoraColors.forestGreen,
                onRefresh: vm.loadDoctors,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 112.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top header bar
                    _DocTopBar(
                      onBack: () {
                        if (widget.onSwitchTab != null) {
                          widget.onSwitchTab!(0);
                        } else {
                          Navigator.maybePop(context);
                        }
                      },
                      onCalendarTap: () => Navigator.pushNamed(
                        context,
                        MyAppointmentsScreen.routeName,
                      ),
                    ),
                    SizedBox(height: 18.h),

                    // Title
                    Text(
                      'Find your Ayurveda doctor',
                      style: TextStyle(
                        fontSize: 21.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                        letterSpacing: -0.4,
                      ),
                    ),
                    SizedBox(height: 14.h),

                    // Search bar + Filter button
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: vm.searchController,
                            hint: 'Search doctors',
                            padding: EdgeInsets.zero,
                            fillColor: Colors.white.withValues(alpha: 0.94),
                            enableRoundedBorder: true,
                            borderRadius: 16.r,
                            enabledBorderColor: const Color(0xFFE5E8DF),
                            borderColor: ZemyoraColors.forestGreen,
                            onChanged: vm.onSearchChanged,
                            textStyle: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: ZemyoraColors.headingDark,
                            ),
                            hintStyle: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w400,
                              color: ZemyoraColors.mutedText
                                  .withValues(alpha: 0.8),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 13.h,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 0,
                              minHeight: 0,
                            ),
                            prefixPadding: EdgeInsets.only(
                              left: 14.w,
                              right: 8.w,
                            ),
                            prefixWidget: Icon(
                              Icons.search_rounded,
                              size: 20.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            SizedBox(
                              width: 48.w,
                              height: 48.h,
                              child: Material(
                                color: ZemyoraColors.forestGreen,
                                borderRadius: BorderRadius.circular(14.r),
                                child: InkWell(
                                  onTap: () => _openFilterSheet(context),
                                  borderRadius: BorderRadius.circular(14.r),
                                  child: Icon(
                                    Icons.tune_rounded,
                                    color: Colors.white,
                                    size: 22.sp,
                                  ),
                                ),
                              ),
                            ),
                            if (activeFilters > 0)
                              Positioned(
                                top: -5.h,
                                right: -5.w,
                                child: Container(
                                  width: 20.w,
                                  height: 20.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                      color: ZemyoraColors.forestGreen
                                          .withValues(alpha: 0.25),
                                      width: 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$activeFilters',
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 18.h),

                    // Available / Matching doctors + count
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          activeFilters > 0
                              ? 'Matching doctors'
                              : 'Available doctors',
                          style: TextStyle(
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        Text(
                          '${doctors.length} ${doctors.length == 1 ? 'result' : 'results'}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                    if (activeFilters > 0) ...[
                      SizedBox(height: 10.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: vm.activeFilterChips.map((chip) {
                                  return Container(
                                    margin: EdgeInsets.only(right: 8.w),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE4ECDA),
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          chip.value,
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w600,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        GestureDetector(
                                          onTap: () =>
                                              vm.removeFilterChip(chip.key),
                                          child: Icon(
                                            Icons.close_rounded,
                                            size: 14.sp,
                                            color: ZemyoraColors.bodyDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: vm.clearAppliedFiltersOnly,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 4.h,
                              ),
                              child: Text(
                                'Clear',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    SizedBox(height: 12.h),

                    // 2-Column Doctor Grid or Loading / Empty State
                    if (vm.isLoadingDoctors && doctors.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 64.h),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: ZemyoraColors.forestGreen,
                          ),
                        ),
                      )
                    else if (doctors.isEmpty)
                      _EmptyDoctorsState(onReset: vm.clearAllFilters)
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount: doctors.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 14.h,
                          childAspectRatio: 0.67,
                        ),
                        itemBuilder: (context, index) {
                          return _DoctorGridCard(
                            doctor: doctors[index],
                            onViewProfile: () {
                              Navigator.pushNamed(
                                context,
                                DoctorProfileScreen.routeName,
                                arguments: doctors[index],
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DocTopBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onCalendarTap;

  const _DocTopBar({
    required this.onBack,
    required this.onCalendarTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleIconButton(
          icon: Icons.arrow_back_rounded,
          onTap: onBack,
        ),
        Expanded(
          child: Text(
            'Find doctors',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
        ),
        _CircleIconButton(
          icon: Icons.calendar_today_outlined,
          iconSize: 18.sp,
          onTap: onCalendarTap,
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final double? iconSize;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: iconSize ?? 20.sp,
            color: ZemyoraColors.headingDark,
          ),
        ),
      ),
    );
  }
}

class _DoctorGridCard extends StatelessWidget {
  final DoctorModel doctor;
  final VoidCallback onViewProfile;

  const _DoctorGridCard({
    required this.doctor,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE7EAE1),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Doctor portrait photo (network or fallback)
            if (doctor.hasNetworkImage)
              Image.network(
                doctor.imageUrl,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => _DoctorImagePlaceholder(),
              )
            else
              _DoctorImagePlaceholder(),

            // Forest green gradient scrim on lower half
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      const Color(0xFF284333).withValues(alpha: 0.80),
                      const Color(0xFF1F3829).withValues(alpha: 0.96),
                    ],
                    stops: const [0.0, 0.40, 0.66, 1.0],
                  ),
                ),
              ),
            ),

            // Bottom overlay content
            Positioned(
              left: 10.w,
              right: 10.w,
              bottom: 10.h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Availability pill badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F6EE).withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6.w,
                          height: 6.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: doctor.availability == 'Today'
                                ? const Color(0xFF3E7B4E)
                                : const Color(0xFF6B8E6E),
                          ),
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          doctor.availability,
                          style: TextStyle(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w600,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    doctor.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    doctor.specialisation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.82),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          doctor.experienceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ),
                      Text(
                        doctor.feeLabel,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  SizedBox(
                    width: double.infinity,
                    height: 32.h,
                    child: Material(
                      color: const Color(0xFFF5F6EE),
                      borderRadius: BorderRadius.circular(16.r),
                      child: InkWell(
                        onTap: onViewProfile,
                        borderRadius: BorderRadius.circular(16.r),
                        child: Center(
                          child: Text(
                            'View profile',
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorImagePlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFDCE6CE),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        size: 56.sp,
        color: ZemyoraColors.forestGreen.withValues(alpha: 0.45),
      ),
    );
  }
}

class _EmptyDoctorsState extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyDoctorsState({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 36.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white, width: 1.1),
      ),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 38.sp,
            color: ZemyoraColors.mutedText,
          ),
          SizedBox(height: 10.h),
          Text(
            'No matching doctors found',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Try adjusting your search or filter options.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5.sp,
              color: ZemyoraColors.mutedText,
            ),
          ),
          SizedBox(height: 16.h),
          OutlinedButton(
            onPressed: onReset,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: ZemyoraColors.forestGreen),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
            child: Text(
              'Reset filters',
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: ZemyoraColors.forestGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterDoctorsSheet extends StatelessWidget {
  const _FilterDoctorsSheet();

  @override
  Widget build(BuildContext context) {
    return Consumer<DocViewModel>(
      builder: (context, vm, _) {
        final draft = vm.draftFilter;
        final count = vm.draftMatchingCount;

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF6F5EE),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 38.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: ZemyoraColors.inactiveDot,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Header + Close button
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Filter doctors',
                              style: TextStyle(
                                fontSize: 21.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                                letterSpacing: -0.4,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Choose your preferred consultation options.',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 34.w,
                            height: 34.w,
                            child: Icon(
                              Icons.close_rounded,
                              size: 18.sp,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),

                  _FilterSection(
                    title: 'Specialisation',
                    options: DocViewModel.specialisationOptions,
                    selected: draft.specialisation,
                    onSelect: vm.setDraftSpecialisation,
                  ),
                  SizedBox(height: 16.h),

                  _FilterSection(
                    title: 'Availability',
                    options: DocViewModel.availabilityOptions,
                    selected: draft.availability,
                    onSelect: vm.setDraftAvailability,
                  ),
                  SizedBox(height: 16.h),

                  _FilterSection(
                    title: 'Consultation fee',
                    options: DocViewModel.feeOptions,
                    selected: draft.consultationFee,
                    onSelect: vm.setDraftFee,
                  ),
                  SizedBox(height: 16.h),

                  _FilterSection(
                    title: 'Experience',
                    options: DocViewModel.experienceOptions,
                    selected: draft.experience,
                    onSelect: vm.setDraftExperience,
                  ),
                  SizedBox(height: 16.h),

                  _FilterSection(
                    title: 'Language',
                    options: DocViewModel.languageOptions,
                    selected: draft.language,
                    onSelect: vm.setDraftLanguage,
                  ),
                  SizedBox(height: 18.h),

                  Divider(
                    color: ZemyoraColors.inactiveDot.withValues(alpha: 0.7),
                    height: 1,
                  ),
                  SizedBox(height: 12.h),

                  Text(
                    draft.activeFilterLabel,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w500,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  Row(
                    children: [
                      SizedBox(
                        width: 112.w,
                        height: 48.h,
                        child: OutlinedButton(
                          onPressed: vm.resetDraftFilters,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: ZemyoraColors.forestGreen,
                              width: 1.1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            'Reset all',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: SizedBox(
                          height: 48.h,
                          child: Material(
                            color: ZemyoraColors.forestGreen,
                            borderRadius: BorderRadius.circular(24.r),
                            child: InkWell(
                              onTap: () {
                                vm.applyDraftFilters();
                                Navigator.pop(context);
                              },
                              borderRadius: BorderRadius.circular(24.r),
                              child: Center(
                                child: Text(
                                  'Show $count ${count == 1 ? 'doctor' : 'doctors'}',
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  const _FilterSection({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: ZemyoraColors.headingDark,
          ),
        ),
        SizedBox(height: 10.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: options.map((option) {
            final isSelected = option == selected;
            return GestureDetector(
              onTap: () => onSelect(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 9.h,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? ZemyoraColors.forestGreen : Colors.white,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSelected
                        ? ZemyoraColors.forestGreen
                        : const Color(0xFFE5E8DF),
                    width: 1,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w500,
                    color:
                        isSelected ? Colors.white : ZemyoraColors.headingDark,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
