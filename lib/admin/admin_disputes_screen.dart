import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/controller/dispute_controller.dart';
import 'package:swappin_numbers/dean_office/model/dispute_model.dart';
import 'package:swappin_numbers/common/pdf_viewer_screen.dart';

import '../onboarding_screens/on_boarding.dart';
import 'admin_content_management_screen.dart';

class AdminDisputesScreen extends StatefulWidget {
  const AdminDisputesScreen({super.key});

  @override
  State<AdminDisputesScreen> createState() => _AdminDisputesScreenState();
}

class _AdminDisputesScreenState extends State<AdminDisputesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DisputeController _disputeController = Get.put(DisputeController());
  void _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) {
          return const OnBoardingScreens();
        },
      ));
      log('User logged out successfully');
    } catch (e) {
      log('Logout failed: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Disputes'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Approved'),
            Tab(text: 'Rejected'),
          ],
        ),
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(
                FirebaseAuth.instance.currentUser?.displayName ?? 'Admin',
              ),
              accountEmail: Text(
                FirebaseAuth.instance.currentUser?.email ?? '',
              ),
              currentAccountPicture: CircleAvatar(
                backgroundImage: NetworkImage(
                  FirebaseAuth.instance.currentUser?.photoURL ??
                      'https://via.placeholder.com/150',
                ),
              ),
              decoration: const BoxDecoration(
                color: AppColors.primaryButtonColor,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.manage_accounts),
              title: const Text('Manage Content'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Get.to(() => const AdminContentManagementScreen());
              },
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Pending tab
          DisputeListTab(status: DisputeStatus.pending),

          // Approved tab
          DisputeListTab(status: DisputeStatus.approved),

          // Rejected tab
          DisputeListTab(status: DisputeStatus.rejected),
        ],
      ),
    );
  }
}

class DisputeListTab extends StatelessWidget {
  final DisputeStatus status;

  DisputeListTab({
    super.key,
    required this.status,
  });

  final DisputeController _disputeController = Get.find<DisputeController>();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DisputeModel>>(
      stream: _disputeController.getAllDisputesStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CustomLoadingIndicator(size: 25.w));
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        final allDisputes = snapshot.data ?? [];
        final filteredDisputes =
            allDisputes.where((d) => d.status == status).toList();

        if (filteredDisputes.isEmpty) {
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
                  'No ${status.toString().split('.').last} disputes',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: filteredDisputes.length,
          itemBuilder: (context, index) {
            final dispute = filteredDisputes[index];
            return AdminDisputeCard(dispute: dispute);
          },
        );
      },
    );
  }
}

class AdminDisputeCard extends StatelessWidget {
  final DisputeModel dispute;

  const AdminDisputeCard({
    super.key,
    required this.dispute,
  });

