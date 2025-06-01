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
import 'package:swappin_numbers/dean_office/view/dispute_detail_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:developer';

class UserDisputesScreen extends StatefulWidget {
  const UserDisputesScreen({super.key});

  @override
  State<UserDisputesScreen> createState() => _UserDisputesScreenState();
}

class _UserDisputesScreenState extends State<UserDisputesScreen>
    with SingleTickerProviderStateMixin {
  final DisputeController _disputeController = Get.put(DisputeController());
  late TabController _tabController;

  final List<String> _bureauTabs = ['Equifax', 'Experian', 'Transunion'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _bureauTabs.length, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {});
      }
    });
    _loadDisputes();
  }

  Future<void> _loadDisputes() async {
    await _disputeController.fetchUserDisputes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _bureauTabs.length,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Get.back(),
          ),
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.primaryButtonColor,
            unselectedLabelColor: Colors.grey[600],
            indicatorColor: AppColors.primaryButtonColor,
            indicatorWeight: 3.0,
            tabs: _bureauTabs.map((String name) => Tab(text: name)).toList(),
          ),
          actions: [],
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: _bureauTabs.map((String bureauName) {
                  return _buildDisputesList(bureauName);
                }).toList(),
              ),
            ),
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildDisputesList(String bureauName) {
    return RefreshIndicator(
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
            if (snapshot.connectionState == ConnectionState.waiting &&
                !_disputeController.isLoading.value) {
              return Center(child: CustomLoadingIndicator(size: 50.w));
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Error: ${snapshot.error}'),
              );
            }

            final allDisputes = snapshot.data ?? [];
            final filteredDisputes = allDisputes.where((dispute) {
              return dispute.bureauAddress
                      ?.toLowerCase()
                      .contains(bureauName.toLowerCase()) ??
                  false;
            }).toList();

            if (filteredDisputes.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.folder_off_outlined,
                      size: 70.w,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'No Disputes Yet',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Your submitted disputes will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              itemCount: filteredDisputes.length,
              itemBuilder: (context, index) {
                final dispute = filteredDisputes[index];
                return DisputeCard(dispute: dispute);
              },
            );
          },
        );
      }),
    );
  }

  Widget _buildBottomControls() {
    String selectedBureau = _bureauTabs[_tabController.index];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton.icon(
            onPressed: () {
              Get.to(() => const UploadDocumentScreen())
                  ?.then((_) => _loadDisputes());
            },
            icon: Icon(Icons.upload_file_outlined,
                color: AppColors.primaryButtonColor),
            label: Text(
              'Upload Pdf',
              style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColors.primaryButtonColor,
                  fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[200],
              minimumSize: Size(double.infinity, 50.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              elevation: 0,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.picture_as_pdf_outlined,
                  color: Colors.red[700], size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                '$selectedBureau-report',
                style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
              ),
            ],
          ),
        ],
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
                Icon(Icons.calendar_today_outlined,
                    size: 16.sp, color: Colors.grey[700]),
                SizedBox(width: 8.w),
                Text(
                  _formatDate(dispute.createdAt.toDate()),
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              'Dispute Title:',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
              ),
            ),
            Text(
              dispute.title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status:',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor().withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20.r),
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
              ],
            ),
            if (dispute.status != DisputeStatus.pending &&
                dispute.adminComment != null) ...[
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
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                if (dispute.pdfUrl != null)
                  Container(
                    // width: 120.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                        gradient: AppColors.primaryButtonGradient,
                        borderRadius: BorderRadius.circular(100.r)),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                      ),
                      // Change color if last page
                      onPressed: () {
                        // Get.to(() => PDFViewerScreen( // Previous navigation
                        //       pdfUrl: dispute.pdfUrl!,
                        //       title: dispute.title,
                        //     ));
                        Get.to(() => DisputeDetailScreen(dispute: dispute)); // New navigation
                      },
                      child: Row(
                        children: [
                          const Text(
                            'View Detail',
                            style: TextStyle(color: Colors.white),
                          ),
                          SizedBox(width: 10.w),
                          CircleAvatar(
                              radius: 10.r,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.arrow_outward_rounded,
                                color: Colors.black,
                                size: 15.r,
                              ))
                        ],
                      ),
                    ),
                  ),
                SizedBox(width: 10.w),
                if (dispute.status == DisputeStatus.approved &&
                    dispute.postGridResponse != null)
                  TextButton(
                    onPressed: () async {
                      Get.dialog(
                        AlertDialog(
                          title: const Text('Letter Status'),
                          content: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (dispute.postGridResponse != null) ...[
                                  Text(
                                      'Status: ${dispute.postGridResponse?['status'] ?? 'Unknown'}'),
                                  SizedBox(height: 8.h),
                                  Text(
                                      'Description: ${dispute.postGridResponse?['description'] ?? 'N/A'}'),
                                  SizedBox(height: 8.h),
                                  Text(
                                      'Created: ${DateFormat('MMM d, yyyy h:mm a').format(DateTime.parse(dispute.postGridResponse?['createdAt'] ?? DateTime.now().toIso8601String()))}'),
                                  SizedBox(height: 8.h),
                                  Text(
                                      'Envelope Type: ${dispute.postGridResponse?['envelopeType'] ?? 'Standard'}'),
                                  SizedBox(height: 8.h),
                                  Text(
                                      'Color: ${dispute.postGridResponse?['color'] == true ? 'Yes' : 'No'}'),
                                  SizedBox(height: 8.h),
                                  Text(
                                      'Double Sided: ${dispute.postGridResponse?['doubleSided'] == true ? 'Yes' : 'No'}'),
                                ] else ...[
                                  const Text(
                                      'No tracking information available'),
                                ],
                              ],
                            ),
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
                    child: Text(
                      'Tracking',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.primaryButtonColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
