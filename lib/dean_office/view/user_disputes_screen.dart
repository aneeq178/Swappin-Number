import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/common/pdf_viewer_screen.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/controller/dispute_controller.dart';
import 'package:swappin_numbers/dean_office/model/dispute_model.dart';
import 'package:swappin_numbers/dean_office/view/upload_doc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:developer';

class UserDisputesScreen extends StatefulWidget {
  const UserDisputesScreen({super.key});

  @override
  State<UserDisputesScreen> createState() => _UserDisputesScreenState();
}

class _UserDisputesScreenState extends State<UserDisputesScreen> {
  final DisputeController _disputeController = Get.put(DisputeController());

  @override
  void initState() {
    super.initState();
    _loadDisputes();
  }

  Future<void> _loadDisputes() async {
    await _disputeController.fetchUserDisputes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Disputes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Get.to(() => const UploadDocumentScreen())?.then((_) => _loadDisputes());
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDisputes,
        child: Obx(() {
          if (_disputeController.isLoading.value) {
            return Center(
              child: CustomLoadingIndicator(size: 50.w),
            );
          }

          return StreamBuilder<List<DisputeModel>>(
            stream: _disputeController.getUserDisputesStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CustomLoadingIndicator(size: 50.w));
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text('Error: ${snapshot.error}'),
                );
              }

              final disputes = snapshot.data ?? [];

              if (disputes.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 80.w,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'No disputes found',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Create your first dispute letter',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      ElevatedButton(
                        onPressed: () {
                          Get.to(() => const UploadDocumentScreen())?.then((_) => _loadDisputes());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButtonColor,
                          padding: EdgeInsets.symmetric(
                            horizontal: 32.w,
                            vertical: 12.h,
                          ),
                        ),
                        child: const Text(
                          'Create Dispute',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: disputes.length,
                itemBuilder: (context, index) {
                  final dispute = disputes[index];
                  return DisputeCard(dispute: dispute);
                },
              );
            },
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => const UploadDocumentScreen())?.then((_) => _loadDisputes());
        },
        backgroundColor: AppColors.primaryButtonColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class DisputeCard extends StatelessWidget {
  final DisputeModel dispute;

  const DisputeCard({
    super.key,
    required this.dispute,
  });

  String _formatDate(DateTime dateTime) {
    return DateFormat('MMM d, yyyy').format(dateTime);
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
    return Card(
      margin: EdgeInsets.only(bottom: 16.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    dispute.title,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: _getStatusColor(),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _getStatusText(),
                    style: TextStyle(
                      color: _getStatusColor(),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              'Created on ${_formatDate(dispute.createdAt.toDate())}',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              dispute.description,
              style: TextStyle(fontSize: 14.sp),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (dispute.status != DisputeStatus.pending && dispute.adminComment != null) ...[
              SizedBox(height: 16.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Admin Response:',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      dispute.adminComment!,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (dispute.pdfUrl != null)
                  OutlinedButton.icon(
                    onPressed: () {
                      Get.to(() => PDFViewerScreen(
                        pdfUrl: dispute.pdfUrl!,
                        title: dispute.title,
                      ));
                    },
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('View PDF'),
                  ),
                if (dispute.status == DisputeStatus.approved && dispute.postGridResponse != null) ...[
                  SizedBox(width: 8.w),
                  OutlinedButton.icon(
                    onPressed: () async {
                      // Show tracking information dialog with loading state
                      final controller = Get.find<DisputeController>();
                      String statusMessage = 'Loading letter status...';
                      
                      Get.dialog(
                        AlertDialog(
                          title: const Text('Letter Status'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (dispute.postGridResponse != null) ...[
                                Text('Status: ${dispute.postGridResponse?['status'] ?? 'Unknown'}'),
                                SizedBox(height: 8.h),
                                Text('Description: ${dispute.postGridResponse?['description'] ?? 'N/A'}'),
                                SizedBox(height: 8.h),
                                Text('Created: ${DateFormat('MMM d, yyyy h:mm a').format(DateTime.parse(dispute.postGridResponse?['createdAt'] ?? DateTime.now().toIso8601String()))}'),
                                SizedBox(height: 8.h),
                                Text('Envelope Type: ${dispute.postGridResponse?['envelopeType'] ?? 'Standard'}'),
                                SizedBox(height: 8.h),
                                Text('Color: ${dispute.postGridResponse?['color'] == true ? 'Yes' : 'No'}'),
                                SizedBox(height: 8.h),
                                Text('Double Sided: ${dispute.postGridResponse?['doubleSided'] == true ? 'Yes' : 'No'}'),
                              ] else ...[
                                const Text('No tracking information available'),
                              ],
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Get.back(),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.track_changes),
                    label: const Text('Track Letter'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
} 