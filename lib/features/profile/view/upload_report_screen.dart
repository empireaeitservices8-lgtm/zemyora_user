import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class UploadReportScreen extends StatefulWidget {
  static const String routeName = '/upload-report';

  const UploadReportScreen({super.key});

  @override
  State<UploadReportScreen> createState() => _UploadReportScreenState();
}

class _UploadReportScreenState extends State<UploadReportScreen> {
  String _patient = 'Anaya Menon';
  String _reportType = 'Lab report';
  final _nameController = TextEditingController(text: 'Blood test report');
  final _dateController = TextEditingController(text: '20 December 2026');
  String? _selectedFile = 'blood-test-20-dec.pdf';

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Upload report'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Patient',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    ZemyoraCard(
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _patient,
                          isExpanded: true,
                          items: const ['Anaya Menon', 'Lakshmi Menon']
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _patient = v);
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Report type',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    ZemyoraCard(
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _reportType,
                          isExpanded: true,
                          items: const [
                            'Lab report',
                            'Prescription',
                            'Scan / Imaging',
                          ]
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _reportType = v);
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Report name',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Report date',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    TextField(
                      controller: _dateController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Attach report'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      onTap: () {
                        setState(
                          () => _selectedFile = 'blood-test-20-dec.pdf',
                        );
                      },
                      child: Column(
                        children: [
                          Icon(
                            Icons.upload_file_rounded,
                            size: 32.sp,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            'Choose file',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'PDF, JPG or PNG',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_selectedFile != null) ...[
                      SizedBox(height: 10.h),
                      ZemyoraCard(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.picture_as_pdf_outlined,
                              color: ZemyoraColors.forestGreen,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                _selectedFile!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  setState(() => _selectedFile = null),
                              child: const Text('Remove'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Upload document',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Report uploaded successfully'),
                      ),
                    );
                    Navigator.of(context).pop();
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
