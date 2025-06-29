import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:swappin_numbers/common/pdf_viewer_screen.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/model/dispute_model.dart';

class DisputeDetailScreen extends StatelessWidget {
  final DisputeModel dispute;

  const DisputeDetailScreen({super.key, required this.dispute});

  String _formatDate(DateTime dateTime, {String format = 'MMM d, yyyy'}) {
    return DateFormat(format).format(dateTime);
  }

  Color _getStatusColor() {
    switch (dispute.status) {
      case DisputeStatus.approved:
        return Colors.green;
      case DisputeStatus.rejected:
        return Colors.red;
      case DisputeStatus.pending:
      default:
        return Colors.orange;
    }
  }

  String _getStatusText() {
    switch (dispute.status) {
      case DisputeStatus.approved:
        return 'Approved';
      case DisputeStatus.rejected:
        return 'Rejected';
      case DisputeStatus.pending:
      default:
        return 'In Review';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(dispute.title, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dispute Information Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              margin: EdgeInsets.only(bottom: 18.h),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Dispute Information'),
                    _buildInfoRow(Icons.calendar_today_outlined, 'Created Date:', _formatDate(dispute.createdAt.toDate())),
                    _buildStatusRow(),
                    if (dispute.reviewedAt != null)
                      _buildInfoRow(Icons.calendar_today_outlined, 'Reviewed Date:', _formatDate(dispute.reviewedAt!.toDate())),
                    if (dispute.reviewedBy != null)
                      _buildInfoRow(Icons.person_outline, 'Reviewed By:', dispute.reviewedBy!),
                    SizedBox(height: 12.h),
                    Text(
                      'Description:',
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      dispute.description,
                      style: TextStyle(fontSize: 15.sp),
                    ),
                  ],
                ),
              ),
            ),

            // Admin Response Card
            if (dispute.adminComment != null && dispute.adminComment!.isNotEmpty) ...[
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                margin: EdgeInsets.only(bottom: 18.h),
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Admin Response'),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: _getStatusColor().withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: _getStatusColor().withOpacity(0.5))
                        ),
                        child: Text(
                          dispute.adminComment!,
                          style: TextStyle(fontSize: 14.sp, color: Colors.grey[800]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // Tracking Information Card
            if (dispute.status == DisputeStatus.approved && dispute.postGridResponse != null) ...[
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                margin: EdgeInsets.only(bottom: 18.h),
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Tracking Information (PostGrid)'),
                      _buildPostGridInfo(dispute.postGridResponse!),
                    ],
                  ),
                ),
              ),
            ],

            // PDF Buttons (outside cards)
            if (dispute.pdfUrls.isNotEmpty) ...[
              SizedBox(height: 10.h),
              Text(
                'Submitted Documents',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10.h),
              ...dispute.pdfUrls.asMap().entries.map((entry) {
                final index = entry.key;
                final pdfUrl = entry.value;
                return Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.to(() => PDFViewerScreen(
                              pdfUrl: pdfUrl,
                              title: '${dispute.title} - Document ${index + 1}',
                            ));
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: Text('View PDF Document ${index + 1}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButtonColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                        textStyle: TextStyle(fontSize: 15.sp),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Text(
        title,
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.primaryButtonColor),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {Color? statusColor}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.sp, color: Colors.grey[600]),
          SizedBox(width: 10.w),
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.grey[700]),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: statusColor != null 
            ? Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10.r)
                ),
                child: Text(
                  value,
                  style: TextStyle(fontSize: 14.sp, color: statusColor, fontWeight: FontWeight.w500),
                ),
              )
            : Text(
              value,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostGridInfo(Map<String, dynamic> response) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      margin: EdgeInsets.symmetric(vertical: 8.h),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailItem('Letter ID:', response['id']?.toString() ?? dispute.letterId ?? 'N/A'),
            _buildDetailItem('Status:', response['status']?.toString() ?? 'Unknown'),
            _buildDetailItem('Description:', response['description']?.toString() ?? 'N/A'),
            if (response['createdAt'] != null)
              _buildDetailItem('Sent At:', _formatDate(DateTime.parse(response['createdAt']), format: 'MMM d, yyyy h:mm a')),
            _buildDetailItem('Envelope Type:', response['envelopeType']?.toString() ?? 'Standard'),
            _buildDetailItem('Color Print:', response['color'] == true ? 'Yes' : 'No'),
            _buildDetailItem('Double Sided:', response['doubleSided'] == true ? 'Yes' : 'No'),
            if (response['expectedDeliveryDate'] != null)
              _buildDetailItem('Expected Delivery:', _formatDate(DateTime.parse(response['expectedDeliveryDate']))),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.grey[700]),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  // Custom status row for pill-shaped status
  Widget _buildStatusRow() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.info_outline_rounded, size: 18.sp, color: Colors.grey[600]),
          SizedBox(width: 10.w),
          Text(
            'Status:',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.grey[700]),
          ),
          SizedBox(width: 8.w),
          Container(
            constraints: BoxConstraints(minWidth: 80.w),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: _getStatusColor().withOpacity(0.15),
              borderRadius: BorderRadius.circular(20.r),
            ),
            alignment: Alignment.center,
            child: Text(
              _getStatusText(),
              style: TextStyle(
                color: _getStatusColor(),
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
} 