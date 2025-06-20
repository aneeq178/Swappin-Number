import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/ai_buddy/controller/chat_controller.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/view/credit_dispute_letter.dart';
import 'package:swappin_numbers/auth/controller/api_controller.dart';
import 'package:swappin_numbers/dean_office/model/credit_report_model.dart';
import 'package:swappin_numbers/profile/controller/profile_controller.dart';
import 'dart:convert';

class DisputeDetailsScreen extends StatefulWidget {
  final List<Map<String, String>>? selectedIssues;
  
  const DisputeDetailsScreen({super.key, this.selectedIssues});

  @override
  State<DisputeDetailsScreen> createState() => _DisputeDetailsScreenState();
}

class _DisputeDetailsScreenState extends State<DisputeDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final chatController = Get.put(ChatController());
  final apiController = Get.put(APIController());
  final profileController = Get.put(ProfileController());
  bool _isLoading = false;

  // Controllers for editable fields
  List<TextEditingController> _creditorControllers = [];
  List<TextEditingController> _accountNumberControllers = [];

  // Track editability
  List<bool> _isCreditorEditable = [];
  List<bool> _isAccountNumberEditable = [];

  // List to store selected demands for each account
  List<String?> _selectedDemands = [];

  // Manual accounts
  List<Map<String, dynamic>> _manualAccounts = [];

  // Dropdown options for demands
  final List<String> demandOptions = [
    'Immediate deletion of all late payments that violate FCRA or Metro 2 guidelines.',
    '1,000 statutory penalty per FCRA violation.',
    'Verification of balances and statuses by the servicer.',
    'Immediate correction or deletion of inaccuracies.',
    'Proof of debt ownership and itemized statements.',
    'Deletion for unverifiable debts under Metro 2.',
    'Deletion of unverifiable medical collections.',
    'Full transaction history and evidence of ownership.',
    'Deletion of unverifiable charged-off accounts.',
    'Proof of lawful repossession procedures.',
    'Deletion for non-compliance.',
    'Proof of consumer authorization for each inquiry.',
    'Deletion of unauthorized inquiries.',
    'Deletion of inaccurate child support data.',
    'Immediate update of discharged debts status.',
    'Deletion of improperly reported bankruptcy entries.',
    'No legal basis for late payment. Remove now.',
    'Inaccurate account reporting. Please Delete Immediately.',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.selectedIssues != null && widget.selectedIssues!.isNotEmpty) {
      _selectedDemands = List.filled(widget.selectedIssues!.length, null);

      for (var issue in widget.selectedIssues!) {
        final creditor = issue['creditor'] ?? '';
        final accountNumber = issue['accountNumber'] ?? '';

        final isCreditorEditable = creditor.isEmpty || creditor == 'Unknown Creditor';
        final isAccountNumberEditable = accountNumber.isEmpty || accountNumber == 'N/A';

        _creditorControllers.add(TextEditingController(text: creditor));
        _accountNumberControllers.add(TextEditingController(text: accountNumber));

        _isCreditorEditable.add(isCreditorEditable);
        _isAccountNumberEditable.add(isAccountNumberEditable);
      }
    }
    
    // Always start with one manual account
    _addManualAccount();
  }

  @override
  void dispose() {
    for (var controller in _creditorControllers) {
      controller.dispose();
    }
    for (var controller in _accountNumberControllers) {
      controller.dispose();
    }
    for (var account in _manualAccounts) {
      account['creditorController']?.dispose();
      account['accountNumberController']?.dispose();
    }
    super.dispose();
  }

  void _addManualAccount() {
    setState(() {
      _manualAccounts.add({
        'creditorController': TextEditingController(),
        'accountNumberController': TextEditingController(),
        'selectedDemand': null,
      });
    });
  }

  void _removeManualAccount(int index) {
    if (_manualAccounts.length > 1) {
      setState(() {
        _manualAccounts[index]['creditorController']?.dispose();
        _manualAccounts[index]['accountNumberController']?.dispose();
        _manualAccounts.removeAt(index);
      });
    } else {
      Get.snackbar("Error", "At least one account is required");
    }
  }

  bool _areAllDemandsSelected() {
    // Check selected issues demands
    bool selectedIssuesValid = widget.selectedIssues == null || 
        widget.selectedIssues!.isEmpty || 
        _selectedDemands.every((demand) => demand != null);
    
    // Check manual accounts demands and required fields
    bool manualAccountsValid = _manualAccounts.every((account) => 
        account['selectedDemand'] != null &&
        account['creditorController'].text.trim().isNotEmpty &&
        account['accountNumberController'].text.trim().isNotEmpty);
    
    // At least one type of account must exist
    bool hasAnyAccounts = (widget.selectedIssues?.isNotEmpty ?? false) || 
        _manualAccounts.any((account) => 
            account['creditorController'].text.trim().isNotEmpty ||
            account['accountNumberController'].text.trim().isNotEmpty);
    
    return selectedIssuesValid && manualAccountsValid && hasAnyAccounts;
  }

  Color _getSeverityColor(String? severity) {
    switch (severity?.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  // Generate dispute letter using the new API
  void _generateLetter() async {
    // First, validate the form fields.
    if (!_formKey.currentState!.validate()) {
      Get.snackbar("Error", "Please correct the errors before proceeding.");
      return; // Validation failed, do not proceed.
    }

    // Check if we have any accounts at all
    bool hasSelectedIssues = widget.selectedIssues?.isNotEmpty ?? false;
    bool hasManualAccounts = _manualAccounts.any((account) => 
        account['creditorController'].text.trim().isNotEmpty &&
        account['accountNumberController'].text.trim().isNotEmpty);
    
    if (!hasSelectedIssues && !hasManualAccounts) {
      Get.snackbar("Error", "Please add at least one account or select issues from the credit report");
      return;
    }

    // Check if all demands are selected
    if (!_areAllDemandsSelected()) {
      Get.snackbar("Error", "Please select a demand for all accounts and fill in all required fields");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Prepare all issues for API (both selected and manual)
      List<Map<String, dynamic>> allIssuesForAPI = [];
      
      // Add selected issues
      if (hasSelectedIssues) {
        for (int i = 0; i < widget.selectedIssues!.length; i++) {
          final issue = widget.selectedIssues![i];
          allIssuesForAPI.add({
            'severity': issue['severity'] ?? 'Unknown',
            'issue': issue['issue'] ?? '',
            'creditor': _creditorControllers[i].text,
            'accountNumber': _accountNumberControllers[i].text,
            'recommendation': issue['recommendation'] ?? '',
            'demand': _selectedDemands[i],
          });
        }
      }
      
      // Add manual accounts
      for (var account in _manualAccounts) {
        if (account['creditorController'].text.trim().isNotEmpty &&
            account['accountNumberController'].text.trim().isNotEmpty) {
          allIssuesForAPI.add({
            'severity': 'Manual',
            'issue': 'Manually added account for dispute',
            'creditor': account['creditorController'].text,
            'accountNumber': account['accountNumberController'].text,
            'recommendation': '',
            'demand': account['selectedDemand'],
          });
        }
      }

      // Get current user data
      final currentUser = profileController.userModel.value;
      if (currentUser == null) {
        Get.snackbar("Error", "User data not found. Please login again.");
        return;
      }

      // Capitalize the user name
      String capitalizedName = currentUser.name.split(' ').map((word) => 
          word.isNotEmpty ? word[0].toUpperCase() + word.substring(1).toLowerCase() : word
      ).join(' ');

      // Prepare user data for API
      Map<String, dynamic> userData = {
        'SSN': '123678798', // You might want to get this from user data
        'email': currentUser.email,
        'name': capitalizedName,
        'address': currentUser.address,
        'phoneNumber': currentUser.phoneNumber,
        'dateOfBirth': currentUser.dateOfBirth,
        'gender': currentUser.gender,
      };

      log("All issues for API: $allIssuesForAPI");
      log("User data for API: $userData");

      // Call the new API
      final generatedLetter = await apiController.generateDisputeLetter(
        issues: allIssuesForAPI,
        user: userData,
      );

      if (generatedLetter != null) {
        // Navigate to the letter screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CreditDisputeLetterScreen(
              accounts: allIssuesForAPI,
              name: capitalizedName,
              accountNumber: '',
              bankName: '',
              address: currentUser.address,
              zipCode: '',
              emailAddress: currentUser.email,
              disputeReason: '',
              natureOfDispute: '',
              otherReason: '',
              date: "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}",
              letter: generatedLetter,
              FCRA: '',
              demand: '',
              CivilCase: '',
              Metro2: '',
              hasAccountData: true,
              selectedIssuesForAPI: allIssuesForAPI,
              userData: userData,
            ),
          ),
        );
      } else {
        Get.snackbar("Error", "Failed to generate dispute letter");
      }
    } catch (error) {
      log("Error generating letter: $error");
      Get.snackbar("Error", "Failed to generate letter");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Generate Dispute', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.r),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              Center(
                child: Text('Dispute Details',
                    style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w700, color: AppColors.primaryButtonColor)),
              ),
              SizedBox(height: 24.h),
              
              // Conditional Banners
              if ((widget.selectedIssues?.isEmpty ?? true) &&
                  _manualAccounts.length == 1 &&
                  _manualAccounts.first['creditorController'].text.isEmpty &&
                  _manualAccounts.first['accountNumberController'].text.isEmpty)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 0.r),
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.primaryButtonColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: AppColors.primaryButtonColor, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.primaryButtonColor,
                        size: 20.r,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          "No issues selected. Please add an account manually to generate a dispute letter.",
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.primaryButtonColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (widget.selectedIssues?.isNotEmpty ?? false)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 0.r),
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.primaryButtonColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: AppColors.primaryButtonColor, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.primaryButtonColor,
                        size: 20.r,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          "Credit report data detected. You can generate a dispute directly without adding account details.",
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.primaryButtonColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              SizedBox(height: 16.h),
              Expanded(
                child: ListView.builder(
                  itemCount: (widget.selectedIssues?.length ?? 0) + _manualAccounts.length,
                  itemBuilder: (context, index) {
                    // Check if this is a selected issue or manual account
                    bool isSelectedIssue = widget.selectedIssues != null && 
                        index < widget.selectedIssues!.length;
                    
                    if (isSelectedIssue) {
                      // Selected issue from credit report
                      final issue = widget.selectedIssues![index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 16.h),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey.shade300),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Account ${index + 1}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Creditor\'s Name',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: _creditorControllers[index],
                              readOnly: !_isCreditorEditable[index],
                              keyboardType: TextInputType.name,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s.-]')),
                              ],
                              validator: (value) {
                                if (_isCreditorEditable[index]) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter a creditor name';
                                  }
                                  if (value.contains(RegExp(r'[0-9]'))) {
                                    return 'Name cannot contain numbers';
                                  }
                                }
                                return null;
                              },
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: _isCreditorEditable[index]
                                    ? Colors.black87
                                    : Colors.grey.shade600,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: _isCreditorEditable[index]
                                    ? Colors.white
                                    : Colors.grey.shade100,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Account Number',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: _accountNumberControllers[index],
                              readOnly: !_isAccountNumberEditable[index],
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: (value) {
                                if (_isAccountNumberEditable[index] && (value == null || value.isEmpty)) {
                                  return 'Please enter an account number';
                                }
                                return null;
                              },
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: _isAccountNumberEditable[index]
                                    ? Colors.black87
                                    : Colors.grey.shade600,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: _isAccountNumberEditable[index]
                                    ? Colors.white
                                    : Colors.grey.shade100,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Your Demand',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            DropdownButtonFormField<String>(
                              value: _selectedDemands[index],
                              hint: Text(
                                'Select your demand',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14.sp,
                                ),
                              ),
                              items: demandOptions.map((String demand) {
                                return DropdownMenuItem(
                                  value: demand,
                                  child: Text(
                                    demand,
                                    style: TextStyle(fontSize: 12.sp),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedDemands[index] = value;
                                });
                              },
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                              isExpanded: true,
                            ),
                          ],
                        ),
                      );
                    } else {
                      // Manual account
                      final manualIndex = index - (widget.selectedIssues?.length ?? 0);
                      final account = _manualAccounts[manualIndex];
                      return Container(
                        margin: EdgeInsets.only(bottom: 16.h),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey.shade300),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Account ${index + 1}',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ),
                                if (_manualAccounts.length > 1 || (widget.selectedIssues?.isNotEmpty ?? false))
                                  IconButton(
                                    onPressed: () => _removeManualAccount(manualIndex),
                                    icon: Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                      size: 20.r,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Creditor\'s Name',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: account['creditorController'],
                              keyboardType: TextInputType.name,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s.-]')),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a creditor name';
                                }
                                if (value.contains(RegExp(r'[0-9]'))) {
                                  return 'Name cannot contain numbers';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                hintText: 'Enter Creditor\'s name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Account Number',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: account['accountNumberController'],
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter an account number';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                hintText: 'Enter account number',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Your Demand',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            DropdownButtonFormField<String>(
                              value: account['selectedDemand'],
                              hint: Text(
                                'Select your demand',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14.sp,
                                ),
                              ),
                              items: demandOptions.map((String demand) {
                                return DropdownMenuItem(
                                  value: demand,
                                  child: Text(
                                    demand,
                                    style: TextStyle(fontSize: 12.sp),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  account['selectedDemand'] = value;
                                });
                              },
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                              isExpanded: true,
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ),
              SizedBox(height: 16.h),
              
              // Add Account Button - Always visible
              Container(
                width: double.infinity,
                height: 40.h,
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primaryButtonColor),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButtonColor,
                    // shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: _addManualAccount,
                  child: Text(
                    'Add New Account',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              
              ElevatedButton(
                onPressed: (_isLoading || !_areAllDemandsSelected()) ? null : _generateLetter,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButtonColor,
                  disabledBackgroundColor: AppColors.primaryButtonColor.withOpacity(0.5),
                  minimumSize: Size(double.infinity, 50.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: _isLoading
                    ? CustomLoadingIndicator(size: 30.w)
                    : Text('Generate Now',
                        style: TextStyle(fontSize: 16.sp, color: Colors.white)),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
