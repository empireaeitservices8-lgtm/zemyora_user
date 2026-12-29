import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/my_appointments/view/prescription_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class PrescriptionsListScreen extends StatefulWidget {
  static const String routeName = '/prescriptions-list';

  const PrescriptionsListScreen({super.key});

  @override
  State<PrescriptionsListScreen> createState() =>
      _PrescriptionsListScreenState();
}

class _PrescriptionsListScreenState extends State<PrescriptionsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedPatient = 'Anaya Menon';
  String _query = '';

  final List<String> _patients = const ['Anaya Menon', 'Lakshmi Menon'];

  final List<Map<String, String>> _items = const [
    {
      'doctor': 'Dr. Meera Nair',
      'type': 'Video consultation',
      'date': '10 December 2026',
      'patient': 'Anaya Menon',
    },
    {
      'doctor': 'Dr. Meera Nair',
      'type': 'Follow-up consultation',
      'date': '20 December 2026',
      'patient': 'Anaya Menon',
    },
    {
      'doctor': 'Dr. Arjun Menon',
      'type': 'Audio consultation',
      'date': '02 December 2026',
      'patient': 'Lakshmi Menon',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _items.where((item) {
      final matchesPatient = item['patient'] == _selectedPatient;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item['doctor']!.toLowerCase().contains(q) ||
          item['type']!.toLowerCase().contains(q) ||
          item['date']!.toLowerCase().contains(q);
      return matchesPatient && matchesQuery;
    }).toList();

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Prescriptions'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Your prescriptions',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Prescriptions issued after your consultations.',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Search prescriptions',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide:
                              const BorderSide(color: Color(0xFFE3E8DC)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide:
                              const BorderSide(color: Color(0xFFE3E8DC)),
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    ZemyoraCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 4.h,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedPatient,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          items: _patients
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p,
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.person_outline_rounded,
                                        size: 18.sp,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                      SizedBox(width: 8.w),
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
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedPatient = val);
                            }
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ZemyoraSectionTitle(
                      title: 'Prescription history',
                      trailing: Text(
                        '${filtered.length} records',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    ...filtered.map(
                      (item) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: ZemyoraCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 42.w,
                                    height: 42.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE9EEDF),
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Icon(
                                      Icons.description_outlined,
                                      color: ZemyoraColors.forestGreen,
                                      size: 20.sp,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['doctor']!,
                                          style: TextStyle(
                                            fontSize: 14.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          '${item['type']} • ${item['date']}',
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
                              SizedBox(height: 12.h),
                              ZemyoraPrimaryButton(
                                label: 'View prescription',
                                onPressed: () {
                                  Navigator.of(context).pushNamed(
                                    PrescriptionScreen.routeName,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 14.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Your health records are private',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
