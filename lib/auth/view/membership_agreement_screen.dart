import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';
import 'package:swappin_numbers/constants/colors.dart';

class MembershipAgreementScreen extends StatefulWidget {
  const MembershipAgreementScreen({super.key});

  @override
  State<MembershipAgreementScreen> createState() =>
      _MembershipAgreementScreenState();
}

class _MembershipAgreementScreenState extends State<MembershipAgreementScreen> {
  bool _agreed = false;
  final TextEditingController _nameController = TextEditingController();
  String? _signatureImageUrl;
  Uint8List? _signatureBytes;

  String get _currentDate {
    final now = DateTime.now();
    return "${now.month}/${now.day}/${now.year}";
  }

  void _proceedToSignature() {
    if (_nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter your full name');
      return;
    }
    _showSignatureDialog();
  }

  void _showSignatureDialog() {
    final GlobalKey<SfSignaturePadState> signaturePadKey = GlobalKey();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Container(
            width: 0.9.sw,
            height: 0.7.sh,
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Digital Signature",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryButtonColor,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // Instructions
                Text(
                  "Please sign below with your finger or stylus",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),

                // Client Info
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Signing as: ${_nameController.text}",
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        "Date: $_currentDate",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                // Signature Pad
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: SfSignaturePad(
                        key: signaturePadKey,
                        backgroundColor: Colors.white,
                        strokeColor: Colors.black,
                        minimumStrokeWidth: 1.0,
                        maximumStrokeWidth: 3.0,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),

                SizedBox(height: 16.h),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          signaturePadKey.currentState!.clear();
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade600),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          "Clear",
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          "Cancel",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          // Check if signature pad has content by trying to get image
                          try {
                            ui.Image? signature =
                                await signaturePadKey.currentState!.toImage();
                            if (signature == null) {
                              Get.snackbar(
                                  'Error', 'Please provide your signature');
                              return;
                            }
                          } catch (e) {
                            Get.snackbar(
                                'Error', 'Please provide your signature');
                            return;
                          }

                          // Show loading
                          Get.dialog(
                            const Center(
                              child: CircularProgressIndicator(),
                            ),
                            barrierDismissible: false,
                          );

                          await _saveSignatureImage(signaturePadKey);

                          // Close loading and signature dialog
                          Get.back(); // Close loading
                          Navigator.of(context).pop(); // Close signature dialog
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButtonColor,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          "Save",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveSignatureImage(
      GlobalKey<SfSignaturePadState> signaturePadKey) async {
    try {
      // Convert signature to image
      ui.Image? signatureImage = await signaturePadKey.currentState!.toImage();
      if (signatureImage == null) {
        throw Exception('Failed to capture signature image');
      }

      // Convert image to bytes
      ByteData? byteData =
          await signatureImage.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Failed to convert signature to bytes');
      }

      Uint8List signatureBytes = byteData.buffer.asUint8List();

      // Upload to Firebase Storage
      final String fileName =
          'signatures/${DateTime.now().millisecondsSinceEpoch}_${_nameController.text.replaceAll(' ', '_')}.png';
      final Reference storageRef =
          FirebaseStorage.instance.ref().child(fileName);

      final UploadTask uploadTask = storageRef.putData(signatureBytes);
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      setState(() {
        _signatureImageUrl = downloadUrl;
        _signatureBytes = signatureBytes;
      });

      Get.snackbar(
        'Success',
        'Signature captured successfully!',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save signature: ${e.toString()}',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
      );
    }
  }

  void _submitAgreement() async {
    if (_signatureImageUrl == null) {
      Get.snackbar('Error', 'Please provide your signature first');
      _showSignatureDialog();
      return;
    }

    // Return the agreement data back to the previous screen
    Get.back(result: {
      'accepted': true,
      'name': _nameController.text.trim(),
      'signature':
          _nameController.text.trim(), // Keep text signature for compatibility
      'signatureImageUrl': _signatureImageUrl,
      'signatureBytes': _signatureBytes,
      'date': DateTime.now().toIso8601String(),
    });
  }

