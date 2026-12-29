import 'package:zemyora/features/profile/model/user_profile_model.dart';

/// Represents a family member profile (or the account owner).
class ProfileFamilyMember {
  final String id;
  final String? patientProfileId;
  final String name;
  final String relationship;
  final String dob;
  final String gender;
  final String initials;
  final bool isSelf;
  final String phoneE164;
  final bool isAuthorized;
  final String bloodGroup;
  final String country;
  final String emergencyContact;
  final String? createdAt;

  const ProfileFamilyMember({
    required this.id,
    this.patientProfileId,
    required this.name,
    required this.relationship,
    required this.dob,
    required this.gender,
    required this.initials,
    this.isSelf = false,
    this.phoneE164 = '',
    this.isAuthorized = true,
    this.bloodGroup = '',
    this.country = 'IN',
    this.emergencyContact = '',
    this.createdAt,
  });

  static String _computeInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'Z';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static String _titleCase(String raw, {String fallback = '-'}) {
    final v = raw.trim();
    if (v.isEmpty) return fallback;
    return v
        .replaceAll('_', ' ')
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty
            ? ''
            : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  factory ProfileFamilyMember.fromJson(Map<String, dynamic> json) {
    final fullName = (json['full_name'] ?? json['name'] ?? '').toString().trim();
    final relRaw = (json['relationship'] ?? '').toString();
    final genderRaw = (json['gender'] ?? '').toString();
    final dobRaw = (json['date_of_birth'] ?? '').toString().trim();

    return ProfileFamilyMember(
      id: (json['id'] ?? '').toString(),
      patientProfileId: json['patient_profile_id']?.toString(),
      name: fullName.isEmpty ? 'Family member' : fullName,
      relationship: _titleCase(relRaw, fallback: 'Family member'),
      dob: dobRaw.isEmpty ? '-' : dobRaw,
      gender: _titleCase(genderRaw, fallback: '-'),
      initials: _computeInitials(fullName),
      isSelf: false,
      phoneE164: (json['phone_e164'] ?? json['phone_number'] ?? '').toString(),
      isAuthorized: json['is_authorized'] != false,
      bloodGroup: (json['blood_group'] ?? '').toString(),
      country: (json['country'] ?? 'IN').toString(),
      emergencyContact: (json['emergency_contact'] ?? '').toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  factory ProfileFamilyMember.fromUserProfile(UserProfileModel profile) {
    final pp = profile.patientProfile;
    final fullName = profile.fullName.isNotEmpty
        ? profile.fullName
        : (pp?.fullName ?? 'Zemyora Member');
    final dobRaw = (pp?.dateOfBirth ?? '').trim();
    final genderRaw = (pp?.gender ?? '').trim();

    return ProfileFamilyMember(
      id: profile.id,
      patientProfileId: pp?.id,
      name: fullName,
      relationship: 'Myself',
      dob: dobRaw.isEmpty ? '-' : dobRaw,
      gender: _titleCase(genderRaw, fallback: '-'),
      initials: _computeInitials(fullName),
      isSelf: true,
      phoneE164: profile.phoneE164,
      isAuthorized: true,
      bloodGroup: (pp?.bloodGroup ?? '').trim(),
      country: profile.country,
      emergencyContact: (pp?.emergencyContact ?? '').trim(),
      createdAt: profile.createdAt,
    );
  }

  static const List<ProfileFamilyMember> defaults = [
    ProfileFamilyMember(
      id: 'anaya',
      name: 'Anaya Menon',
      relationship: 'Myself',
      dob: '14 August 1998',
      gender: 'Female',
      initials: 'AM',
      isSelf: true,
    ),
    ProfileFamilyMember(
      id: 'lakshmi',
      name: 'Lakshmi Menon',
      relationship: 'Mother',
      dob: '12 May 1970',
      gender: 'Female',
      initials: 'LM',
    ),
  ];
}

class HealthReportItem {
  final String id;
  final String patientProfile;
  final String title;
  final String date;
  final String type;
  final String patient;
  final String originalFilename;
  final String mimeType;
  final int sizeBytes;
  final String notes;
  final String reportUrl;
  final String? createdAt;

  const HealthReportItem({
    required this.id,
    this.patientProfile = '',
    required this.title,
    required this.date,
    required this.type,
    required this.patient,
    this.originalFilename = '',
    this.mimeType = '',
    this.sizeBytes = 0,
    this.notes = '',
    this.reportUrl = '',
    this.createdAt,
  });

  bool get isImage {
    final mime = mimeType.toLowerCase();
    if (mime.startsWith('image/')) return true;
    final lower = (originalFilename.isNotEmpty ? originalFilename : reportUrl)
        .toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp');
  }

  bool get isPdf {
    final mime = mimeType.toLowerCase();
    if (mime.contains('pdf')) return true;
    final lower = (originalFilename.isNotEmpty ? originalFilename : reportUrl)
        .toLowerCase();
    return lower.endsWith('.pdf');
  }

  String get formattedSize {
    if (sizeBytes <= 0) return '';
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  static String _formatCategory(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return 'Document';
    switch (v.toUpperCase()) {
      case 'LAB_REPORT':
        return 'Lab report';
      case 'PRESCRIPTION':
        return 'Prescription';
      case 'CONSULTATION':
        return 'Consultation';
      case 'SCAN':
        return 'Scan';
      case 'OTHER':
        return 'Other';
      default:
        return v
            .replaceAll('_', ' ')
            .split(RegExp(r'\s+'))
            .map((w) => w.isEmpty
                ? ''
                : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
            .join(' ');
    }
  }

  static String _formatDate(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return '-';
    final parsed = DateTime.tryParse(v);
    if (parsed == null) return v;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
  }

  factory HealthReportItem.fromJson(
    Map<String, dynamic> json, {
    String patientName = '',
  }) {
    final recorded = (json['recorded_date'] ?? json['created_at'] ?? '')
        .toString();
    final sizeRaw = json['size_bytes'];
    final sizeInt = sizeRaw is int
        ? sizeRaw
        : int.tryParse((sizeRaw ?? '0').toString()) ?? 0;

    return HealthReportItem(
      id: (json['id'] ?? '').toString(),
      patientProfile: (json['patient_profile'] ?? '').toString(),
      title: (json['title'] ?? json['original_filename'] ?? 'Health report')
          .toString(),
      date: _formatDate(recorded),
      type: _formatCategory((json['category'] ?? '').toString()),
      patient: patientName.isEmpty ? 'Myself' : patientName,
      originalFilename: (json['original_filename'] ?? '').toString(),
      mimeType: (json['mime_type'] ?? '').toString(),
      sizeBytes: sizeInt,
      notes: (json['notes'] ?? '').toString().trim(),
      reportUrl:
          (json['report_url'] ?? json['file_url'] ?? json['url'] ?? '')
              .toString()
              .trim(),
      createdAt: json['created_at']?.toString(),
    );
  }

  static const List<HealthReportItem> defaults = [
    HealthReportItem(
      id: 'r1',
      title: 'Blood test report',
      date: '20 Dec 2026',
      type: 'Lab report',
      patient: 'Anaya Menon',
    ),
    HealthReportItem(
      id: 'r2',
      title: 'Previous consultation report',
      date: '10 Dec 2026',
      type: 'Consultation',
      patient: 'Anaya Menon',
    ),
  ];
}

class PaymentTransactionItem {
  final String id;
  final String paymentId;
  final String title;
  final String date;
  final int amountInr;
  final String formattedAmount;
  final String status;
  final String method;
  final String purpose;
  final String gateway;
  final String gatewayPaymentId;
  final String refundAmountInr;

  const PaymentTransactionItem({
    required this.id,
    this.paymentId = '',
    required this.title,
    required this.date,
    required this.amountInr,
    this.formattedAmount = '',
    required this.status,
    required this.method,
    this.purpose = '',
    this.gateway = '',
    this.gatewayPaymentId = '',
    this.refundAmountInr = '',
  });

  String get displayAmount =>
      formattedAmount.isNotEmpty ? formattedAmount : '₹$amountInr';

  static String _formatPurpose(String raw) {
    switch (raw.trim().toUpperCase()) {
      case 'MEMBERSHIP':
        return 'Membership';
      case 'APPOINTMENT':
        return 'Doctor consultation';
      case 'YOGA':
      case 'YOGA_CLASS':
        return 'Yoga class';
      case 'MEDITATION':
      case 'MEDITATION_SESSION':
        return 'Meditation session';
      default:
        final v = raw.trim();
        if (v.isEmpty) return 'Payment';
        return v
            .replaceAll('_', ' ')
            .split(RegExp(r'\s+'))
            .map((w) => w.isEmpty
                ? ''
                : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
            .join(' ');
    }
  }

  static String _formatStatus(String raw) {
    switch (raw.trim().toUpperCase()) {
      case 'SUCCEEDED':
      case 'PAID':
      case 'SUCCESS':
        return 'Paid';
      case 'REFUNDED':
        return 'Refunded';
      case 'PENDING':
      case 'CREATED':
        return 'Pending';
      case 'FAILED':
        return 'Failed';
      default:
        final v = raw.trim();
        if (v.isEmpty) return 'Paid';
        return '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';
    }
  }

  factory PaymentTransactionItem.fromJson(Map<String, dynamic> json) {
    final finalRaw =
        (json['final_amount_inr'] ?? json['amount_inr'] ?? '0').toString();
    final amountDouble = double.tryParse(finalRaw) ?? 0;
    final formatted = (json['formatted_display_amount'] ?? '').toString().trim();
    final dateRaw = (json['paid_at'] ?? json['created_at'] ?? '').toString();
    final purposeRaw = (json['purpose'] ?? '').toString();

    return PaymentTransactionItem(
      id: (json['order_number'] ?? json['id'] ?? '').toString(),
      paymentId: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString().trim().isNotEmpty
          ? json['title'].toString().trim()
          : _formatPurpose(purposeRaw),
      date: HealthReportItem._formatDate(dateRaw),
      amountInr: amountDouble.round(),
      formattedAmount: formatted,
      status: _formatStatus((json['status'] ?? '').toString()),
      method: (json['payment_method'] ?? 'UPI').toString(),
      purpose: purposeRaw,
      gateway: (json['gateway'] ?? '').toString(),
      gatewayPaymentId: (json['gateway_payment_id'] ?? '').toString(),
      refundAmountInr: (json['refund_amount_inr'] ?? '').toString(),
    );
  }

  static const List<PaymentTransactionItem> defaults = [
    PaymentTransactionItem(
      id: 'ZY-TXN-261226',
      title: 'Monthly membership',
      date: '26 Dec 2026',
      amountInr: 499,
      status: 'Paid',
      method: 'UPI',
    ),
    PaymentTransactionItem(
      id: 'ZY-TXN-251226',
      title: 'Gentle Morning Yoga',
      date: '25 Dec 2026',
      amountInr: 199,
      status: 'Paid',
      method: 'UPI',
    ),
    PaymentTransactionItem(
      id: 'ZY-TXN-231226',
      title: 'Doctor consultation',
      date: '23 Dec 2026',
      amountInr: 500,
      status: 'Paid',
      method: 'UPI',
    ),
    PaymentTransactionItem(
      id: 'ZY-TXN-171226',
      title: 'Doctor consultation',
      date: '17 Dec 2026',
      amountInr: 500,
      status: 'Refunded',
      method: 'UPI',
    ),
  ];
}
