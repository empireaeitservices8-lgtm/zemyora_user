import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_options_model.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/yoga_review_and_pay_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Book Yoga Class Screen in the Yoga feature.
/// Uses APIs: GET /api/v1/yoga/live-sessions/{id}/booking-options/.
class BookYogaClassScreen extends StatefulWidget {
  static const String routeName = '/book-yoga-class';

  final YogaLiveClassItem yogaClass;

  const BookYogaClassScreen({
    super.key,
    required this.yogaClass,
  });

  @override
  State<BookYogaClassScreen> createState() => _BookYogaClassScreenState();
}

class _BookYogaClassScreenState extends State<BookYogaClassScreen> {
  final YogaRepo _yogaRepo = YogaRepo();

  YogaBookingOptionsResponse? _options;
  String _selectedFormat = 'GROUP';
  String? _selectedDate;
  int _selectedTimeIdx = 0;
  YogaParticipantOption? _selectedParticipant;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBookingOptions();
  }

  /// Fetches session types, dates, available times, and participants in a single API call.
  Future<void> _loadBookingOptions({
    String? sessionFormat,
    String? date,
  }) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await _yogaRepo.getLiveSessionBookingOptions(
        sessionId: widget.yogaClass.id,
        sessionFormat: sessionFormat,
        date: date,
      );
      if (!mounted) return;

      final selectedTimeIndex = res.availableTimes.indexWhere((t) => t.isSelected);
      YogaParticipantOption? participant = _selectedParticipant;
      if (participant != null) {
        final match = res.participants.where(
          (p) => p.patientProfileId == participant!.patientProfileId,
        );
        participant = match.isNotEmpty ? match.first : null;
      }
      participant ??= res.participants.isNotEmpty ? res.participants.first : null;

      setState(() {
        _options = res;
        _selectedFormat = res.selectedSessionFormat;
        _selectedDate = res.selectedDate.isNotEmpty
            ? res.selectedDate
            : (res.dates.isNotEmpty ? res.dates.first.date : null);
        _selectedTimeIdx = selectedTimeIndex >= 0 ? selectedTimeIndex : 0;
        _selectedParticipant = participant;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load booking options.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  YogaTimeSlotOption? get _activeSlot {
    final times = _options?.availableTimes ?? const [];
    if (times.isEmpty || _selectedTimeIdx >= times.length) return null;
    return times[_selectedTimeIdx];
  }

  String get _sessionTypeLabel {
    final types = _options?.sessionTypes ?? const [];
    for (final t in types) {
      if (t.value == _selectedFormat) return t.label;
    }
    return _selectedFormat == 'GROUP' ? 'Group class' : 'Individual';
  }

  String _formatDateLabel(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return widget.yogaClass.dateLabel;
    return DateFormat('EEE, d MMM yyyy').format(dt);
  }

  String _formatShortDate(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return isoDate;
    return DateFormat('d MMM').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    final slot = _activeSlot;
    final title = (slot?.title.isNotEmpty == true)
        ? slot!.title
        : ((options?.title.isNotEmpty == true)
            ? options!.title
            : widget.yogaClass.title);
    final instructor = (options?.instructorName.isNotEmpty == true)
        ? options!.instructorName
        : widget.yogaClass.instructor;
    final durationLabel = slot != null
        ? '${slot.durationMinutes} min'
        : (options != null
            ? '${options.durationMinutes} min'
            : widget.yogaClass.durationLabel);
    final feeText = slot?.formattedPrice ??
        options?.formattedPrice ??
        '₹${widget.yogaClass.feeInr}';
    final feeInr = slot?.priceInr ?? options?.priceInr ?? widget.yogaClass.feeInr;

    final dates = options?.dates ?? const <YogaDateOption>[];
    final selectedDateObj = dates.isNotEmpty
        ? dates.firstWhere(
            (d) => d.date == _selectedDate,
            orElse: () => dates.first,
          )
        : null;
    final monthHeader = selectedDateObj?.monthLabel ?? '';
    final selectedSlotLabel = slot != null
        ? '${_formatShortDate(slot.date)} • ${slot.timeLabel}'
        : (_selectedDate != null
            ? '${_formatShortDate(_selectedDate!)} • No slots'
            : 'No slots');

    final sessionTypes = (options?.sessionTypes.isNotEmpty == true)
        ? options!.sessionTypes
        : const [
            YogaSessionTypeOption(
              value: 'GROUP',
              label: 'Group class',
              subtitle: 'Practice with others',
              isSelected: true,
            ),
            YogaSessionTypeOption(
              value: 'INDIVIDUAL',
              label: 'Individual',
              subtitle: '1-on-1 live session',
            ),
          ];

    final participants = options?.participants ?? const <YogaParticipantOption>[];
    final availableTimes = options?.availableTimes ?? const <YogaTimeSlotOption>[];

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Book yoga class'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      ZemyoraCard(
                        padding: EdgeInsets.all(12.w),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: Image.asset(
                                'assets/images/yoga_lotus_seated.jpg',
                                width: 48.w,
                                height: 48.w,
                                fit: BoxFit.cover,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  Text(
                                    '$instructor • $durationLabel',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_errorMessage != null && options == null) ...[
                        SizedBox(height: 14.h),
                        ZemyoraCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => _loadBookingOptions(
                                  sessionFormat: _selectedFormat,
                                  date: _selectedDate,
                                ),
                                child: const Text(
                                  'Retry',
                                  style: TextStyle(
                                    color: ZemyoraColors.forestGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'Session type'),
                      SizedBox(height: 8.h),
                      Row(
                        children: List.generate(sessionTypes.length, (i) {
                          final type = sessionTypes[i];
                          final isSelected = _selectedFormat == type.value;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i < sessionTypes.length - 1 ? 10.w : 0,
                              ),
                              child: _SelectableOptionCard(
                                title: type.label,
                                subtitle: type.subtitle,
                                selected: isSelected,
                                onTap: () {
                                  if (_selectedFormat != type.value) {
                                    setState(() => _selectedFormat = type.value);
                                    _loadBookingOptions(
                                      sessionFormat: type.value,
                                      date: _selectedDate,
                                    );
                                  }
                                },
                              ),
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: 16.h),
                      ZemyoraSectionTitle(
                        title: 'Select date',
                        trailing: Text(
                          monthHeader,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ZemyoraColors.mutedText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      if (dates.isNotEmpty)
                        Row(
                          children: List.generate(dates.length, (i) {
                            final d = dates[i];
                            final selected = _selectedDate == d.date;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: i < dates.length - 1 ? 8.w : 0,
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14.r),
                                  onTap: () {
                                    if (_selectedDate != d.date) {
                                      setState(() => _selectedDate = d.date);
                                      _loadBookingOptions(
                                        sessionFormat: _selectedFormat,
                                        date: d.date,
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 10.h),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? ZemyoraColors.forestGreen
                                          : Colors.white.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(14.r),
                                      border: Border.all(
                                        color: selected
                                            ? ZemyoraColors.forestGreen
                                            : const Color(0xFFE3E8DC),
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          d.day,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w800,
                                            color: selected
                                                ? Colors.white
                                                : ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        Text(
                                          d.weekday,
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            color: selected
                                                ? Colors.white70
                                                : ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'Available time'),
                      SizedBox(height: 8.h),
                      if (!_isLoading && availableTimes.isEmpty)
                        ZemyoraCard(
                          child: Text(
                            'No $_sessionTypeLabel slots available on this date.',
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: List.generate(availableTimes.length, (i) {
                            final t = availableTimes[i];
                            final selected = _selectedTimeIdx == i;
                            return ChoiceChip(
                              label: Text(t.timeLabel),
                              selected: selected,
                              selectedColor: ZemyoraColors.forestGreen,
                              backgroundColor: Colors.white,
                              checkmarkColor: Colors.white,
                              labelStyle: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : ZemyoraColors.headingDark,
                              ),
                              onSelected: t.isAvailable
                                  ? (_) => setState(() => _selectedTimeIdx = i)
                                  : null,
                            );
                          }),
                        ),
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'Participant'),
                      SizedBox(height: 8.h),
                      if (participants.isNotEmpty &&
                          _selectedParticipant != null)
                        ZemyoraCard(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 4.h,
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<YogaParticipantOption>(
                              value: _selectedParticipant,
                              isExpanded: true,
                              dropdownColor: const Color(0xFFFAF9F4),
                              borderRadius: BorderRadius.circular(16.r),
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: ZemyoraColors.mutedText,
                                size: 20.sp,
                              ),
                              items: participants
                                  .map(
                                    (p) => DropdownMenuItem(
                                      value: p,
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 14.r,
                                            backgroundColor:
                                                const Color(0xFFE9EEDF),
                                            child: Text(
                                              p.initials,
                                              style: TextStyle(
                                                fontSize: 10.sp,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    ZemyoraColors.forestGreen,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 10.w),
                                          Text(
                                            p.fullName,
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w600,
                                              color: ZemyoraColors.headingDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedParticipant = v);
                                }
                              },
                            ),
                          ),
                        ),
                      SizedBox(height: 14.h),
                      ZemyoraCard(
                        child: Column(
                          children: [
                            ZemyoraInfoRow(
                              label: 'Selected slot',
                              value: selectedSlotLabel,
                            ),
                            ZemyoraInfoRow(
                              label: 'Class fee',
                              value: feeText,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'Continue to payment',
                    onPressed: slot == null
                        ? null
                        : () {
                            final selectedClass = YogaLiveClassItem(
                              id: slot.sessionId.toString(),
                              title: title,
                              instructor: instructor,
                              dateLabel: _formatDateLabel(slot.date),
                              timeLabel: '${slot.timeLabel} IST',
                              durationLabel: '${slot.durationMinutes} min',
                              level: widget.yogaClass.level,
                              feeInr: feeInr,
                              description: widget.yogaClass.description,
                            );
                            Navigator.of(context).pushNamed(
                              YogaReviewAndPayScreen.routeName,
                              arguments: YogaBookingItem(
                                bookingId: slot.sessionId.toString(),
                                yogaClass: selectedClass,
                                sessionType: _sessionTypeLabel,
                                participant:
                                    _selectedParticipant?.fullName ?? 'Myself',
                                patientProfileId:
                                    _selectedParticipant?.patientProfileId,
                                status: YogaBookingStatus.upcoming,
                              ),
                            );
                          },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectableOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _SelectableOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZemyoraCard(
      onTap: onTap,
      color: selected ? const Color(0xFFE9EEDF) : Colors.white,
      borderSide: BorderSide(
        color: selected ? ZemyoraColors.forestGreen : const Color(0xFFE3E8DC),
        width: selected ? 1.5 : 1,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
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
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            size: 18.sp,
            color: selected
                ? ZemyoraColors.forestGreen
                : ZemyoraColors.mutedText,
          ),
        ],
      ),
    );
  }
}
