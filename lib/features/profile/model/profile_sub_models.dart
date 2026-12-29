class ProfileFamilyMember {
  final String id;
  final String name;
  final String relationship;
  final String dob;
  final String gender;
  final String initials;
  final bool isSelf;

  const ProfileFamilyMember({
    required this.id,
    required this.name,
    required this.relationship,
    required this.dob,
    required this.gender,
    required this.initials,
    this.isSelf = false,
  });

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
  final String title;
  final String date;
  final String type;
  final String patient;

  const HealthReportItem({
    required this.id,
    required this.title,
    required this.date,
    required this.type,
    required this.patient,
  });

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
  final String title;
  final String date;
  final int amountInr;
  final String status;
  final String method;

  const PaymentTransactionItem({
    required this.id,
    required this.title,
    required this.date,
    required this.amountInr,
    required this.status,
    required this.method,
  });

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
