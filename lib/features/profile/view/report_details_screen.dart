import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Report Details Screen in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/health-records/documents/{id}/, GET /api/v1/health-records/documents/{id}/download-url/.
class ReportDetailsScreen extends StatefulWidget {
  static const String routeName = '/report-details';

  final HealthReportItem report;

  const ReportDetailsScreen({
    super.key,
    required this.report,
  });

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  final ProfileRepo _repo = ProfileRepo();
  late HealthReportItem _report;
  bool _isLoading = false;
  bool _isBusy = false;

  HealthReportItem get report => _report;

  @override
  void initState() {
    super.initState();
    _report = widget.report;
    if (_report.id.isNotEmpty) {
      _loadDetail();
    }
  }

  /// Handles loadDetail by calling GET /api/v1/health-records/documents/{id}/.
  Future<void> _loadDetail() async {
    if (_report.id.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final fetched = await _repo.getHealthDocumentDetail(
        _report.id,
        patientName: _report.patient,
        fallbackReportUrl: _report.reportUrl,
      );
      if (!mounted) return;
      setState(() => _report = fetched);
    } catch (e) {
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to load report details.',
      );
      _showToast(msg, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor:
              isError ? const Color(0xFF9E2A2B) : const Color(0xFF233B2C),
          duration: const Duration(seconds: 1),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_rounded,
                color: isError ? Colors.white : const Color(0xFFB7E4C7),
                size: 20.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  /// Handles openDocument by calling GET /api/v1/health-records/documents/{id}/download-url/.
  Future<void> _openDocument() async {
    setState(() => _isBusy = true);
    try {
      String url = report.reportUrl.trim();
      if (url.isEmpty && report.id.isNotEmpty) {
        url = await _repo.getHealthDocumentDownloadUrl(report.id);
      }
      if (url.isEmpty) {
        _showToast('Document URL is not available.', isError: true);
        return;
      }

      final uri = Uri.tryParse(url);
      if (uri == null) {
        _showToast('Invalid document URL.', isError: true);
        return;
      }

      bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        launched = await launchUrl(
          uri,
          mode: LaunchMode.inAppBrowserView,
        );
      }
      if (!launched) {
        _showToast('Unable to open document.', isError: true);
      }
    } catch (e) {
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to open document.',
      );
      _showToast(msg, isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  /// Handles downloadDocument by calling GET /api/v1/health-records/documents/{id}/download-url/.
  Future<void> _downloadDocument() async {
    setState(() => _isBusy = true);
    try {
      String downloadUrl = '';
      if (report.id.isNotEmpty) {
        downloadUrl = await _repo.getHealthDocumentDownloadUrl(report.id);
      }
      if (downloadUrl.isEmpty) {
        downloadUrl = report.reportUrl.trim();
      }
      if (downloadUrl.isEmpty) {
        _showToast('Download URL is not available.', isError: true);
        return;
      }

      await ApiHelper.ensureAuthHeader();
      final dir = await getApplicationDocumentsDirectory();
      final rawName = report.originalFilename.trim().isNotEmpty
          ? report.originalFilename.trim()
          : 'report_${report.id.isNotEmpty ? report.id : DateTime.now().millisecondsSinceEpoch}.pdf';
      final safeName = rawName.replaceAll(RegExp(r'[^\w.\-]'), '_');
      final savePath = '${dir.path}${Platform.pathSeparator}$safeName';

      await ApiHelper.dio.download(downloadUrl, savePath);
      _showToast('Downloaded $safeName');
    } catch (e) {
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to download report.',
      );
      _showToast(msg, isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUrl = report.reportUrl.trim().isNotEmpty;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading || _isBusy,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Report details'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadDetail,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      ZemyoraCard(
                        child: Row(
                          children: [
                            Container(
                              width: 44.w,
                              height: 44.w,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9EEDF),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                report.isPdf
                                    ? Icons.picture_as_pdf_outlined
                                    : report.isImage
                                        ? Icons.image_outlined
                                        : Icons.description_outlined,
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    report.title,
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    '${report.date} • ${report.patient}',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),

                      // Document preview card
                      ZemyoraCard(
                        onTap: hasUrl ? _openDocument : null,
                        padding: EdgeInsets.all(18.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  report.type.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                                if (report.formattedSize.isNotEmpty)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE9EEDF),
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Text(
                                      report.formattedSize,
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 14.h),

                            if (hasUrl && report.isImage)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14.r),
                                child: InteractiveViewer(
                                  minScale: 1,
                                  maxScale: 4,
                                  child: CachedNetworkImage(
                                    imageUrl: report.reportUrl,
                                    width: double.infinity,
                                    height: 280.h,
                                    fit: BoxFit.contain,
                                    placeholder: (_, __) => SizedBox(
                                      height: 200.h,
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: ZemyoraColors.forestGreen,
                                        ),
                                      ),
                                    ),
                                    errorWidget: (_, __, ___) => SizedBox(
                                      height: 140.h,
                                      child: const Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          size: 36,
                                          color: ZemyoraColors.mutedText,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 26.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F5EC),
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: const Color(0xFFE1E8D7),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 56.w,
                                      height: 56.w,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFFE2ECD6),
                                      ),
                                      child: Icon(
                                        report.isPdf
                                            ? Icons.picture_as_pdf_rounded
                                            : Icons.insert_drive_file_rounded,
                                        size: 28.sp,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    if (report.originalFilename.isNotEmpty)
                                      Text(
                                        report.originalFilename,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                    SizedBox(height: 6.h),
                                    Text(
                                      hasUrl
                                          ? 'Tap to open document'
                                          : 'Document preview unavailable',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            if (report.notes.isNotEmpty) ...[
                              SizedBox(height: 14.h),
                              Text(
                                'Notes',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                report.notes,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: ZemyoraColors.bodyDark,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  ),
                ),

                // View + Download actions
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ZemyoraPrimaryButton(
                        label: 'View document',
                        onPressed: _isBusy ? () {} : _openDocument,
                      ),
                      if (hasUrl || report.id.isNotEmpty) ...[
                        SizedBox(height: 10.h),
                        SizedBox(
                          width: double.infinity,
                          height: 48.h,
                          child: OutlinedButton.icon(
                            onPressed: _isBusy ? null : _downloadDocument,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: ZemyoraColors.forestGreen,
                              side: BorderSide(
                                color: ZemyoraColors.forestGreen
                                    .withValues(alpha: 0.55),
                                width: 1.1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                            ),
                            icon: Icon(
                              Icons.download_rounded,
                              size: 18.sp,
                              color: ZemyoraColors.forestGreen,
                            ),
                            label: Text(
                              'Download report',
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
