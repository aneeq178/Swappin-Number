import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/ai_buddy/controller/chat_controller.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/view/credit_dispute_letter.dart';

class DisputeDetailsScreen extends StatefulWidget {
  const DisputeDetailsScreen({super.key});

  @override
  State<DisputeDetailsScreen> createState() => _DisputeDetailsScreenState();
}

class _DisputeDetailsScreenState extends State<DisputeDetailsScreen> {
  final chatController = Get.put(ChatController());
  bool _isLoading = false;

  // Dropdown values
  String? selectedAccountType;
  String? selectedFCRASection;
  String? selectedMetro2Section;
  String? selectedCivilCaseLaw;
  String? selectedDemands;

  // Dropdown options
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

  List<Map<String, dynamic>> accounts = [
    {
      'creditorName': TextEditingController(),
      'accountNumber': TextEditingController(),
      'selectedAccountType': null,
      'selectedFCRASection': null,
      'selectedMetro2Section': null,
      'selectedCivilCaseLaw': null,
      'selectedDemands': null,
    }
  ];

  void _addAccount() {
    setState(() {
      accounts.add({
        'creditorName': TextEditingController(),
        'accountNumber': TextEditingController(),
        'selectedAccountType': null,
        'selectedFCRASection': null,
        'selectedMetro2Section': null,
        'selectedCivilCaseLaw': null,
        'selectedDemands': null,
      });
    });
  }

  void _removeAccount(int index) {
    if (accounts.length > 1) {
      setState(() {
        accounts.removeAt(index);
      });
    } else {
      Get.snackbar("Error", "At least one account detail is mandatory");
    }
  }

