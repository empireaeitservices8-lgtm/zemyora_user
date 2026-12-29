import 'package:zemyora/features/audio_call/view/audio_waiting_screen.dart';
import 'package:zemyora/features/audio_call/view/live_audio_call_screen.dart';
import 'package:zemyora/features/audio_call/view_model/audio_waiting_view_model.dart';
import 'package:zemyora/features/audio_call/view_model/live_audio_call_view_model.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/breathing/view/breathing_exercise_completed_screen.dart';
import 'package:zemyora/features/breathing/view/breathing_exercise_details_screen.dart';
import 'package:zemyora/features/breathing/view/breathing_exercises_screen.dart';
import 'package:zemyora/features/breathing/view/guided_breathing_screen.dart';
import 'package:zemyora/features/create_account/view/create_account_screen.dart';
import 'package:zemyora/features/create_account/view_model/create_account_view_model.dart';
import 'package:zemyora/features/doc/view/add_family_member_screen.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/book_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/join_live_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/live_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/live_meditation_session_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_booking_cancelled_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_booking_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_cancelled_booking_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_completed_class_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_home_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_payment_success_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_player_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_practice_completed_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_recording_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_review_and_pay_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_session_completed_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_session_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_viewing_history_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_waiting_room_screen.dart';
import 'package:zemyora/features/meditation/view/my_meditation_sessions_screen.dart';
import 'package:zemyora/features/meditation/view/recorded_meditation_screen.dart';
import 'package:zemyora/features/my_appointments/view/appointment_details_screen.dart';
import 'package:zemyora/features/my_appointments/view/book_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/cancel_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/cancellation_details_screen.dart';
import 'package:zemyora/features/my_appointments/view/completed_details_screen.dart';
import 'package:zemyora/features/my_appointments/view/consultation_ended_screen.dart';
import 'package:zemyora/features/my_appointments/view/follow_up_consultation_screen.dart';
import 'package:zemyora/features/my_appointments/view/join_consultation_screen.dart';
import 'package:zemyora/features/my_appointments/view/prescription_screen.dart';
import 'package:zemyora/features/my_appointments/view/prescriptions_list_screen.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_success_screen.dart';
import 'package:zemyora/features/my_appointments/view/treatment_plan_screen.dart';
import 'package:zemyora/features/profile/model/membership_model.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/view/edit_family_member_screen.dart';
import 'package:zemyora/features/profile/view/edit_medical_history_screen.dart';
import 'package:zemyora/features/profile/view/edit_profile_screen.dart';
import 'package:zemyora/features/profile/view/family_member_details_screen.dart';
import 'package:zemyora/features/profile/view/family_members_screen.dart';
import 'package:zemyora/features/profile/view/health_records_screen.dart';
import 'package:zemyora/features/profile/view/help_and_support_screen.dart';
import 'package:zemyora/features/profile/view/language_screen.dart';
import 'package:zemyora/features/profile/view/medical_history_screen.dart';
import 'package:zemyora/features/profile/view/membership_payment_success_screen.dart';
import 'package:zemyora/features/profile/view/membership_screen.dart';
import 'package:zemyora/features/profile/view/my_membership_screen.dart';
import 'package:zemyora/features/profile/view/notifications_screen.dart';
import 'package:zemyora/features/profile/view/payment_details_screen.dart';
import 'package:zemyora/features/profile/view/payment_history_screen.dart';
import 'package:zemyora/features/profile/view/refer_and_earn_screen.dart';
import 'package:zemyora/features/profile/view/report_details_screen.dart';
import 'package:zemyora/features/profile/view/review_membership_screen.dart';
import 'package:zemyora/features/profile/view/support_request_submitted_screen.dart';
import 'package:zemyora/features/profile/view/upload_report_screen.dart';
import 'package:zemyora/features/wellness/view/daily_practice_screen.dart';
import 'package:zemyora/features/wellness/view/daily_routine_screen.dart';
import 'package:zemyora/features/wellness/view/log_weight_screen.dart';
import 'package:zemyora/features/wellness/view/my_programme_screen.dart';
import 'package:zemyora/features/wellness/view/personalised_diet_plan_screen.dart';
import 'package:zemyora/features/wellness/view/prakriti_assessment_intro_screen.dart';
import 'package:zemyora/features/wellness/view/prakriti_assessment_questions_screen.dart';
import 'package:zemyora/features/wellness/view/prakriti_assessment_result_screen.dart';
import 'package:zemyora/features/wellness/view/programme_progress_screen.dart';
import 'package:zemyora/features/wellness/view/weekly_wellness_report_screen.dart';
import 'package:zemyora/features/wellness/view/wellness_progress_screen.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/book_yoga_class_screen.dart';
import 'package:zemyora/features/yoga/view/instructor_profile_screen.dart';
import 'package:zemyora/features/yoga/view/join_live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/live_yoga_session_screen.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/recorded_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_booking_cancelled_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_booking_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_cancelled_booking_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_completed_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_recording_player_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_completed_class_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_dashboard_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_payment_success_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_recording_completed_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_recording_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_review_and_pay_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_viewing_history_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_waiting_room_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/consultation_ended_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/reschedule_success_view_model.dart';
import 'package:zemyora/features/doc/view/booking_success_screen.dart';
import 'package:zemyora/features/doc/view/doctor_profile_screen.dart';
import 'package:zemyora/features/my_appointments/view/my_appointments_screen.dart';
import 'package:zemyora/features/doc/view/review_and_pay_screen.dart';
import 'package:zemyora/features/doc/view/select_patient_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/features/doc/view_model/booking_success_view_model.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/features/doc/view_model/review_and_pay_view_model.dart';
import 'package:zemyora/features/doc/view_model/select_patient_view_model.dart';
import 'package:zemyora/features/get_started/view/get_started_screen.dart';
import 'package:zemyora/features/login/view/login_screen.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/features/onboarding/view/onboarding_screen.dart';
import 'package:zemyora/features/otp_verification/view/otp_verification_screen.dart';
import 'package:zemyora/features/otp_verification/view_model/otp_verification_view_model.dart';
import 'package:zemyora/features/splashscreen/view/splashscreen.dart';
import 'package:zemyora/features/video_call/view/live_video_call_screen.dart';
import 'package:zemyora/features/video_call/view/waiting_for_doctor_screen.dart';
import 'package:zemyora/features/video_call/view_model/live_video_call_view_model.dart';
import 'package:zemyora/features/video_call/view_model/waiting_for_doctor_view_model.dart';
import 'package:zemyora/utils/connection_failed_screen.dart';
import 'package:flutter/material.dart';

