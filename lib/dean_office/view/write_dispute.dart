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
  List<String?> _selectedAccountTypes = [];
  List<String?> _selectedFcraSections = [];
  List<String?> _selectedMetro2Sections = [];
  List<String?> _selectedCivilCaseLaws = [];

  // Manual accounts
  List<Map<String, dynamic>> _manualAccounts = [];
  // Round and final dispute tracking
  int _currentRound = 1;
  bool _isFinalDispute = false;

  // Account types mapping
  final List<String> accountTypes = [
    'Late Payments',
    'Student Loans',
    'Collections',
    'Medical Collections',
    'Charged-Off Accounts',
    'Repossessions',
    'Hard Inquiries',
    'Child Support',
    'Bankruptcy',
  ];

  final Map<String, List<String>> fcraSections = {
    'Late Payments': [
      '15 USC 1666(b): Obligations regarding correction of billing errors.',
      '15 USC 1637(b): Duty to provide accurate billing statements.',
      '15 USC 1681s-2: Responsibility to maintain accurate reporting by furnishers.',
      '15 USC 1681i: Requirements for reinvestigation of disputed information.',
      'FCRA § 623(a)(1)(A): Liability for inaccurate reporting of late payments.',
    ],
    'Student Loans': [
      'FCRA § 611(a): Right to dispute and correct inaccurate credit information.',
    ],
    'Collections': [
      '12 CFR 1006.34C: Validation of debt disclosure requirements.',
      '12 CFR 1006.6C: Communication protections under FDCPA.',
      '15 USC 1681e(b): Requirement for accurate reporting.',
      '15 USC 1681s-2(a): Furnisher duties to ensure accuracy.',
      'FCRA § 611(a): Right to dispute and demand investigation.',
    ],
    'Medical Collections': [
      '15 USC 1681i: Reinvestigation requirements.',
      '15 USC 1681s-2: Furnisher responsibilities.',
      '26 USC § 9816: Protection against reporting unresolved medical disputes.',
    ],
    'Charged-Off Accounts': [
      '15 USC 1681b(2): Permissible purposes for accessing reports.',
      '15 USC 1681(q): Unauthorized access protections.',
      '15 USC 1681c-2: Fraud alert and identity theft resolution.',
      'FCRA § 609: Validation of account ownership.',
    ],
    'Repossessions': [
      '15 USC 1681i: Right to dispute and reinvestigation.',
      '15 USC 1681s-2: Furnisher duties for accuracy.',
      'UCC9 Part 6: Regulations for secured transactions and repossessions.',
    ],
    'Hard Inquiries': [
      '15 USC 1681b(2): Consumer consent requirements.',
      '15 USC 1681(q): Prohibition of unauthorized access.',
      '15 USC 1681c-2: Fraud alerts and resolution.',
      'FCRA § 604: Permissible purpose.',
    ],
    'Child Support': [
      '15 USC 1681i: Reinvestigation requirements.',
      '15 USC 1681s-2: Furnisher duties.',
    ],
    'Bankruptcy': [
      '15 USC 1681b(2): Permissible purpose limitations.',
      '15 USC 1681(q): Protection against unauthorized access.',
      '18 USC 1028(A): Penalties for identity theft.',
      '15 USC 1681c-2: Fraud alert and resolution.',
    ],
  };

  final Map<String, List<String>> civilCaseLaws = {
    'Late Payments': [
      'Harris v. Mexican Specialty Foods, Inc.',
      'Gorman v. Wolpoff & Abramson, LLP',
      'Waldron v. U.S. Bank N.A.',
      'Saunders v. Branch Banking & Trust Co.',
      'Johnson v. MBNA America Bank, NA',
    ],
    'Student Loans': [
      'Gorman v. Wolpoff & Abramson, LLP',
      'Pintor v. Chase Bank USA, N.A.',
      'Hinkle v. Midland Credit Management, Inc.',
      'Drew v. Equifax Information Services, LLC',
      'Dennis v. BEH-1, LLC',
    ],
    'Collections': [
      'Waldron v. U.S. Bank N.A.',
      'Richardson v. Fleet Bank of Massachusetts',
      'Camacho v. Bridgeport Financial Inc.',
      'Clark v. Capital Credit & Collection Services, Inc.',
      'Tourgeman v. Collins Financial Services, Inc.',
    ],
    'Medical Collections': [
      'Drew v. Equifax Information Services, LLC',
      'Graziano v. Harrison',
      'Evon v. Law Offices of Sidney Mickell',
      'Heintz v. Jenkins',
      'Spokeo, Inc. v. Robins',
    ],
    'Charged-Off Accounts': [
      'Cohen v. Brown',
      'Dalton v. Capital Associated Industries, Inc.',
      'Sepulvado v. CSC Credit Services, Inc.',
      'Henson v. Santander Consumer USA Inc.',
      'Mangum v. Action Collection Service, Inc.',
    ],
    'Repossessions': [
      'Cohen v. Brown',
      'Vallies v. Sky Bank',
      'Rucker v. Davis',
      'Johnson v. Riddle',
      'Thomas v. Simpson & Son, Inc.',
    ],
    'Hard Inquiries': [
      'Smith v. Haines',
      'Pintos v. Pacific Creditors Association',
      'Dennis v. BEH-1, LLC',
      'Dalton v. Capital Associated Industries, Inc.',
      'Thomas v. TransUnion, LLC',
    ],
    'Child Support': [
      'Patterson v. TransUnion, LLC',
      'White v. Experian Information Solutions, Inc.',
      'Willis v. Capital Credit & Collection Service, Inc.',
      'Miller v. TransUnion, LLC',
      'Anderson v. Capital One Bank',
    ],
    'Bankruptcy': [
      'Spokeo, Inc. v. Robins',
      'Cohen v. Brown',
      'Acosta v. TransUnion, LLC',
      'Hernandez v. Experian Information Solutions, Inc.',
      'Torres v. Chase Bank USA, N.A.',
    ],
  };

  final Map<String, List<String>> metro2Sections = {
    'Late Payments': [
      'Code 008: Late due to change of address, never received statement.',
      'Code 105: Disputes date of last payment/open/delinquency.',
      'Code 106: Disputes present/previous account status/payment history profile/payment rating.',
      'Code 112: Claims inaccurate information.',
      'Code XR: Mandatory deletion for unverifiable information.',
    ],
    'Student Loans': [
      'Code 001: Not his/her account.',
      'Code 023: Claims account closed.',
      'Code 024: Claims account closed by consumer.',
      'Code 107: Disputes special comment/compliance condition code/narrative remarks.',
      'Code XR: Mandatory deletion for unverifiable information.',
    ],
    'Collections': [
      'Code 001: Not his/her account.',
      'Code 006: Not aware of collection.',
      'Code 012: Claims paid original creditor before collection status.',
      'Code 014: Claims paid before collection status.',
      'Code 040: Account involved in litigation.',
      'Code XR: Mandatory deletion for unverifiable information.',
    ],
    'Medical Collections': [
      'Code 038: Claims active military duty.',
      'Code 039: Insurance claim delayed.',
      'Code 041: Claims victim of natural or declared disaster.',
      'Code 112: Claims inaccurate information.',
      'Code XR: Mandatory deletion for unverifiable information.',
    ],
    'Charged-Off Accounts': [
      'Code 010: Settlement or partial payments accepted.',
      'Code 012: Claims paid original creditor before collection status.',
      'Code 105: Disputes date of last payment/open/delinquency.',
      'Code 106: Disputes present/previous account status/payment history profile/payment rating.',
      'Code XR: Mandatory deletion for unverifiable information.',
    ],
    'Repossessions': [
      'Code 023: Claims account closed.',
      'Code 031: Contract canceled or rescinded.',
      'Code 037: Account included in bankruptcy.',
      'Code 041: Claims victim of natural or declared disaster.',
      'Code XR: Mandatory deletion for unverifiable information.',
    ],
    'Hard Inquiries': [
      'Code 001: Not his/her account.',
      'Code 002: Belongs to another individual with the same/similar name.',
      'Code 103: True identity fraud/account fraudulently opened.',
      'Code 105: Disputes date of inquiry.',
      'Code XR: Mandatory deletion for unverifiable information.',
    ],
    'Child Support': [
      'Code 101: Not liable for account (e.g., belongs to ex-spouse).',
      'Code 105: Disputes date of payment or delinquency.',
      'Code 112: Claims inaccurate information.',
      'Code 107: Disputes compliance condition code/narrative remarks.',
      'Code XR: Mandatory deletion for unverifiable information.',
    ],
    'Bankruptcy': [
      'Code 019: Included in the bankruptcy of another person.',
      'Code 037: Account included in bankruptcy.',
      'Code 102: Account reaffirmed or not included in bankruptcy.',
      'Code 112: Claims inaccurate information.',
      'Code XR: Mandatory deletion for unverifiable information.',
    ],
  };

  final Map<String, List<String>> demands = {
    'Late Payments': [
    'Immediate deletion of all late payments that violate FCRA or Metro 2 guidelines.',
    '1,000 statutory penalty per FCRA violation.',
    ],
    'Student Loans': [
    'Verification of balances and statuses by the servicer.',
    'Immediate correction or deletion of inaccuracies.',
      '1,000 statutory penalty per FCRA violation.',
    ],
    'Collections': [
      'Account is unverifiable. Remove or Delete it from my consumer reports.',
    'Proof of debt ownership and itemized statements.',
    'Deletion for unverifiable debts under Metro 2.',
      '1,000 statutory penalty per FCRA violation.',
    ],
    'Medical Collections': [
    'Deletion of unverifiable medical collections.',
      '1,000 statutory penalty per FCRA violation.',
    ],
    'Charged-Off Accounts': [
    'Full transaction history and evidence of ownership.',
    'Deletion of unverifiable charged-off accounts.',
      '1,000 statutory penalty per FCRA violation.',
    ],
    'Repossessions': [
    'Proof of lawful repossession procedures.',
    'Deletion for non-compliance.',
      '1,000 statutory penalty per FCRA violation.',
    ],
    'Hard Inquiries': [
    'Proof of consumer authorization for each inquiry.',
    'Deletion of unauthorized inquiries.',
      '1,000 statutory penalty per FCRA violation.',
    ],
    'Child Support': [
    'Deletion of inaccurate child support data.',
      '1,000 statutory penalty per FCRA violation.',
    ],
    'Bankruptcy': [
    'Immediate update of discharged debts status.',
    'Deletion of improperly reported bankruptcy entries.',
      '1,000 statutory penalty per FCRA violation.',
    ],
  };

  @override
  void initState() {
    super.initState();
    if (widget.selectedIssues != null && widget.selectedIssues!.isNotEmpty) {
      _selectedDemands = List.filled(widget.selectedIssues!.length, null);
      _selectedAccountTypes = List.filled(widget.selectedIssues!.length, null);
      _selectedFcraSections = List.filled(widget.selectedIssues!.length, null);
      _selectedMetro2Sections = List.filled(widget.selectedIssues!.length, null);
      _selectedCivilCaseLaws = List.filled(widget.selectedIssues!.length, null);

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
    
    // Only add a manual account if no issues are selected (pure manual mode)
    if (widget.selectedIssues == null || widget.selectedIssues!.isEmpty) {
      _addManualAccount();
    }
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
        'selectedAccountType': null,
        'selectedFcraSection': null,
        'selectedMetro2Section': null,
        'selectedCivilCaseLaw': null,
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

  bool _areAllFieldsSelected() {
    // Check selected issues (only need demands for selected issues)
    bool selectedIssuesValid = widget.selectedIssues == null || 
        widget.selectedIssues!.isEmpty || 
        _selectedDemands.every((demand) => demand != null);
    
    // Check manual accounts (need all fields for manual accounts)
    bool manualAccountsValid = _manualAccounts.isEmpty || _manualAccounts.every((account) => 
        account['selectedDemand'] != null &&
        account['selectedAccountType'] != null &&
        account['selectedFcraSection'] != null &&
        account['selectedMetro2Section'] != null &&
        account['selectedCivilCaseLaw'] != null &&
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

  // Generate dispute letter using the new API format
  void _generateLetter() async {
    final token = await apiController.getAuthToken();
    // First, validate the form fields.
    if (!_formKey.currentState!.validate()) {
      Get.snackbar("Error", "Please correct the errors before proceeding.");
      return;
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

    // Check if all fields are selected
    if (!_areAllFieldsSelected()) {
      Get.snackbar("Error", "Please fill in all required fields for all accounts");
      return;
    }

    setState(() => _isLoading = true);

    try {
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

      // Prepare accounts array for the new API format
      List<Map<String, dynamic>> accountsArray = [];
      
      // Add selected issues
      if (hasSelectedIssues) {
        for (int i = 0; i < widget.selectedIssues!.length; i++) {
          final issue = widget.selectedIssues![i];
          accountsArray.add({
            'creditorName': _creditorControllers[i].text,
            'accountNumber': _accountNumberControllers[i].text,
            'accountType': _selectedAccountTypes[i],
            'fcraSection': _selectedFcraSections[i],
            'metro2Section': _selectedMetro2Sections[i],
            'caseLaw': _selectedCivilCaseLaws[i],
            'demands': _selectedDemands[i],
          });
        }
      }
      
      // Add manual accounts
      for (var account in _manualAccounts) {
        if (account['creditorController'].text.trim().isNotEmpty &&
            account['accountNumberController'].text.trim().isNotEmpty) {
          accountsArray.add({
            'creditorName': account['creditorController'].text,
            'accountNumber': account['accountNumberController'].text,
            'accountType': account['selectedAccountType'],
            'fcraSection': account['selectedFcraSection'],
            'metro2Section': account['selectedMetro2Section'],
            'caseLaw': account['selectedCivilCaseLaw'],
            'demands': account['selectedDemand'],
          });
        }
      }

      // Prepare user data for API matching the provided format
      Map<String, dynamic> userData = {
        'booksPurchased': currentUser.booksPurchased,
        'agreementPdfUrl': '',
        'countryCode': 'PK',
        'isSubscribedWithCourses': currentUser.isSubscribedWithCourses,
        'gender': currentUser.gender.isNotEmpty ? currentUser.gender : 'Male',
        'dateOfBirth': currentUser.dateOfBirth,
        'Country': 'PK',
        'followers': currentUser.followers,
        'state': 'Punjab',
        'following': currentUser.following,
        'phoneCode': currentUser.phoneCode.isNotEmpty ? currentUser.phoneCode : '+1',
        'ZIPCode': '40100',
        'SSN': '123678798',
        'address': currentUser.address,
        'name': capitalizedName,
        'isSubscribed': currentUser.isSubscribed,
        'subscriptionId': currentUser.subscriptionId,
        'subscriptionType': '',
        'phoneNumber': currentUser.phoneNumber,
        'blockedUsers': currentUser.blockedUsers,
        'City': 'Punjab',
        'id': currentUser.id,
        'email': currentUser.email,
        'userAvatar': currentUser.userAvatar,
        'token': token,
      };

      // Prepare the complete payload matching the provided format
      final requestPayload = {
        'accounts': accountsArray,
        'user': userData,
        'round': _currentRound,
        'final': _isFinalDispute,
      };

      log("Complete payload: ${jsonEncode(requestPayload)}");

      // Call the API with the new format
      final generatedLetter = await apiController.generateDisputeLetter(
        accounts: accountsArray,
        user: userData,
        round: _currentRound,
        isFinal: _isFinalDispute,
      );

      if (generatedLetter != null) {
        // Navigate to the letter screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CreditDisputeLetterScreen(
              accounts: accountsArray,
              name: capitalizedName,
              accountNumber: '',
              round: _currentRound,
              isFinal: _isFinalDispute,
             
              bankName: '',
              address: currentUser.address,
              zipCode: '40100', // Default value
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
              selectedIssuesForAPI: accountsArray,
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
                  _manualAccounts.isNotEmpty &&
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
                          "Manual mode: Fill in all account details and select from all available options to generate a comprehensive dispute letter.",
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
                          "Issues detected from credit report. Simply select your demands to generate targeted dispute letters.",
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
                                  borderSide: BorderSide(color: Colors.grey.shade700),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade700),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            // For selected issues (from credit report), only show demands dropdown
                            // Your Demand dropdown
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
                              items: [
                                // Show all available demands for selected issues
                                ...demands['Late Payments']!,
                                ...demands['Student Loans']!,
                                ...demands['Collections']!,
                                ...demands['Medical Collections']!,
                                ...demands['Charged-Off Accounts']!,
                                ...demands['Repossessions']!,
                                ...demands['Hard Inquiries']!,
                                ...demands['Child Support']!,
                                ...demands['Bankruptcy']!,
                              ].toSet().map((String demand) {
                                return DropdownMenuItem(
                                  value: demand,
                                  child: Text(
                                    demand,
                                    style: TextStyle(fontSize: 11.sp),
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
                            // Account Type dropdown
                            Text(
                              'Account Type',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            DropdownButtonFormField<String>(
                              value: account['selectedAccountType'],
                              hint: Text(
                                'Select account type',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14.sp,
                                ),
                              ),
                              items: accountTypes.map((String type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(
                                    type,
                                    style: TextStyle(fontSize: 12.sp),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  account['selectedAccountType'] = value;
                                  // Reset dependent dropdowns
                                  account['selectedFcraSection'] = null;
                                  account['selectedMetro2Section'] = null;
                                  account['selectedCivilCaseLaw'] = null;
                                  account['selectedDemand'] = null;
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
                            SizedBox(height: 16.h),
                            // FCRA Section dropdown
                            Text(
                              'FCRA Section',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            DropdownButtonFormField<String>(
                              value: account['selectedFcraSection'],
                              hint: Text(
                                'Select FCRA section',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14.sp,
                                ),
                              ),
                              items: account['selectedAccountType'] != null
                                  ? fcraSections[account['selectedAccountType']]!.map((String section) {
                                      return DropdownMenuItem(
                                        value: section,
                                        child: Text(
                                          section,
                                          style: TextStyle(fontSize: 11.sp),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                      );
                                    }).toList()
                                  : [],
                              onChanged: account['selectedAccountType'] != null
                                  ? (value) {
                                      setState(() {
                                        account['selectedFcraSection'] = value;
                                      });
                                    }
                                  : null,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                              isExpanded: true,
                            ),
                            SizedBox(height: 16.h),
                            // Metro 2 Section dropdown
                            Text(
                              'Metro 2 Section',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            DropdownButtonFormField<String>(
                              value: account['selectedMetro2Section'],
                              hint: Text(
                                'Select Metro 2 section',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14.sp,
                                ),
                              ),
                              items: account['selectedAccountType'] != null
                                  ? metro2Sections[account['selectedAccountType']]!.map((String section) {
                                      return DropdownMenuItem(
                                        value: section,
                                        child: Text(
                                          section,
                                          style: TextStyle(fontSize: 11.sp),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                      );
                                    }).toList()
                                  : [],
                              onChanged: account['selectedAccountType'] != null
                                  ? (value) {
                                      setState(() {
                                        account['selectedMetro2Section'] = value;
                                      });
                                    }
                                  : null,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                              isExpanded: true,
                            ),
                            SizedBox(height: 16.h),
                            // Civil Case Law dropdown
                            Text(
                              'Civil Case Law',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            DropdownButtonFormField<String>(
                              value: account['selectedCivilCaseLaw'],
                              hint: Text(
                                'Select civil case law',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14.sp,
                                ),
                              ),
                              items: account['selectedAccountType'] != null
                                  ? civilCaseLaws[account['selectedAccountType']]!.map((String caseLaw) {
                                      return DropdownMenuItem(
                                        value: caseLaw,
                                        child: Text(
                                          caseLaw,
                                          style: TextStyle(fontSize: 11.sp),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                      );
                                    }).toList()
                                  : [],
                              onChanged: account['selectedAccountType'] != null
                                  ? (value) {
                                      setState(() {
                                        account['selectedCivilCaseLaw'] = value;
                                      });
                                    }
                                  : null,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(color: Colors.grey.shade300),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                              ),
                              isExpanded: true,
                            ),
                            SizedBox(height: 16.h),
                            // Your Demand dropdown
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
                              items: account['selectedAccountType'] != null
                                  ? demands[account['selectedAccountType']]!.map((String demand) {
                                return DropdownMenuItem(
                                  value: demand,
                                  child: Text(
                                    demand,
                                          style: TextStyle(fontSize: 11.sp),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                );
                                    }).toList()
                                  : [],
                              onChanged: account['selectedAccountType'] != null
                                  ? (value) {
                                setState(() {
                                  account['selectedDemand'] = value;
                                });
                                    }
                                  : null,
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
              
              // Round and Final Dispute Controls
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Round',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextFormField(
                    initialValue: _currentRound.toString(),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (value) {
                      if (value.isNotEmpty) {
                        setState(() {
                          _currentRound = int.tryParse(value) ?? 1;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Enter round number to generate dispute',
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
                  Row(
                    children: [
                      Checkbox(
                        value: _isFinalDispute,
                        onChanged: (bool? value) {
                          setState(() {
                            _isFinalDispute = value ?? false;
                          });
                        },
                        activeColor: AppColors.primaryButtonColor,
                      ),
                      Expanded(
                        child: Text(
                          'Check this box if you want to mark it as a final dispute',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                ],
              ),
              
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
                onPressed: (_isLoading || !_areAllFieldsSelected()) ? null : _generateLetter,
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
