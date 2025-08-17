import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../constants/colors.dart';
import '../controller/referral_controller.dart';
import '../model/referral_models.dart';

class ReferralUserDetailScreen extends StatefulWidget {
  final ReferralUser user;

  const ReferralUserDetailScreen({
    super.key,
    required this.user,
  });

  @override
  _ReferralUserDetailScreenState createState() => _ReferralUserDetailScreenState();
}

class _ReferralUserDetailScreenState extends State<ReferralUserDetailScreen> {
  final ReferralController controller = Get.find<ReferralController>();
  EligibilityStatus? eligibilityStatus;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEligibilityStatus();
  }

  Future<void> _loadEligibilityStatus() async {
    final status = await controller.checkEligibility(widget.user);
    setState(() {
      eligibilityStatus = status;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'User Details',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  // Profile Section
                  _buildProfileSection(),
                  SizedBox(height: 24.h),
                  
                  // User Detail Card
                  _buildUserDetailCard(),
                  SizedBox(height: 24.h),
                  
                  // Progress Section
                  _buildProgressSection(),
                  SizedBox(height: 24.h),
                  
                  // Action Button
                  _buildActionButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileSection() {
    return Column(
      children: [
        // Profile Avatar
        Container(
          width: 120.w,
          height: 120.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 60.w,
            backgroundImage: widget.user.userAvatar != null
                ? NetworkImage(widget.user.userAvatar!)
                : null,
            backgroundColor: AppColors.primaryButtonColor,
            child: widget.user.userAvatar == null
                ? Text(
                    widget.user.name.isNotEmpty 
                        ? widget.user.name.split(' ').map((e) => e[0]).take(2).join().toUpperCase()
                        : 'U',
                    style: TextStyle(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildUserDetailCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.primaryButtonColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'User Detail',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16.h),
          _buildDetailRow('User Name:', widget.user.name),
          SizedBox(height: 12.h),
          _buildDetailRow(
            'Sign up Date:',
            widget.user.createdAt != null
                ? '${widget.user.createdAt!.day}/${widget.user.createdAt!.month}/${widget.user.createdAt!.year}'
                : 'N/A',
          ),
          SizedBox(height: 12.h),
          _buildDetailRow('Email:', widget.user.email),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.white70,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Referral progress',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16.h),
        
        // Payment Progress Card - Only show for monthly subscriptions
        if (widget.user.subscriptionType?.toLowerCase() == "months") ...[
          _buildProgressCard(
            'User stays active with 3 on-time payments',
            _buildPaymentProgress(),
          ),
          SizedBox(height: 16.h),
        ],
        
        // Active Days Progress Card
        _buildProgressCard(
          widget.user.subscriptionType?.toLowerCase() == "annual" 
              ? 'Commission eligibility (only after 90 days active)'
              : 'Commission eligibility (only after 3 months paid)',
          _buildActiveDaysProgress(),
        ),
      ],
    );
  }

  Widget _buildProgressCard(String title, Widget progressWidget) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 16.h),
          progressWidget,
        ],
      ),
    );
  }

  Widget _buildPaymentProgress() {
    return Column(
      children: [
        // Progress Bar
        Stack(
          children: [
            Container(
              height: 2.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(1.r),
              ),
            ),
            Container(
              height: 2.h,
              width: double.infinity * controller.getPaymentProgress(widget.user.onTimePayments),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.purple, Colors.blue],
                ),
                borderRadius: BorderRadius.circular(1.r),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        
        // Progress Steps
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(3, (index) {
            final stepNumber = index + 1;
            final isCompleted = controller.isPaymentStepCompleted(stepNumber, widget.user.onTimePayments);
            
            return Column(
              children: [
                Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted 
                        ? AppColors.primaryButtonColor 
                        : Colors.grey[300],
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: isCompleted
                      ? Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 14.sp,
                        )
                      : null,
                ),
                SizedBox(height: 4.h),
                Text(
                  stepNumber.toString(),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildActiveDaysProgress() {
    final targetDays = [1, 30, 60, 90];
    
    return Column(
      children: [
        // Progress Bar
        Stack(
          children: [
            Container(
              height: 2.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(1.r),
              ),
            ),
            Container(
              height: 2.h,
              width: double.infinity * controller.getActiveDaysProgress(widget.user.activeDays),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.purple, Colors.blue],
                ),
                borderRadius: BorderRadius.circular(1.r),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        
        // Progress Steps
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: targetDays.map((days) {
            final isCompleted = controller.isActiveDaysStepCompleted(days, widget.user.activeDays);
            
            return Column(
              children: [
                Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted 
                        ? AppColors.primaryButtonColor 
                        : Colors.grey[300],
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: isCompleted
                      ? Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 14.sp,
                        )
                      : null,
                ),
                SizedBox(height: 4.h),
                Text(
                  days.toString(),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    if (eligibilityStatus == null) return const SizedBox.shrink();

    return Obx(() {
      if (controller.existingPayout.value != null) {
        return _buildPayoutStatusCard();
      }

      if (!eligibilityStatus!.isPayoutEligible) {
        return _buildNotEligibleCard();
      }

      if (eligibilityStatus!.canGetCashPayouts) {
        return _buildPayoutButtons();
      }

      return _buildSinglePayoutButton();
    });
  }

  Widget _buildNotEligibleCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.red, width: 2),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning,
            color: Colors.red,
            size: 24.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'Payout not eligible',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutStatusCard() {
    final payout = controller.existingPayout.value!;
    final payoutDate = controller.getPayoutDateString(payout.month, payout.year);
    
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (payout.status) {
      case PayoutStatus.pending:
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        statusText = 'Pending';
        break;
      case PayoutStatus.paid:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = 'Paid';
        break;
      case PayoutStatus.rejected:
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusText = 'Rejected';
        break;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: statusColor, width: 2),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                statusIcon,
                color: statusColor,
                size: 24.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                    if (payout.status == PayoutStatus.rejected && payout.rejectionReason != null)
                      Text(
                        'Reason: ${payout.rejectionReason}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: statusColor,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'Payout date: $payoutDate',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton(
            onPressed: controller.isPayoutPending.value
                ? null
                : () => controller.applyForPayout(widget.user, PayoutType.subscriptionDiscount),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryButtonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Apply for Subscription Discount',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton(
            onPressed: controller.isPayoutPending.value
                ? null
                : () => controller.applyForPayout(widget.user, PayoutType.cashPayout),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Apply for Cash Payout',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSinglePayoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: ElevatedButton(
        onPressed: controller.isPayoutPending.value
            ? null
            : () => controller.applyForPayout(widget.user, PayoutType.subscriptionDiscount),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryButtonColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: Text(
          'Apply for Subscription Discount',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
} 