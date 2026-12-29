import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/view/review_membership_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class MembershipScreen extends StatefulWidget {
  static const String routeName = '/membership';

  const MembershipScreen({super.key});

  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  String _selectedPlan = 'Monthly';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Membership'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Choose your membership',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _PlanCard(
                      title: 'Monthly membership',
                      price: '₹499 / month',
                      subtitle: 'Access to eligible recorded classes',
                      selected: _selectedPlan == 'Monthly',
                      onTap: () => setState(() => _selectedPlan = 'Monthly'),
                    ),
                    SizedBox(height: 10.h),
                    _PlanCard(
                      title: 'Yearly membership',
                      price: '₹4,999 / year',
                      subtitle: 'Save 2 months • Full recorded library',
                      selected: _selectedPlan == 'Yearly',
                      onTap: () => setState(() => _selectedPlan = 'Yearly'),
                    ),
                    SizedBox(height: 14.h),
                    const ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Membership benefits',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text('• Unlimited yoga & meditation recordings'),
                          SizedBox(height: 4),
                          Text('• Guided breathing programmes'),
                          SizedBox(height: 4),
                          Text('• Weekly wellness insights'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Continue to review',
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      ReviewMembershipScreen.routeName,
                      arguments: _selectedPlan,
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

class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.title,
    required this.price,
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
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  price,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w800,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          Radio<bool>(
            value: true,
            groupValue: selected,
            activeColor: ZemyoraColors.forestGreen,
            onChanged: (_) => onTap(),
          ),
        ],
      ),
    );
  }
}
