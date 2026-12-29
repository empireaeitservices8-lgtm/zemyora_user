import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Notifications Screen in the Profile & Account Settings feature.
class NotificationsScreen extends StatefulWidget {
  static const String routeName = '/notifications';

  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<Map<String, dynamic>> _items = [
    {
      'title': 'Yoga class reminder',
      'subtitle': 'Gentle Morning Yoga starts in 15 minutes.',
      'time': 'Just now',
      'unread': true,
    },
    {
      'title': 'Follow-up reminder',
      'subtitle': 'Dr. Meera Nair recommended a follow-up.',
      'time': '2 hours ago',
      'unread': true,
    },
    {
      'title': 'Your prescription is ready',
      'subtitle': 'View your latest digital prescription.',
      'time': 'Yesterday',
      'unread': false,
    },
    {
      'title': 'Wellness programme reminder',
      'subtitle': 'Continue Day 3 of your 7-day journey.',
      'time': 'Yesterday',
      'unread': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Notifications'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    ZemyoraSectionTitle(
                      title: 'Today',
                      trailing: TextButton(
                        onPressed: () {
                          setState(() {
                            for (final item in _items) {
                              item['unread'] = false;
                            }
                          });
                        },
                        child: const Text('Mark all as read'),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    ..._items.map(
                      (item) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ZemyoraCard(
                          onTap: () => setState(() => item['unread'] = false),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40.w,
                                height: 40.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE9EEDF),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: const Icon(
                                  Icons.notifications_none_rounded,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['title'] as String,
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      item['subtitle'] as String,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      item['time'] as String,
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (item['unread'] == true)
                                Container(
                                  width: 8.w,
                                  height: 8.w,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                            ],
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
      ),
    );
  }
}