  String _formatDate(DateTime dateTime) {
    return DateFormat('dd MMMM, yyyy').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    // Set status display properties based on the dispute status
    String statusText;
    Color statusBgColor;
    Color statusTextColor;

    switch (dispute.status) {
      case DisputeStatus.pending:
        statusText = 'Need Review';
        statusBgColor = const Color(0xFFE5F8ED);
        statusTextColor = const Color(0xFF4CAF50);
        break;
      case DisputeStatus.approved:
        statusText = 'Approved';
        statusBgColor = const Color(0xFFE3F2FD);
        statusTextColor = const Color(0xFF2196F3);
        break;
      case DisputeStatus.rejected:
        statusText = 'Rejected';
        statusBgColor = const Color(0xFFFFEBEE);
        statusTextColor = const Color(0xFFE53935);
        break;
    }

    return Card(
      margin: EdgeInsets.only(bottom: 16.h),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(dispute.userAvatar),
                  radius: 20.r,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dispute.userName,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14.r,
                            color: Colors.blue[300],
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            _formatDate(dispute.createdAt.toDate()),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusTextColor,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              dispute.title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 16.h),
            Text(
              dispute.description,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 16.h),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                height: 36.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18.r),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF444B8C),
                      Color(0xFFF36F56),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF36F56).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.to(() => DisputeDetailScreen(dispute: dispute));
                  },
                  icon: Icon(Icons.arrow_forward_ios,
                      color: Colors.white, size: 14.r),
                  label: Text(
                    'View Detail',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DisputeDetailScreen extends StatefulWidget {
  final DisputeModel dispute;

  const DisputeDetailScreen({
    super.key,
    required this.dispute,
  });

  @override
  State<DisputeDetailScreen> createState() => _DisputeDetailScreenState();
}

class _DisputeDetailScreenState extends State<DisputeDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final DisputeController _disputeController = Get.find<DisputeController>();
  bool _isLoading = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _approveDispute() async {
    if (_commentController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please provide a comment for the user',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await _disputeController.approveDispute(
        widget.dispute.id,
        _commentController.text,
      );

      if (success) {
        Get.back();
        Get.snackbar(
          'Success',
          'Dispute approved and sent to PostGrid',
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to approve dispute',
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _rejectDispute() async {
    if (_commentController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please provide a reason for rejection',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await _disputeController.rejectDispute(
        widget.dispute.id,
        _commentController.text,
      );

      if (success) {
        Get.back();
        Get.snackbar(
          'Success',
          'Dispute rejected',
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to reject dispute',
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatDate(DateTime dateTime) {
    return DateFormat('MMM d, yyyy, h:mm a').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    print(widget.dispute.pdfUrls);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dispute Details'),
      ),
      body: _isLoading
          ? Center(child: CustomLoadingIndicator(size: 25.w))
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User info
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundImage:
                            NetworkImage(widget.dispute.userAvatar),
                        radius: 24.r,
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.dispute.userName,
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'User ID: ${widget.dispute.userId}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  // Dispute info
                  Text(
                    'Dispute Information',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _infoItem('Status', _getStatusText(widget.dispute.status)),
                  _infoItem('Created At',
                      _formatDate(widget.dispute.createdAt.toDate())),
                  if (widget.dispute.reviewedAt != null)
                    _infoItem('Reviewed At',
                        _formatDate(widget.dispute.reviewedAt!.toDate())),

                  SizedBox(height: 24.h),

                  // Title and content
                  Text(
                    'Dispute Content',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),

                  Text(
                    'Title',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      widget.dispute.title,
                      style: TextStyle(
                        fontSize: 16.sp,
                      ),
                    ),
                  ),

                  SizedBox(height: 16.h),
                  Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      widget.dispute.description,
                      style: TextStyle(
                        fontSize: 16.sp,
                      ),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  SizedBox(height: 24.h),

                  // PDF view buttons
                  if (widget.dispute.pdfUrls.isNotEmpty) ...[
                    Text(
                      'Attached Documents',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    ...widget.dispute.pdfUrls.asMap().entries.map((entry) {
                      final index = entry.key;
                      final pdfUrl = entry.value;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // Launch PDF viewer
                              Get.to(() => PDFViewerScreen(
                                    pdfUrl: pdfUrl,
                                    title:
                                        '${widget.dispute.title} - Document ${index + 1}',
                                  ));
                            },
                            icon: const Icon(Icons.picture_as_pdf),
                            label: Text('View PDF Document ${index + 1}'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryButtonColor,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 10.h,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                    SizedBox(height: 24.h),
                  ],

                  // Admin response section
                  if (widget.dispute.status == DisputeStatus.pending) ...[
                    Text(
                      'Review this Dispute',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        labelText: 'Comment for the user',
                        // hintText: 'Provide feedback or reason for approval/rejection',

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      maxLines: 3,
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _rejectDispute,
                            icon: const Icon(Icons.close),
                            label: const Text('Reject'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _approveDispute,
                            icon: const Icon(Icons.check),
                            label: const Text('Approve & Send'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Text(
                      'Admin Response',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: widget.dispute.status == DisputeStatus.approved
                              ? Colors.green
                              : Colors.red,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                widget.dispute.status == DisputeStatus.approved
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: widget.dispute.status ==
                                        DisputeStatus.approved
                                    ? Colors.green
                                    : Colors.red,
                                size: 20.r,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                widget.dispute.status == DisputeStatus.approved
                                    ? 'Approved'
                                    : 'Rejected',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: widget.dispute.status ==
                                          DisputeStatus.approved
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            widget.dispute.adminComment ??
                                'No comment provided',
                            style: TextStyle(
                              fontSize: 14.sp,
                            ),
                          ),
                          if (widget.dispute.status == DisputeStatus.approved &&
                              widget.dispute.postGridResponse != null) ...[
                            SizedBox(height: 16.h),
                            Text(
                              'PostGrid Response',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Letter has been sent through PostGrid service.',
                              style: TextStyle(
                                fontSize: 14.sp,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _infoItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[700],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(DisputeStatus status) {
    switch (status) {
      case DisputeStatus.approved:
        return 'Approved';
      case DisputeStatus.rejected:
        return 'Rejected';
      case DisputeStatus.pending:
      default:
        return 'Pending Review';
    }
  }
}
