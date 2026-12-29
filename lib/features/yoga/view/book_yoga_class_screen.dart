import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/yoga_review_and_pay_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Book Yoga Class Screen in the Yoga feature.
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
  String _sessionType = 'Group class';
  int _selectedDateIdx = 0;
  int _selectedTimeIdx = 0;
  String _participant = 'Anaya Menon';

  final List<Map<String, String>> _dates = const [
    {'day': '25', 'label': 'Fri'},
    {'day': '26', 'label': 'Sat'},
    {'day': '27', 'label': 'Sun'},
    {'day': '28', 'label': 'Mon'},
    {'day': '29', 'label': 'Tue'},
  ];
  final List<String> _times = const ['07:00 AM', '09:00 AM', '05:30 PM'];
  final List<String> _participants = const ['Anaya Menon', 'Lakshmi Menon'];

  @override
  Widget build(BuildContext context) {
    final fee =
        _sessionType == 'Group class' ? widget.yogaClass.feeInr : 499;

    return Scaffold(
      body: ZemyoraBackground(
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
                                  widget.yogaClass.title,
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  '${widget.yogaClass.instructor} • ${widget.yogaClass.durationLabel}',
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
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Session type'),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Expanded(
                          child: _SelectableOptionCard(
                            title: 'Group class',
                            subtitle: 'Practice with others',
                            selected: _sessionType == 'Group class',
                            onTap: () =>
                                setState(() => _sessionType = 'Group class'),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _SelectableOptionCard(
                            title: 'Individual',
                            subtitle: '1-on-1 live session',
                            selected: _sessionType == 'Individual',
                            onTap: () =>
                                setState(() => _sessionType = 'Individual'),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    ZemyoraSectionTitle(
                      title: 'Select date',
                      trailing: Text(
                        'December 2026',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ZemyoraColors.mutedText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: List.generate(_dates.length, (i) {
                        final selected = _selectedDateIdx == i;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i < 4 ? 8.w : 0),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14.r),
                              onTap: () => setState(() => _selectedDateIdx = i),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 10.h),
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
                                      _dates[i]['day']!,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w800,
                                        color: selected
                                            ? Colors.white
                                            : ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      _dates[i]['label']!,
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
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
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
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 14.r,
                                        backgroundColor:
                                            const Color(0xFFE9EEDF),
                                        child: Text(
                                          p
                                              .split(' ')
                                              .map((e) => e[0])
                                              .take(2)
                                              .join(),
                                          style: TextStyle(
                                            fontSize: 10.sp,
                                            fontWeight: FontWeight.w800,
                                            color: ZemyoraColors.forestGreen,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Text(
                                        p,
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
                            label: 'Selected slot',
                            value:
                                '${_dates[_selectedDateIdx]['day']} Dec • ${_times[_selectedTimeIdx]}',
                          ),
                          ZemyoraInfoRow(
                            label: 'Class fee',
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
                      YogaReviewAndPayScreen.routeName,
                      arguments: YogaBookingItem(
                        bookingId: 'ZY-251226',
                        yogaClass: widget.yogaClass,
                        sessionType: _sessionType,
                        participant: _participant,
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
