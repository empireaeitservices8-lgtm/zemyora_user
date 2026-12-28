import 'package:zemyora/features/audio_call/view/audio_waiting_screen.dart';
import 'package:zemyora/features/audio_call/view/live_audio_call_screen.dart';
import 'package:zemyora/features/audio_call/view_model/audio_waiting_view_model.dart';
import 'package:zemyora/features/audio_call/view_model/live_audio_call_view_model.dart';
import 'package:zemyora/features/create_account/view/create_account_screen.dart';
import 'package:zemyora/features/create_account/view_model/create_account_view_model.dart';
import 'package:zemyora/features/doc/view/add_family_member_screen.dart';
import 'package:zemyora/features/my_appointments/view/appointment_details_screen.dart';
import 'package:zemyora/features/my_appointments/view/book_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/cancel_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/cancellation_details_screen.dart';
import 'package:zemyora/features/my_appointments/view/completed_details_screen.dart';
import 'package:zemyora/features/my_appointments/view/consultation_ended_screen.dart';
import 'package:zemyora/features/my_appointments/view/join_consultation_screen.dart';
import 'package:zemyora/features/my_appointments/view/prescription_screen.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_success_screen.dart';
import 'package:zemyora/features/my_appointments/view/treatment_plan_screen.dart';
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
      final appointment = settings.arguments as AppointmentItem?;
      return PrescriptionScreen(appointment: appointment);
    case TreatmentPlanScreen.routeName:
      final appointment = settings.arguments as AppointmentItem?;
      return TreatmentPlanScreen(appointment: appointment);
    case CancellationDetailsScreen.routeName:
      final appointment = settings.arguments as AppointmentItem;
      return CancellationDetailsScreen(appointment: appointment);
    case CompletedDetailsScreen.routeName:
      final appointment = settings.arguments as AppointmentItem;
      return CompletedDetailsScreen(appointment: appointment);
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