Map<String, Widget Function(BuildContext context)> appRoutes() => {
      SplashScreen.routeName: (context) => const SplashScreen(),
      OnboardingScreen.routeName: (context) => const OnboardingScreen(),
      GetStartedScreen.routeName: (context) => const GetStartedScreen(),
      LoginScreen.routeName: (context) => const LoginScreen(),
      MainPageScreen.routeName: (context) => const MainPageScreen(),
      AddFamilyMemberScreen.routeName: (context) =>
          const AddFamilyMemberScreen(),
      PrescriptionsListScreen.routeName: (context) =>
          const PrescriptionsListScreen(),
      FollowUpConsultationScreen.routeName: (context) =>
          const FollowUpConsultationScreen(),
      BreathingExercisesScreen.routeName: (context) =>
          const BreathingExercisesScreen(),
      LiveYogaScreen.routeName: (context) => const LiveYogaScreen(),
      YogaDashboardScreen.routeName: (context) => const YogaDashboardScreen(),
      RecordedYogaClassesScreen.routeName: (context) =>
          const RecordedYogaClassesScreen(),
      YogaViewingHistoryScreen.routeName: (context) =>
          const YogaViewingHistoryScreen(),
      MeditationHomeScreen.routeName: (context) => const MeditationHomeScreen(),
      LiveMeditationScreen.routeName: (context) => const LiveMeditationScreen(),
      RecordedMeditationScreen.routeName: (context) =>
          const RecordedMeditationScreen(),
      MeditationViewingHistoryScreen.routeName: (context) =>
          const MeditationViewingHistoryScreen(),
      MyProgrammeScreen.routeName: (context) => const MyProgrammeScreen(),
      DailyPracticeScreen.routeName: (context) => const DailyPracticeScreen(),
      ProgrammeProgressScreen.routeName: (context) =>
          const ProgrammeProgressScreen(),
      WeeklyWellnessReportScreen.routeName: (context) =>
          const WeeklyWellnessReportScreen(),
      WellnessProgressScreen.routeName: (context) =>
          const WellnessProgressScreen(),
      LogWeightScreen.routeName: (context) => const LogWeightScreen(),
      DailyRoutineScreen.routeName: (context) => const DailyRoutineScreen(),
      PersonalisedDietPlanScreen.routeName: (context) =>
          const PersonalisedDietPlanScreen(),
      PrakritiAssessmentIntroScreen.routeName: (context) =>
          const PrakritiAssessmentIntroScreen(),
      PrakritiAssessmentQuestionsScreen.routeName: (context) =>
          const PrakritiAssessmentQuestionsScreen(),
      PrakritiAssessmentResultScreen.routeName: (context) =>
          const PrakritiAssessmentResultScreen(),
      EditProfileScreen.routeName: (context) => const EditProfileScreen(),
      FamilyMembersScreen.routeName: (context) => const FamilyMembersScreen(),
      MedicalHistoryScreen.routeName: (context) => const MedicalHistoryScreen(),
      EditMedicalHistoryScreen.routeName: (context) =>
          const EditMedicalHistoryScreen(),
      HealthRecordsScreen.routeName: (context) => const HealthRecordsScreen(),
      UploadReportScreen.routeName: (context) => const UploadReportScreen(),
      MembershipScreen.routeName: (context) => const MembershipScreen(),
      MyMembershipScreen.routeName: (context) => const MyMembershipScreen(),
      PaymentHistoryScreen.routeName: (context) => const PaymentHistoryScreen(),
      ReferAndEarnScreen.routeName: (context) => const ReferAndEarnScreen(),
      NotificationsScreen.routeName: (context) => const NotificationsScreen(),
      LanguageScreen.routeName: (context) => const LanguageScreen(),
      HelpAndSupportScreen.routeName: (context) => const HelpAndSupportScreen(),
      SupportRequestSubmittedScreen.routeName: (context) =>
          const SupportRequestSubmittedScreen(),
    };

