import 'package:zemyora/helpers/url_helpers.dart';

String urlBase = UrlHelpers.baseURL;

// Auth
String urlAuthRequestOtp = "${urlBase}api/v1/auth/otp/request/";
String urlAuthVerifyOtp = "${urlBase}api/v1/auth/otp/verify/";
String urlAuthCompleteProfile = "${urlBase}api/v1/auth/complete-profile/";
String urlAuthTokenRefresh = "${urlBase}api/v1/auth/token/refresh/";
String urlAuthLogout = "${urlBase}api/v1/auth/logout/";

// Accounts & Family
String urlGetProfile = "${urlBase}api/v1/accounts/me/";
String urlAccountsMe = "${urlBase}api/v1/accounts/me/";
String urlFamilyMembers = "${urlBase}api/v1/accounts/family-members/";

// Dashboard & Wellness
String urlDashboard = "${urlBase}api/v1/dashboard/";
String urlDailyRoutine = "${urlBase}api/v1/wellness/daily-routine/";

// Health Records
String urlHealthDocuments = "${urlBase}api/v1/health-records/documents/";
String urlMedicalHistory = "${urlBase}api/v1/health-records/medical-history/";
String urlDoctorHealthAccess = "${urlBase}api/v1/health-records/doctor-access/";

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

//Register
String urlRegistrationRequestOTP = "${urlBase}register/request-otp";
String urlRegistrationVerifyOTP = "${urlBase}register/verify-otp";
String urlRegistration = "${urlBase}register/store";

String urlLoginGenerateOrganization = "${urlBase}owner/mobile/login";
String urlLoginVerify = "${urlBase}owner/mobile/login/verify";
String urlGetDeviceUserCount = '${urlBase}owner/home/device-user-count';
String urlGetLicenseSummary = '${urlBase}owner/home/license-summary';
String urlGetDeviceList = '${urlBase}owner/device/list';
String urlGetDeviceGroupList = '${urlBase}owner/device-group/list';
String urlGetAddDeviceInDeviceGroup = '${urlBase}owner/device-group/add-device';
String urlGetAddDeviceGroup = '${urlBase}owner/device-group/add';
String urlGetDeviceGroupChangeName = '${urlBase}owner/device-group/change-name';
String urlGetDeviceGroupDeviceList = '${urlBase}owner/device-group/device-list';

String urlAddNewBTDevice = '${urlBase}owner/device/add';
String urlGetDeviceTypeList = '${urlBase}owner/device-type';
String urlGetRemoveDevice = '${urlBase}owner/device/remove';
String urlRemoveUserFromDeviceSharedList =
    '${urlBase}owner/device/device-key-revoke';
String urlGetUserDeleteDevice = '${urlBase}owner/user/delete-device';
String urlTransferDeviceKey = '${urlBase}owner/device/transfer-key/user';
String urlDeleteUserGroup = '${urlBase}owner/user-group/delete';
String urlAddUser = '${urlBase}owner/user/add';
String urlgetUserList = '${urlBase}owner/user/list';
String urlRemoveDeviceGroup = '${urlBase}owner/device-group/delete';
String urlAdminEnableBiometric = '${urlBase}owner/config/biometric-login/store';
