import 'package:zemyora/helpers/url_helpers.dart';

String urlBase = UrlHelpers.baseURL;

// Auth
String urlAuthRequestOtp = "${urlBase}api/v1/auth/otp/request/";
String urlAuthVerifyOtp = "${urlBase}api/v1/auth/otp/verify/";
String urlAuthCompleteProfile = "${urlBase}api/v1/auth/complete-profile/";
String urlAuthTokenRefresh = "${urlBase}api/v1/auth/token/refresh/";
String urlAuthLogout = "${urlBase}api/v1/auth/logout/";

// Accounts & Family
String urlAccountsMe = "${urlBase}api/v1/accounts/me/";
String urlFamilyMembers = "${urlBase}api/v1/accounts/family-members/";

// Dashboard & Wellness
String urlDashboard = "${urlBase}api/v1/dashboard/";
String urlDailyRoutine = "${urlBase}api/v1/wellness/daily-routine/";
String urlWellnessEnrollments = "${urlBase}api/v1/wellness/enrollments/";
String urlDailyPractice = "${urlBase}api/v1/wellness/daily-practice/";
String urlWellnessProgressLogs = "${urlBase}api/v1/wellness/progress-logs/";
String urlWellnessWeeklyReports = "${urlBase}api/v1/wellness/weekly-reports/";

// Yoga & Meditation
String urlYogaHome = "${urlBase}api/v1/yoga/home/";
String urlYogaVideos = "${urlBase}api/v1/yoga/videos/";
String urlYogaBookings = "${urlBase}api/v1/yoga/bookings/";
String urlYogaLiveSessions = "${urlBase}api/v1/yoga/live-sessions/";
String urlMeditationHome = "${urlBase}api/v1/yoga/meditation/home/";

// Health Records & Prakriti
String urlHealthDocuments = "${urlBase}api/v1/health-records/documents/";
String urlMedicalHistory = "${urlBase}api/v1/health-records/medical-history/";
String urlDoctorHealthAccess = "${urlBase}api/v1/health-records/doctor-access/";
String urlPrakritiQuestionnaire =
    "${urlBase}api/v1/health-records/prakriti/questionnaire/";
String urlPrakritiAssessments =
    "${urlBase}api/v1/health-records/prakriti/assessments/";

// Doctors & Slots
String urlDoctors = "${urlBase}api/v1/doctors/";

// Appointments & Coupons
String urlAppointments = "${urlBase}api/v1/appointments/";
String urlAppointmentQuote = "${urlBase}api/v1/appointments/quote/";
String urlCouponsValidate = "${urlBase}api/v1/coupons/validate/";

// Prescriptions & Treatment Plans
String urlPrescriptions = "${urlBase}api/v1/prescriptions/";
String urlTreatmentPlans = "${urlBase}api/v1/treatment-plans/";

// Memberships & Payments
String urlMembershipPlans = "${urlBase}api/v1/memberships/plans/";
String urlMembershipSubscribe = "${urlBase}api/v1/memberships/subscribe/";
String urlMembershipCurrent = "${urlBase}api/v1/memberships/current/";
String urlPayments = "${urlBase}api/v1/payments/";

// Referrals, Config & Support
String urlReferralsMe = "${urlBase}api/v1/referrals/me/";
String urlReferralsTracking = "${urlBase}api/v1/referrals/tracking/";
String urlConfigLanguages = "${urlBase}api/v1/config/languages/";
String urlSupportTickets = "${urlBase}api/v1/support/tickets/";
