import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auth/view/signup.dart';
import 'package:swappin_numbers/constants/colors.dart';

class MembershipAgreementDialog extends StatefulWidget {
  final Function(bool, String, String) onAccepted; // accepted, name, signature

  const MembershipAgreementDialog({super.key, required this.onAccepted});

  @override
  State<MembershipAgreementDialog> createState() => _MembershipAgreementDialogState();
}

class _MembershipAgreementDialogState extends State<MembershipAgreementDialog> {
  bool _agreed = false;
  bool _showSignature = false;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _signatureController = TextEditingController();

  String get _currentDate {
    final now = DateTime.now();
    return "${now.month}/${now.day}/${now.year}";
  }

  void _proceedToSignature() {
    if (_nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter your full name');
      return;
    }
    setState(() {
      _showSignature = true;
    });
  }

  void _submitAgreement() async {
    if (_signatureController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please type your full name as your signature');
      return;
    }
    
    if (_signatureController.text.trim().toLowerCase() != _nameController.text.trim().toLowerCase()) {
      Get.snackbar('Error', 'Signature must match your full name exactly');
      return;
    }
    
    widget.onAccepted(true, _nameController.text.trim(), _signatureController.text.trim());
    // Get.to(() => const SignUpScreen());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      child: Container(
        width: 0.9.sw,
        constraints: BoxConstraints(
          maxHeight: 0.9.sh,
          minHeight: 0.6.sh,
        ),
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "Membership Agreement",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryButtonColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!_showSignature)
                  IconButton(
                    onPressed: () {
                      widget.onAccepted(false, '', '');
                      // Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            
            if (!_showSignature) ...[
              // Agreement Content
              Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(vertical: 16.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            "Swappin Numbers Academy Membership Agreement",
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Center(
                          child: Text(
                            "Effective Date: $_currentDate",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "Parties: This Agreement is made between Swappin Numbers Academy, LLC (\"Company\") and the undersigned individual (${_nameController.text}).",
                          style: TextStyle(fontSize: 13.sp),
                        ),
                        SizedBox(height: 16.h),
                        
                        // Section 1
                        Text(
                          "1. Scope of Services",
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "The Client is purchasing access to the Swappin Numbers Academy platform, which includes the following:",
                          style: TextStyle(fontSize: 13.sp),
                        ),
                        SizedBox(height: 8.h),
                        _buildBulletPoint("Self-Guided Credit Education Tools"),
                        _buildBulletPoint("Dispute assistance and document generation tools for: Collections, Charge-offs, Medical Bills, Late Payments, Hard Inquiries, Repossessions, Bankruptcies, Student Loans, Evictions, Public Records (e.g., liens, judgments)"),
                        _buildBulletPoint("AI-Powered Dispute Letter Generator - Auto-generates letters with FCRA references, case law, and Metro 2 compliance — formatted like legal briefs"),
                        _buildBulletPoint("Smart Upload & Account Marking System - Users upload credit reports, select accounts, and generate letters independently"),
                        _buildBulletPoint("Mailroom Dashboard - Track USPS statuses, print letters, and log dispute history"),
                        _buildBulletPoint("Built-in Learning - Access to eBooks and courses on credit repair, financial literacy, and how to launch a six-figure business"),
                        _buildBulletPoint("FratHouse Community - Post wins, get support, and interact with others in a private members-only feed"),
                        _buildBulletPoint("Referral Dashboard - Share your affiliate link, view referrals, and earn commissions from promoting the platform"),
                        SizedBox(height: 16.h),
                        
                        // Section 2
                        Text(
                          "2. Legal Disclaimer",
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "Swappin Numbers Academy is not a credit repair organization or law firm.",
                          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 8.h),
                        _buildBulletPoint("We do not provide legal advice or act on behalf of clients"),
                        _buildBulletPoint("All dispute letters are self-generated by the Client using tools provided"),
                        _buildBulletPoint("Any actions taken with credit bureaus or creditors are the sole responsibility of the Client"),
                        _buildBulletPoint("No guarantees are made regarding specific credit outcomes or deletions"),
                        SizedBox(height: 16.h),
                        
                        // Section 3
                        Text(
                          "3. Membership Pricing",
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        _buildBulletPoint("Monthly Plan: \$97/month, billed every 30 days"),
                        _buildBulletPoint("Annual Plan: \$870/year, billed once per year"),
                        _buildBulletPoint("No hidden fees. Cancel anytime. No prorated refunds once billing occurs"),
                        SizedBox(height: 16.h),
                        
                        // Section 4
                        Text(
                          "4. Credit Monitoring Requirement",
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "Clients are required to maintain active SmartCredit or equivalent monitoring for best results. Without access to accurate reports, features like letter generation and dispute tracking may be limited.",
                          style: TextStyle(fontSize: 13.sp),
                        ),
                        SizedBox(height: 16.h),
                        
                        // Section 5
                        Text(
                          "5. Chargebacks & Refunds",
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        _buildBulletPoint("No chargebacks allowed. You agree not to dispute charges with your bank once service access has begun"),
                        _buildBulletPoint("Refunds will not be issued after login access is granted, due to the digital nature of the platform"),
                        SizedBox(height: 8.h),
                        Text(
                          "Violations may result in legal action and damages up to ten (10) times the subscription amount.",
                          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 16.h),
                        
                        // Section 6
                        Text(
                          "6. Termination of Access",
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "Either party may terminate the agreement at any time. If the Client violates the terms or misuses the platform, access may be revoked without refund.",
                          style: TextStyle(fontSize: 13.sp),
                        ),
                        SizedBox(height: 16.h),
                        
                        // Section 7
                        Text(
                          "7. Non-Compete Clause",
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "Client agrees not to replicate, consult for, or create a competing credit education or software platform for a period of 12 months after termination, within the United States.",
                          style: TextStyle(fontSize: 13.sp),
                        ),
                        SizedBox(height: 16.h),
                        
                        // Section 8
                        Text(
                          "8. Entire Agreement",
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "This Agreement constitutes the entire understanding between the Company and Client. No verbal agreements or outside promises are binding unless in writing.",
                          style: TextStyle(fontSize: 13.sp),
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Name Input and Agreement Checkbox - Shrink to fit
              Flexible(
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Client Information",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: "Full Legal Name",
                          hintText: "Enter your full legal name",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          prefixIcon: const Icon(Icons.person),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Checkbox(
                            value: _agreed,
                            onChanged: (value) {
                              setState(() {
                                _agreed = value ?? false;
                              });
                            },
                            fillColor: WidgetStateProperty.all(
                              _agreed ? AppColors.primaryButtonColor : null,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              "I have read and agree to the terms of this Membership Agreement",
                              style: TextStyle(fontSize: 13.sp),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: 16.h),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        widget.onAccepted(false, '', '');
                        // Get.to(() => const SignUpScreen());
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        "Decline",
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_agreed && _nameController.text.trim().isNotEmpty)
                          ? _proceedToSignature
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButtonColor,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        "Proceed to Sign",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Signature Section
              Expanded(
                child: Column(
                  children: [
                    Text(
                      "Digital Signature Required",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "Please type your full name below as your digital signature:",
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    SizedBox(height: 16.h),
                    
                    // Client Info Display
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Client Name: ${_nameController.text}",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            "Date: $_currentDate",
                            style: TextStyle(fontSize: 14.sp),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 16.h),
                    
                    // Signature Input Field
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8.r),
                        color: Colors.white,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Client Signature:",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          TextField(
                            controller: _signatureController,
                            decoration: InputDecoration(
                              hintText: "Type your full name exactly as entered above",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              prefixIcon: const Icon(Icons.draw),
                            ),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontFamily: 'Cursive',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            "Note: Your signature must match your full name exactly.",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey.shade600,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 16.h),
                    
                    // Important Notice
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        border: Border.all(color: Colors.orange.shade300),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber,
                            color: Colors.orange.shade700,
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              "By signing this agreement, you acknowledge that you understand and agree to be legally bound by all terms and conditions.",
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.orange.shade800,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 16.h),
                    
                    // Signature Action Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _showSignature = false;
                                _signatureController.clear();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade600),
                              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 30.w),
                            ),
                            child: Text(
                              "Back",
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        SizedBox(width: 16.w),
                       
                           ElevatedButton(
                            onPressed: _submitAgreement,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryButtonColor,
                              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 30.w),
                            ),
                            child: Text(
                              "Submit",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "• ",
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13.sp),
            ),
          ),
        ],
      ),
    );
  }
}

class MembershipAgreementHelper {
  static Future<Map<String, dynamic>> showMembershipAgreementDialog(BuildContext context) async {
    Map<String, dynamic>? result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return MembershipAgreementDialog(
          onAccepted: (accepted, name, signature) {
            Navigator.of(context).pop({
              'accepted': accepted,
              'name': name,
              'signature': signature,
              'date': DateTime.now().toIso8601String(),
            });
          },
        );
      },
    );
    return result ?? {'accepted': false, 'name': '', 'signature': '', 'date': ''};
  }
} 