  void _generateLetter() async {
    // Form validation - skip if credit report data exists
    if (AppData.shared.rawTextList.isEmpty || AppData.shared.rawTextList.toString().trim() == '[]') {
      for (var account in accounts) {
        if (account['creditorName']!.text.isEmpty ||
            account['accountNumber']!.text.isEmpty) {
          Get.snackbar("Error", "Please fill all required fields");
          return;
        }
      }
    }

    setState(() => _isLoading = true);

    try {
      final accountDetails = accounts.map((account) {
        return {
          'creditorName': account['creditorName']!.text,
          'accountNumber': account['accountNumber']!.text,
          'disputeReason': account['selectedAccountType'] ?? '',
          'FCRA': account['selectedFCRASection'] ?? '',
          'Metro2': account['selectedMetro2Section'] ?? '',
          'CivilCase': account['selectedCivilCaseLaw'] ?? '',
          'demand': account['selectedDemands'] ?? '',
        };
      }).toList();

      log("Account details: $accountDetails");
      log("First creditor name: '${accountDetails.first['creditorName']}'");
      log("First account number: '${accountDetails.first['accountNumber']}'");
      
      // Improved check for non-empty account data
      bool hasAccountData = false;
      for (var account in accountDetails) {
        if (account['creditorName'].toString().trim().isNotEmpty || 
            account['accountNumber'].toString().trim().isNotEmpty) {
          hasAccountData = true;
          break;
        }
      }
      
      log("Has account data: $hasAccountData");

      // Get default values for the letter
      String nameToUse = '';
      String accountNumberToUse = '';
      String disputeReasonToUse = '';
      String fcraToUse = '';
      String demandToUse = '';
      String civilCaseToUse = '';
      String metro2ToUse = '';
      
      if (hasAccountData) {
        var firstAccount = accountDetails.firstWhere(
            (account) => account['creditorName'].toString().trim().isNotEmpty || 
                         account['accountNumber'].toString().trim().isNotEmpty,
            orElse: () => accountDetails.first);
            
        nameToUse = firstAccount['creditorName'];
        accountNumberToUse = firstAccount['accountNumber'];
        disputeReasonToUse = firstAccount['disputeReason'];
        fcraToUse = firstAccount['FCRA'];
        demandToUse = firstAccount['demand'];
        civilCaseToUse = firstAccount['CivilCase'];
        metro2ToUse = firstAccount['Metro2'];
      }

      final generatedLetter = await chatController.sendMessageGPT(
        hasAccountData: hasAccountData,
        name: nameToUse,
        accountNumber: accountNumberToUse,
        accounts: accountDetails,
        creditReport: AppData.shared.rawTextList.toString(),
        address: '',
        zipCode: '',
        emailAddress: '',
        date:
            "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}",
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CreditDisputeLetterScreen(
            accounts: accountDetails,
            name: nameToUse,
            accountNumber: accountNumberToUse,
            bankName: '',
            address: '',
            zipCode: '',
            emailAddress: '',
            disputeReason: disputeReasonToUse,
            natureOfDispute: AppData.shared.rawTextList.toString(),
            otherReason: '',
            date:
                "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}",
            letter: generatedLetter,
            FCRA: fcraToUse,
            demand: demandToUse,
            CivilCase: civilCaseToUse,
            Metro2: metro2ToUse,
            hasAccountData:hasAccountData,
          ),
        ),
      );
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
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text('Dispute Details',
                    style:
                        TextStyle(fontSize: 24.sp, color: const Color(0xFF425D9F))),
              ),
              SizedBox(height: 24.h),
              // Add notification about direct generation
              if (AppData.shared.rawTextList.isNotEmpty && AppData.shared.rawTextList.toString() != '[]')
                Container(
                  padding: EdgeInsets.all(12.r),
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          'Credit report data detected. You can generate a dispute directly without adding account details.',
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      ),
                    ],
                  ),
                ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: accounts.length,
                itemBuilder: (context, index) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Account ${index + 1}',
                              style: TextStyle(fontSize: 16.sp)),
                          if (accounts.length > 1)
                            IconButton(
                              icon:
                                  const Icon(Icons.remove_circle, color: Colors.red),
                              onPressed: () => _removeAccount(index),
                            ),
                        ],
                      ),
                      _buildTextField(
                          'Creditors Name', accounts[index]['creditorName']!),
                      _buildTextField(
                          'Account Number', accounts[index]['accountNumber']!),
                      // Account Type Dropdown
                      _buildDropdown('Account Type', accountTypes,
                          accounts[index]['selectedAccountType'], (value) {
                        setState(() {
                          accounts[index]['selectedAccountType'] = value;
                          accounts[index]['selectedFCRASection'] = null;
                          accounts[index]['selectedMetro2Section'] = null;
                          accounts[index]['selectedCivilCaseLaw'] = null;
                          accounts[index]['selectedDemands'] = null;
                        });
                      }),

                      // FCRA Section Dropdown
                      if (accounts[index]['selectedAccountType'] != null)
                        _buildDropdown(
                            'FCRA Section',
                            fcraSections[accounts[index]
                                    ['selectedAccountType']] ??
                                [],
                            accounts[index]['selectedFCRASection'], (value) {
                          setState(() =>
                              accounts[index]['selectedFCRASection'] = value);
                        }),

                      // Metro 2 Section Dropdown
                      if (accounts[index]['selectedAccountType'] != null)
                        _buildDropdown(
                            'Metro 2 Section',
                            metro2Sections[accounts[index]
                                    ['selectedAccountType']] ??
                                [],
                            accounts[index]['selectedMetro2Section'], (value) {
                          setState(() =>
                              accounts[index]['selectedMetro2Section'] = value);
                        }),

                      // Civil Case Law Dropdown
                      if (accounts[index]['selectedAccountType'] != null)
                        _buildDropdown(
                            'Civil Case Law',
                            civilCaseLaws[accounts[index]
                                    ['selectedAccountType']] ??
                                [],
                            accounts[index]['selectedCivilCaseLaw'], (value) {
                          setState(() =>
                              accounts[index]['selectedCivilCaseLaw'] = value);
                        }),

                      // Your Demands Dropdown
                      if (accounts[index]['selectedAccountType'] != null)
                        _buildDropdown(
                            'Your Demands',
                            demands[accounts[index]['selectedAccountType']] ??
                                [],
                            accounts[index]['selectedDemands'], (value) {
                          setState(
                              () => accounts[index]['selectedDemands'] = value);
                        }),
                    ],
                  );
                },
              ),
              SizedBox(height: 10.h),
              ElevatedButton(
                onPressed: _addAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButtonColor,
                  minimumSize: Size(double.infinity, 50.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text('Add New Account',
                    style: TextStyle(fontSize: 16.sp, color: Colors.white)),
              ),
              SizedBox(height: 40.h),
              ElevatedButton(
                onPressed: _isLoading ? null : _generateLetter,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButtonColor,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 16.sp)),
        SizedBox(height: 8.h),
        SizedBox(
          width: 1.sw,
          height: 48.h,
          child: TextField(
            controller: controller,
            decoration: _inputDecoration(),
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? value,
      Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 16.sp)),
        SizedBox(height: 8.h),
        SizedBox(
          child: DropdownButtonFormField<String>(
            value: value,
            items: items.map((String item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: onChanged,
            decoration: _inputDecoration(),
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
    );
  }

  @override
  void dispose() {
    for (var account in accounts) {
      account['creditorName']!.dispose();
      account['accountNumber']!.dispose();
    }
    super.dispose();
  }
}
