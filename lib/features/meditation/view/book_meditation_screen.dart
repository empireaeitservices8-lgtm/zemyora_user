import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_review_and_pay_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Book Meditation Screen in the Meditation feature.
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
  String _sessionType = 'Group class';
  int _selectedDateIdx = 0;
  int _selectedTimeIdx = 0;
  String _participant = 'Anaya Menon';

  final List<String> _dates = const ['25 Dec', '26 Dec', '27 Dec', '28 Dec'];
  final List<String> _times = const ['07:30 AM', '09:00 AM', '08:00 PM'];
  final List<String> _participants = const ['Anaya Menon', 'Lakshmi Menon'];

  @override
  Widget build(BuildContext context) {
    final fee = _sessionType == 'Group class' ? widget.session.feeInr : 399;

    return Scaffold(
      body: ZemyoraBackground(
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
                            widget.session.title,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          Text(
                            '${widget.session.instructor} • ${widget.session.durationLabel}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Session type'),
                    SizedBox(height: 8.h),
                    Row(
                      children: ['Group class', 'Individual'].map((type) {
                        final selected = _sessionType == type;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: type == 'Group class' ? 10.w : 0,
                            ),
                            child: ZemyoraCard(
                              onTap: () => setState(() => _sessionType = type),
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
                                    type,
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  Text(
                                    type == 'Group class'
                                        ? 'Practice with others'
                                        : '1-on-1 live session',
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
                      }).toList(),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Select date'),
                    SizedBox(height: 8.h),
                    Row(
                      children: List.generate(_dates.length, (i) {
                        final selected = _selectedDateIdx == i;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i < 3 ? 8.w : 0),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14.r),
                              onTap: () => setState(() => _selectedDateIdx = i),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 12.h),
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
                                  _dates[i],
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
                    Wrap(
                      spacing: 8.w,
                      children: List.generate(_times.length, (i) {
                        final selected = _selectedTimeIdx == i;
                        return ChoiceChip(
                          label: Text(_times[i]),
                          selected: selected,
                          selectedColor: ZemyoraColors.forestGreen,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : ZemyoraColors.headingDark,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedTimeIdx = i),
                        );
                      }),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Participant'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 4.h,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _participant,
                          isExpanded: true,
                          items: _participants
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _participant = v);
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
                            value:
                                '${_dates[_selectedDateIdx]} • ${_times[_selectedTimeIdx]}',
                          ),
                          ZemyoraInfoRow(
                            label: 'Session fee',
                            value: '₹$fee',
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
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      MeditationReviewAndPayScreen.routeName,
                      arguments: MeditationBookingItem(
                        bookingId: 'ZM-251226',
                        session: widget.session,
                        sessionType: _sessionType,
                        participant: _participant,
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
    );
  }
}
