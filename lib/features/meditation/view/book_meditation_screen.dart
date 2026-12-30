import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/meditation_review_and_pay_screen.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_options_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Book Meditation Screen in the Meditation feature.
/// Uses APIs: GET /api/v1/yoga/live-sessions/{id}/booking-options/?session_format={GROUP|INDIVIDUAL}&date={YYYY-MM-DD}.
class BookMeditationScreen extends StatefulWidget {
  static const String routeName = '/book-meditation';

  final MeditationLiveSessionItem session;

  const BookMeditationScreen({
    super.key,
    required this.session,
  });

  @override
  State<BookMeditationScreen> createState() => _BookMeditationScreenState();
}

class _BookMeditationScreenState extends State<BookMeditationScreen> {
  final MeditationRepo _repo = MeditationRepo();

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
    _loadBookingOptions(
      sessionFormat: _selectedFormat,
      date: _parseInitialApiDate(widget.session.dateLabel),
    );
  }

  String? _parseInitialApiDate(String label) {
    try {
      final dt = DateFormat('EEE, d MMM yyyy').parse(label);
      return DateFormat('yyyy-MM-dd').format(dt);
    } catch (_) {
      return null;
    }
  }

  /// Fetches session types, dates, available time slots, and participants.
  Future<void> _loadBookingOptions({
    String? sessionFormat,
    String? date,
  }) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await _repo.getBookingOptions(
        sessionId: widget.session.id,
        sessionFormat: sessionFormat,
        date: date,
      );
      if (!mounted) return;

      final selectedTimeIndex =
          res.availableTimes.indexWhere((t) => t.isSelected);
      YogaParticipantOption? participant = _selectedParticipant;
      if (participant != null) {
        final match = res.participants.where(
          (p) => p.patientProfileId == participant!.patientProfileId,
        );
        participant = match.isNotEmpty ? match.first : null;
      }
      participant ??=
          res.participants.isNotEmpty ? res.participants.first : null;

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
    if (dt == null) return widget.session.dateLabel;
    return DateFormat('EEE, d MMM yyyy').format(dt);
  }

  String _formatShortDate(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return isoDate;
    return DateFormat('d MMM').format(dt);
  }

  int _parseFee(String formattedPrice, int fallback) {
    final digits = formattedPrice.replaceAll(RegExp(r'[^0-9.]'), '');
    final parsed = double.tryParse(digits);
    return parsed != null ? parsed.round() : fallback;
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    final slot = _activeSlot;
    final title = (options?.title.isNotEmpty == true)
        ? options!.title
        : widget.session.title;
    final instructor = (options?.instructorName.isNotEmpty == true)
        ? options!.instructorName
        : widget.session.instructor;
    final durationLabel = options != null
        ? '${options.durationMinutes} min'
        : widget.session.durationLabel;
    final feeText = slot?.formattedPrice ??
        options?.formattedPrice ??
        '₹${widget.session.feeInr}';
    final feeInr = slot != null && slot.priceInr > 0
        ? slot.priceInr
        : _parseFee(feeText, options?.priceInr ?? widget.session.feeInr);

    final dates = options?.dates ?? const <YogaDateOption>[];
    final availableTimes =
        options?.availableTimes ?? const <YogaTimeSlotOption>[];
    final participants =
        options?.participants ?? const <YogaParticipantOption>[];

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

    final slotDateStr = (slot?.date.isNotEmpty == true)
        ? slot!.date
        : (_selectedDate ?? '');
    final selectedSlotLabel = slot != null
        ? '${_formatShortDate(slotDateStr)} • ${slot.timeLabel}'
        : (slotDateStr.isNotEmpty
            ? '${_formatShortDate(slotDateStr)} • No slots'
            : 'No slots');

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Book meditation'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      ZemyoraCard(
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
                          final selected = _selectedFormat == type.value;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i < sessionTypes.length - 1 ? 10.w : 0,
                              ),
                              child: ZemyoraCard(
                                onTap: () {
                                  if (_selectedFormat != type.value) {
                                    setState(
                                        () => _selectedFormat = type.value);
                                    _loadBookingOptions(
                                      sessionFormat: type.value,
                                      date: _selectedDate,
                                    );
                                  }
                                },
                                color: selected
                                    ? const Color(0xFFE9EEDF)
                                    : Colors.white,
                                borderSide: BorderSide(
                                  color: selected
                                      ? ZemyoraColors.forestGreen
                                      : const Color(0xFFE3E8DC),
                                  width: selected ? 1.5 : 1,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      type.label,
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      type.subtitle,
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'Select date'),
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
                                        EdgeInsets.symmetric(vertical: 12.h),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? ZemyoraColors.forestGreen
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(14.r),
                                      border: Border.all(
                                        color: selected
                                            ? ZemyoraColors.forestGreen
                                            : const Color(0xFFE3E8DC),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      _formatShortDate(d.date),
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : ZemyoraColors.headingDark,
                                      ),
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
                              label: 'Session slot',
                              value: selectedSlotLabel,
                            ),
                            ZemyoraInfoRow(
                              label: 'Session fee',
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
                            final selectedSession = MeditationLiveSessionItem(
                              id: slot.sessionId.toString(),
                              title: title,
                              instructor: instructor,
                              dateLabel: _formatDateLabel(slotDateStr),
                              timeLabel: '${slot.timeLabel} IST',
                              durationLabel: durationLabel,
                              level: widget.session.level,
                              feeInr: feeInr,
                              description: widget.session.description,
                            );
                            Navigator.of(context).pushNamed(
                              MeditationReviewAndPayScreen.routeName,
                              arguments: MeditationBookingItem(
                                bookingId: slot.sessionId.toString(),
                                session: selectedSession,
                                sessionType: _sessionTypeLabel,
                                participant:
                                    _selectedParticipant?.fullName ?? 'Myself',
                                patientProfileId:
                                    _selectedParticipant?.patientProfileId,
                                status: MeditationBookingStatus.upcoming,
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