Widget? _getScreen(RouteSettings settings) {
  switch (settings.name) {
    case ConnectionFailedScreen.routeName:
      ConnectionFailedScreenParams params =
          settings.arguments as ConnectionFailedScreenParams;
      return ConnectionFailedScreen(param: params);
    case CreateAccountScreen.routeName:
      final params = settings.arguments as CreateAccountParams?;
      return CreateAccountScreen(params: params);
    case OtpVerificationScreen.routeName:
      final params = settings.arguments as OtpVerificationParams? ??
          const OtpVerificationParams(isEmail: false, target: '');
      return OtpVerificationScreen(params: params);
    case DoctorProfileScreen.routeName:
      final doctor = settings.arguments as DoctorModel;
      return DoctorProfileScreen(doctor: doctor);
    case BookAppointmentScreen.routeName:
      final params = settings.arguments as BookAppointmentParams;
      return BookAppointmentScreen(params: params);
    case SelectPatientScreen.routeName:
      final params = settings.arguments as SelectPatientParams;
      return SelectPatientScreen(params: params);
    case ReviewAndPayScreen.routeName:
      final params = settings.arguments as ReviewAndPayParams;
      return ReviewAndPayScreen(params: params);
    case BookingSuccessScreen.routeName:
      final params = settings.arguments as BookingSuccessParams;
      return BookingSuccessScreen(params: params);
    case MyAppointmentsScreen.routeName:
      final initialTab = settings.arguments as AppointmentStatus? ??
          AppointmentStatus.upcoming;
      return MyAppointmentsScreen(initialTab: initialTab);
    case AppointmentDetailsScreen.routeName:
      final appointment = settings.arguments as AppointmentItem;
      return AppointmentDetailsScreen(appointment: appointment);
    case JoinConsultationScreen.routeName:
      final appointment = settings.arguments as AppointmentItem;
      return JoinConsultationScreen(appointment: appointment);
    case RescheduleAppointmentScreen.routeName:
      final appointment = settings.arguments as AppointmentItem;
      return RescheduleAppointmentScreen(appointment: appointment);
    case RescheduleSuccessScreen.routeName:
      final params = settings.arguments as RescheduleSuccessParams;
      return RescheduleSuccessScreen(params: params);
    case CancelAppointmentScreen.routeName:
      final appointment = settings.arguments as AppointmentItem;
      return CancelAppointmentScreen(appointment: appointment);
    case WaitingForDoctorScreen.routeName:
      final params = settings.arguments as WaitingForDoctorParams;
      return WaitingForDoctorScreen(params: params);
    case LiveVideoCallScreen.routeName:
      final params = settings.arguments as LiveVideoCallParams;
      return LiveVideoCallScreen(params: params);
    case AudioWaitingScreen.routeName:
      final params = settings.arguments as AudioWaitingParams;
      return AudioWaitingScreen(params: params);
    case LiveAudioCallScreen.routeName:
      final params = settings.arguments as LiveAudioCallParams;
      return LiveAudioCallScreen(params: params);
    case ConsultationEndedScreen.routeName:
      final params = settings.arguments as ConsultationEndedParams;
      return ConsultationEndedScreen(params: params);
    case PrescriptionScreen.routeName:
      final arg = settings.arguments;
      if (arg is String) {
        return PrescriptionScreen(prescriptionId: arg);
      }
      final appointment = arg as AppointmentItem?;
      return PrescriptionScreen(appointment: appointment);
    case TreatmentPlanScreen.routeName:
      final arg = settings.arguments;
      if (arg is String) {
        return TreatmentPlanScreen(treatmentPlanId: arg);
      }
      final appointment = arg as AppointmentItem?;
      return TreatmentPlanScreen(appointment: appointment);
    case CancellationDetailsScreen.routeName:
      final appointment = settings.arguments as AppointmentItem;
      return CancellationDetailsScreen(appointment: appointment);
    case CompletedDetailsScreen.routeName:
      final appointment = settings.arguments as AppointmentItem;
      return CompletedDetailsScreen(appointment: appointment);
    case BreathingExerciseDetailsScreen.routeName:
      final ex = settings.arguments as BreathingExerciseItem? ??
          BreathingExerciseItem.defaults.first;
      return BreathingExerciseDetailsScreen(exercise: ex);
    case GuidedBreathingScreen.routeName:
      final ex = settings.arguments as BreathingExerciseItem? ??
          BreathingExerciseItem.defaults.first;
      return GuidedBreathingScreen(exercise: ex);
    case BreathingExerciseCompletedScreen.routeName:
      final ex = settings.arguments as BreathingExerciseItem? ??
          BreathingExerciseItem.defaults.first;
      return BreathingExerciseCompletedScreen(exercise: ex);
    case YogaClassDetailsScreen.routeName:
      final cls = settings.arguments as YogaLiveClassItem? ??
          YogaLiveClassItem.defaults.first;
      return YogaClassDetailsScreen(yogaClass: cls);
    case InstructorProfileScreen.routeName:
      final name = settings.arguments as String? ?? 'Anjali Menon';
      return InstructorProfileScreen(instructorName: name);
    case BookYogaClassScreen.routeName:
      final cls = settings.arguments as YogaLiveClassItem? ??
          YogaLiveClassItem.defaults.first;
      return BookYogaClassScreen(yogaClass: cls);
    case YogaReviewAndPayScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults.first;
      return YogaReviewAndPayScreen(booking: b);
    case YogaPaymentSuccessScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults.first;
      return YogaPaymentSuccessScreen(booking: b);
    case MyYogaClassesScreen.routeName:
      final tab = settings.arguments as YogaBookingStatus? ??
          YogaBookingStatus.upcoming;
      return MyYogaClassesScreen(initialTab: tab);
    case YogaBookingDetailsScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults.first;
      return YogaBookingDetailsScreen(booking: b);
    case YogaBookingCancelledScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults.first;
      return YogaBookingCancelledScreen(booking: b);
    case YogaCancelledBookingDetailsScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults.last;
      return YogaCancelledBookingDetailsScreen(booking: b);
    case YogaCompletedClassDetailsScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults[2];
      return YogaCompletedClassDetailsScreen(booking: b);
    case JoinLiveYogaScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults.first;
      return JoinLiveYogaScreen(booking: b);
    case YogaWaitingRoomScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults.first;
      return YogaWaitingRoomScreen(booking: b);
    case LiveYogaSessionScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults.first;
      return LiveYogaSessionScreen(booking: b);
    case YogaClassCompletedScreen.routeName:
      final b = settings.arguments as YogaBookingItem? ??
          YogaBookingItem.defaults.first;
      return YogaClassCompletedScreen(booking: b);
    case YogaRecordingDetailsScreen.routeName:
      final rec = settings.arguments as YogaRecordedClassItem? ??
          YogaRecordedClassItem.defaults.first;
      return YogaRecordingDetailsScreen(recording: rec);
    case YogaClassRecordingPlayerScreen.routeName:
      final rec = settings.arguments as YogaRecordedClassItem? ??
          YogaRecordedClassItem.defaults.first;
      return YogaClassRecordingPlayerScreen(recording: rec);
    case YogaRecordingCompletedScreen.routeName:
      final rec = settings.arguments as YogaRecordedClassItem? ??
          YogaRecordedClassItem.defaults.first;
      return YogaRecordingCompletedScreen(recording: rec);
    case MeditationSessionDetailsScreen.routeName:
      final s = settings.arguments as MeditationLiveSessionItem? ??
          MeditationLiveSessionItem.defaults.first;
      return MeditationSessionDetailsScreen(session: s);
    case BookMeditationScreen.routeName:
      final s = settings.arguments as MeditationLiveSessionItem? ??
          MeditationLiveSessionItem.defaults.first;
      return BookMeditationScreen(session: s);
    case MeditationReviewAndPayScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults.first;
      return MeditationReviewAndPayScreen(booking: b);
    case MeditationPaymentSuccessScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults.first;
      return MeditationPaymentSuccessScreen(booking: b);
    case MyMeditationSessionsScreen.routeName:
      final tab = settings.arguments as MeditationBookingStatus? ??
          MeditationBookingStatus.upcoming;
      return MyMeditationSessionsScreen(initialTab: tab);
    case MeditationBookingDetailsScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults.first;
      return MeditationBookingDetailsScreen(booking: b);
    case MeditationBookingCancelledScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults.first;
      return MeditationBookingCancelledScreen(booking: b);
    case MeditationCancelledBookingScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults.last;
      return MeditationCancelledBookingScreen(booking: b);
    case MeditationCompletedClassScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults[1];
      return MeditationCompletedClassScreen(booking: b);
    case JoinLiveMeditationScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults.first;
      return JoinLiveMeditationScreen(booking: b);
    case MeditationWaitingRoomScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults.first;
      return MeditationWaitingRoomScreen(booking: b);
    case LiveMeditationSessionScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults.first;
      return LiveMeditationSessionScreen(booking: b);
    case MeditationSessionCompletedScreen.routeName:
      final b = settings.arguments as MeditationBookingItem? ??
          MeditationBookingItem.defaults.first;
      return MeditationSessionCompletedScreen(booking: b);
    case MeditationRecordingDetailsScreen.routeName:
      final rec = settings.arguments as MeditationRecordedItem? ??
          MeditationRecordedItem.defaults.first;
      return MeditationRecordingDetailsScreen(recording: rec);
    case MeditationPlayerScreen.routeName:
      final rec = settings.arguments as MeditationRecordedItem? ??
          MeditationRecordedItem.defaults.first;
      return MeditationPlayerScreen(recording: rec);
    case MeditationPracticeCompletedScreen.routeName:
      final rec = settings.arguments as MeditationRecordedItem? ??
          MeditationRecordedItem.defaults.first;
      return MeditationPracticeCompletedScreen(recording: rec);
    case FamilyMemberDetailsScreen.routeName:
      final m = settings.arguments as ProfileFamilyMember? ??
          ProfileFamilyMember.defaults.last;
      return FamilyMemberDetailsScreen(member: m);
    case EditFamilyMemberScreen.routeName:
      final m = settings.arguments as ProfileFamilyMember? ??
          ProfileFamilyMember.defaults.last;
      return EditFamilyMemberScreen(member: m);
    case ReportDetailsScreen.routeName:
      final r = settings.arguments as HealthReportItem? ??
          HealthReportItem.defaults.first;
      return ReportDetailsScreen(report: r);
    case ReviewMembershipScreen.routeName:
      final arg = settings.arguments;
      if (arg is MembershipPlanModel) {
        return ReviewMembershipScreen(plan: arg, planName: arg.name);
      }
      final plan = arg as String? ?? 'Monthly';
      return ReviewMembershipScreen(planName: plan);
    case MembershipPaymentSuccessScreen.routeName:
      final arg = settings.arguments;
      if (arg is MembershipSubscribeResponse) {
        return MembershipPaymentSuccessScreen(
          subscribeResponse: arg,
          planName: arg.planTitle,
        );
      }
      final plan = arg as String? ?? 'Monthly';
      return MembershipPaymentSuccessScreen(planName: plan);
    case PaymentDetailsScreen.routeName:
      final tx = settings.arguments as PaymentTransactionItem? ??
          PaymentTransactionItem.defaults.first;
      return PaymentDetailsScreen(transaction: tx);
    // case OwnerManageUserScreen.route:
    //   OwnerManageUserScreenParams params =
    //       settings.arguments as OwnerManageUserScreenParams;
    //   return OwnerManageUserScreen(
    //     params: params,
    //   );

    default:
      return null;
  }
}

RouteFactory onAppGenerateRoute() => (settings) {
      Widget? screen = _getScreen(settings);
      if (screen != null) {
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (_, __, ___) => screen,
          transitionsBuilder: (_, a, __, c) {
            return FadeTransition(opacity: a, child: c);
          },
        );
      }
      return null;
    };