  void _declineAgreement() {
    Get.back(result: {
      'accepted': false,
      'name': '',
      'signature': '',
      'date': '',
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: _declineAgreement,
          icon: const Icon(Icons.close, color: Colors.black),
        ),
        title: Text(
          "Membership Agreement",
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              // Agreement Content
              Expanded(
                child: Container(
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
                              color: AppColors.primaryButtonColor,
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
                          "Parties: This Agreement is made between Swappin Numbers Academy, LLC (\"Company\") and the undersigned individual (${_nameController.text.isNotEmpty ? _nameController.text : 'Client'}).",
                          style: TextStyle(fontSize: 13.sp),
                        ),
                        SizedBox(height: 16.h),

                        // Section 1
                        Text(
                          "1. Scope of Services",
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "The Client is purchasing access to the Swappin Numbers Academy platform, which includes the following:",
                          style: TextStyle(fontSize: 13.sp),
                        ),
                        SizedBox(height: 8.h),
                        _buildBulletPoint("Self-Guided Credit Education Tools"),
                        _buildBulletPoint(
                            "Dispute assistance and document generation tools for: Collections, Charge-offs, Medical Bills, Late Payments, Hard Inquiries, Repossessions, Bankruptcies, Student Loans, Evictions, Public Records (e.g., liens, judgments)"),
                        _buildBulletPoint(
                            "AI-Powered Dispute Letter Generator - Auto-generates letters with FCRA references, case law, and Metro 2 compliance — formatted like legal briefs"),
                        _buildBulletPoint(
                            "Smart Upload & Account Marking System - Users upload credit reports, select accounts, and generate letters independently"),
                        _buildBulletPoint(
                            "Mailroom Dashboard - Track USPS statuses, print letters, and log dispute history"),
                        _buildBulletPoint(
                            "Built-in Learning - Access to eBooks and courses on credit repair, financial literacy, and how to launch a six-figure business"),
                        _buildBulletPoint(
                            "FratHouse Community - Post wins, get support, and interact with others in a private members-only feed"),
                        _buildBulletPoint(
                            "Referral Dashboard - Share your affiliate link, view referrals, and earn commissions from promoting the platform"),
                        SizedBox(height: 16.h),

                        // Section 2
                        Text(
                          "2. Legal Disclaimer",
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          "Swappin Numbers Academy is not a credit repair organization or law firm.",
                          style: TextStyle(
                              fontSize: 13.sp, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 8.h),
                        _buildBulletPoint(
                            "We do not provide legal advice or act on behalf of clients"),
                        _buildBulletPoint(
                            "All dispute letters are self-generated by the Client using tools provided"),
                        _buildBulletPoint(
                            "Any actions taken with credit bureaus or creditors are the sole responsibility of the Client"),
                        _buildBulletPoint(
                            "No guarantees are made regarding specific credit outcomes or deletions"),
                        SizedBox(height: 16.h),

                        // Section 3
                        Text(
                          "3. Membership Pricing",
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        _buildBulletPoint(
                            "Monthly Plan: \$97/month, billed every 30 days"),
                        _buildBulletPoint(
                            "Annual Plan: \$870/year, billed once per year"),
                        _buildBulletPoint(
                            "No hidden fees. Cancel anytime. No prorated refunds once billing occurs"),
                        SizedBox(height: 16.h),

                        // Section 4
                        Text(
                          "4. Credit Monitoring Requirement",
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.bold),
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
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        _buildBulletPoint(
                            "No chargebacks allowed. You agree not to dispute charges with your bank once service access has begun"),
                        _buildBulletPoint(
                            "Refunds will not be issued after login access is granted, due to the digital nature of the platform"),
                        SizedBox(height: 8.h),
                        Text(
                          "Violations may result in legal action and damages up to ten (10) times the subscription amount.",
                          style: TextStyle(
                              fontSize: 13.sp, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 16.h),

                        // Section 6
                        Text(
                          "6. Termination of Access",
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.bold),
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
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.bold),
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
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.bold),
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

              SizedBox(height: 16.h),

              // Signature Status Display
              if (_signatureImageUrl != null) ...[
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    border: Border.all(color: Colors.green.shade300),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade700,
                        size: 24.sp,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Signature Captured ✓",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800,
                              ),
                            ),
                            Text(
                              "Signed by: ${_nameController.text}",
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.green.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _showSignatureDialog,
                        child: Text(
                          "Re-sign",
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
              ],

              // Name Input and Agreement Checkbox
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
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
                      onChanged: (value) {
                        setState(() {}); // Rebuild to update the dynamic text
                      },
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

              SizedBox(height: 16.h),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _declineAgreement,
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
                  if (_signatureImageUrl == null) ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            (_agreed && _nameController.text.trim().isNotEmpty)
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
                  ] else ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submitAgreement,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButtonColor,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          "Submit Agreement",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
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
