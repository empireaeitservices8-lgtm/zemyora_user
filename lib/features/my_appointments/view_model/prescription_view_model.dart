import 'package:flutter/material.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class PrescribedMedicine {
  final String name;
  final String details;

  const PrescribedMedicine({
    required this.name,
    required this.details,
  });
}

class PrescriptionViewModel extends ViewModel {
  final AppointmentItem appointment;

  final List<PrescribedMedicine> medicines = const [
    PrescribedMedicine(
      name: 'Medicine name',
      details: 'Dosage · Frequency · Duration',
    ),
  ];

  final String instructions = 'As recorded in the issued prescription.';

  PrescriptionViewModel({AppointmentItem? appointment})
      : appointment = appointment ??
            AppointmentItem(
              id: 'ZM-261210',
              doctor: const DoctorModel(
                id: 'doc_1',
                name: 'Dr. Meera Nair',
                specialisation: 'Ayurveda physician',
                availability: 'Tomorrow',
                experienceYears: 12,
                consultationFee: 600,
                languages: ['English', 'Malayalam', 'Hindi'],
                imageAsset: 'assets/images/doc_meera.jpg',
                profileImageAsset: 'assets/images/doc_meera_cutout.png',
              ),
              consultationType: 'Video consultation',
              patientName: 'Anaya Menon',
              dateTimeLabel: 'Thu, 10 Dec · 11:30 AM IST',
              longDateLabel: '10 December 2026',
              timeOnlyLabel: '11:30 AM IST',
              status: AppointmentStatus.completed,
            );

  String get shortDateLabel {
    final clean = appointment.longDateLabel.replaceFirst(
      RegExp(r'^[A-Za-z]+,\s*'),
      '',
    );
    return clean;
  }

  String get pdfFileName {
    final parts = shortDateLabel.split(' ');
    if (parts.length >= 2) {
      final monthShort =
          parts[1].length > 3 ? parts[1].substring(0, 3) : parts[1];
      return 'Prescription · ${parts[0]} $monthShort.pdf';
    }
    return 'Prescription · 10 Dec.pdf';
  }

  void onPreviewPdf(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Opening $pdfFileName'),
          backgroundColor: const Color(0xFF3E5F4A),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void onViewTreatmentPlan(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Opening personalised treatment plan...'),
          backgroundColor: Color(0xFF3E5F4A),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void onDownloadPrescription(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Downloading $pdfFileName...'),
          backgroundColor: const Color(0xFF3E5F4A),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
