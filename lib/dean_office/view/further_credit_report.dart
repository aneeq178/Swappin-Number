import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/view/write_dispute.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/ai_buddy/controller/chat_controller.dart';

import 'dart:math' as math;
import 'dart:developer';
import 'dart:convert';
import 'package:swappin_numbers/dean_office/view/user_disputes_screen.dart';
import 'package:swappin_numbers/ai_buddy/controller/local_storage_controller.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/auth/controller/api_controller.dart';
import 'package:swappin_numbers/dean_office/model/credit_report_model.dart';

class FurtherCreditReport extends StatefulWidget {
  const FurtherCreditReport({super.key});

  @override
  State<FurtherCreditReport> createState() => _FurtherCreditReportState();
}

class _FurtherCreditReportState extends State<FurtherCreditReport>
    with TickerProviderStateMixin {
  late TabController _tabController;
  List<String> bureauTabs = [];
  List<Widget> tabViews = [];
  List<String?> bureauScores = [];

  List<Map<String, String>> issuesList = [];

  late ChatController chatController;
  bool _isLoading = false;
  bool _isIssuesLoaded = false;
  final String _issuesStorageKey = "credit_report_issues";

  // Credit report data from API
  CreditReportResponse? _creditReportData;

  // Add these new variables for issue selection
  List<bool> _selectedIssues = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 0, vsync: this, initialIndex: 0);

    if (AppData.shared.rawTextList.isNotEmpty) {
      log("Raw text list is not empty" + AppData.shared.rawTextList.toString());
    } else {
      log("Raw text list is empty");
    }
    // Ensure ChatController is initialized early
    try {
      chatController = Get.put(ChatController());
      log("ChatController successfully initialized");
    } catch (e) {
      log("Error initializing ChatController: $e");
    }
    _initializeBureaus();
    // Load credit report data from SharedPreferences
    _loadCreditReportFromSharedPrefs();
  }

  // Load credit report JSON from SharedPreferences and parse it
  Future<void> _loadCreditReportFromSharedPrefs() async {
    try {
      // Get the actual JSON response from SharedPreferences (not rawTextList)
      final jsonString = await APIController.getCreditReportFromSharedPrefs();
      if (jsonString != null && jsonString.isNotEmpty) {
        log('Retrieved credit report JSON from SharedPreferences (length: ${jsonString.length})');
        
        // Debug: Print first 500 characters of the JSON to see its structure
        String preview = jsonString.length > 500 ? jsonString.substring(0, 500) : jsonString;
        log('JSON Preview: $preview');

        // Parse the JSON
        final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
        log('JSON keys: ${jsonData.keys.toList()}');
        
        // Check if the expected structure exists
        if (jsonData.containsKey('result')) {
          log('Found result key in JSON');
          final result = jsonData['result'] as Map<String, dynamic>?;
          if (result != null) {
            log('Result keys: ${result.keys.toList()}');
            if (result.containsKey('issues')) {
              final issues = result['issues'] as Map<String, dynamic>?;
              if (issues != null) {
                log('Issues keys: ${issues.keys.toList()}');
                log('TransUnion issues type: ${issues['transunionIssues'].runtimeType}');
                log('Experian issues type: ${issues['experianIssues'].runtimeType}');
                log('Equifax issues type: ${issues['equifaxIssues'].runtimeType}');
              }
            }
          }
        }
        
        _creditReportData = CreditReportResponse.fromJson(jsonData);

        // Print scores from the JSON model
        _printScoresFromJsonModel();

        // Reinitialize bureaus with new data
        _initializeBureaus();

        // Update UI if needed
        if (mounted) {
          setState(() {});
        }
      } else {
        log('No credit report JSON found in SharedPreferences');
      }
    } catch (e) {
      log('Error loading credit report from SharedPreferences: $e');
      log('Error type: ${e.runtimeType}');
      log('Stack trace: ${StackTrace.current}');
    }
  }

  // Print scores from the parsed JSON model
  void _printScoresFromJsonModel() {
    if (_creditReportData != null) {
      final scores = _creditReportData!.result.scores;

      log('=== SCORES FROM JSON MODEL ===');
      log('Experian Score from JSON: ${scores.experianScore ?? "N/A"}');
      log('Equifax Score from JSON: ${scores.equifaxScore ?? "N/A"}');
      log('TransUnion Score from JSON: ${scores.transunionScore ?? "N/A"}');

      // Also print other details for verification
      final issues = _creditReportData!.result.issues;
      log('=== ISSUES FROM JSON MODEL ===');
      log('TransUnion Issues Count: ${issues.transunionIssues.length}');
      log('Experian Issues Count: ${issues.experianIssues.length}');
      log('Equifax Issues Count: ${issues.equifaxIssues.length}');

      // Print individual issues for debugging
      log('TransUnion Issues: ${issues.transunionIssues.map((i) => i.toJson()).toList()}');
      log('Experian Issues: ${issues.experianIssues.map((i) => i.toJson()).toList()}');
      log('Equifax Issues: ${issues.equifaxIssues.map((i) => i.toJson()).toList()}');
    } else {
      log('No credit report data available to print scores');
    }
  }

  // Get scores from JSON model (helper method)
  Map<String, String?> getScoresFromJsonModel() {
    if (_creditReportData != null) {
      final scores = _creditReportData!.result.scores;
      return {
        'experian': scores.experianScore?.toString(),
        'equifax': scores.equifaxScore?.toString(),
        'transunion': scores.transunionScore?.toString(),
      };
    }
    return {
      'experian': null,
      'equifax': null,
      'transunion': null,
    };
  }

  void _refreshAnalysis() {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _isIssuesLoaded = false;
    });

    // Reload credit report data from SharedPreferences
    _loadCreditReportFromSharedPrefs().then((_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  // Test method to manually load and print credit report data
  Future<void> testLoadCreditReportData() async {
    log('=== TESTING CREDIT REPORT DATA LOADING ===');
    await _loadCreditReportFromSharedPrefs();

    if (_creditReportData != null) {
      log('Credit report data loaded successfully');
      final scores = getScoresFromJsonModel();
      log('Scores from helper method: $scores');
    } else {
      log('No credit report data found or failed to load');
    }
  }

  void _initializeBureaus() {
    List<String> tempBureauTabs = [];
    List<Widget> tempTabViews = [];
    List<String?> tempBureauScores = [];

    void addBureau(String name, String? score) {
      if (score != null &&
          score.trim().isNotEmpty &&
          !score.toLowerCase().contains("can't be") &&
          !score.toLowerCase().contains("null") &&
          score.trim() != "0" &&
          (double.tryParse(score.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0) >
              0) {
        tempBureauTabs.add(name);
        tempBureauScores.add(score);
        tempTabViews.add(_buildScoreIndicator(score));
      }
    }

    // Use scores from JSON data if available, otherwise fall back to AppData.shared
    if (_creditReportData != null) {
      final jsonScores = getScoresFromJsonModel();
      addBureau("Experian", jsonScores['experian']);
      addBureau("Equifax", jsonScores['equifax']);
      addBureau("TransUnion", jsonScores['transunion']);
      log('Using scores from JSON data for bureau tabs');
    } else {
      // Fallback to AppData.shared scores
      addBureau("Experian", AppData.shared.experianScore);
      addBureau("Equifax", AppData.shared.equifaxScore);
      addBureau("TransUnion", AppData.shared.transunionScore);
      log('Using scores from AppData.shared for bureau tabs');
    }

    if (tempBureauTabs.isEmpty) {
      // Do not add the 'No Data' tab or message if no scores are available
      // Just leave bureauTabs and tabViews empty
    }

    if (mounted) {
      setState(() {
        bureauTabs = tempBureauTabs;
        tabViews = tempTabViews;
        bureauScores = tempBureauScores;
        if (_tabController.length != bureauTabs.length) {
          _tabController.dispose();
          _tabController =
              TabController(length: bureauTabs.length, vsync: this);

          // Add listener to update issues when tab changes
          _tabController.addListener(_onTabChanged);
        } else if (_tabController.index >= bureauTabs.length &&
            bureauTabs.isNotEmpty) {
          _tabController.index = 0;
        }
      });

      // Load issues for the current tab
      _loadIssuesForCurrentBureau();
    }

    if (AppData.shared.rawTextList.isNotEmpty &&
        AppData.shared.rawTextList.any((text) => text.trim().isNotEmpty)) {
      if (mounted) {
        setState(() => _isLoading = true);
        log("Credit report data found. Loading issues...");
      }
    } else {
      if (mounted) {
        setState(() {
          issuesList = [];
          _isLoading = false;
          _isIssuesLoaded = true;
        });
      }
      log("No credit report data to parse issues from.");
    }
  }

  // Handle tab changes to show bureau-specific issues
  void _onTabChanged() {
    if (_tabController.index >= 0 && _tabController.index < bureauTabs.length) {
      log('Tab changed to: ${bureauTabs[_tabController.index]}');
      _loadIssuesForCurrentBureau();
    }
  }

  // Load issues for the currently selected bureau
  void _loadIssuesForCurrentBureau() {
    if (_creditReportData == null || bureauTabs.isEmpty) {
      setState(() {
        issuesList = [];
        _isIssuesLoaded = true;
      });
      return;
    }

    final currentBureau = bureauTabs.isNotEmpty &&
            _tabController.index >= 0 &&
            _tabController.index < bureauTabs.length
        ? bureauTabs[_tabController.index]
        : null;

    if (currentBureau == null) return;

    final bureauIssues = _getIssuesForBureau(currentBureau);

    setState(() {
      issuesList = bureauIssues;
      _selectedIssues = List.filled(bureauIssues.length, false);
      _isIssuesLoaded = true;
      _isLoading = false;
    });

    log('Loaded ${bureauIssues.length} issues for $currentBureau');
  }

  // Get issues for a specific bureau from JSON data
  List<Map<String, String>> _getIssuesForBureau(String bureauName) {
    if (_creditReportData == null) return [];

    List<dynamic> bureauIssues = [];

    switch (bureauName.toLowerCase()) {
      case 'experian':
        bureauIssues = _creditReportData!.result.issues.experianIssues;
        break;
      case 'equifax':
        bureauIssues = _creditReportData!.result.issues.equifaxIssues;
        break;
      case 'transunion':
        bureauIssues = _creditReportData!.result.issues.transunionIssues;
        break;
      default:
        return [];
    }

    // Convert to the format expected by the UI
    return bureauIssues.map((issue) {
      return {
        'personName': (issue.creditor ?? 'Unknown Creditor').toString(),
        'creditor': (issue.creditor ?? 'Unknown Creditor').toString(),
        'accountNumber': (issue.accountNumber ?? 'N/A').toString(),
        'issue': (issue.issue ?? 'No specific details available').toString(),
        'severity': (issue.severity ?? 'Unknown').toString(),
        'recommendation': (issue.recommendation ?? '').toString(),
      };
    }).toList();
  }

  Widget _buildScoreIndicator(String score) {
    double numericScore =
        double.tryParse(score.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
    double percent = (numericScore - 300) / (850 - 300);
    percent = math.max(0, math.min(1, percent));

    Color progressColor;
    if (numericScore == 0) {
      progressColor = Colors.grey.shade400;
    } else if (numericScore >= 740) {
      progressColor = Colors.green.shade600;
    } else if (numericScore >= 670) {
      progressColor = Colors.lightGreen.shade500;
    } else if (numericScore >= 580) {
      progressColor = Colors.yellow.shade700;
    } else {
      progressColor = Colors.red.shade400;
    }

    return Center(
      child: CircularPercentIndicator(
        radius: 100.w,
        lineWidth: 13.w,
        percent: percent,
        circularStrokeCap: CircularStrokeCap.round,
        backgroundColor: Colors.grey.shade300,
        progressColor: progressColor,
        center: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(score,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w700,
                    color: progressColor == Colors.grey.shade400
                        ? Colors.black54
                        : Colors.black)),
            SizedBox(height: 4.h),
            Text('Updated on ${AppData.shared.date}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.sp, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  // Add helper method to get color based on severity
  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return Colors.red.shade600;
      case 'medium':
        return Colors.orange.shade600;
      case 'low':
        return Colors.green.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !_isLoading,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: !_isLoading,
          title: Text('Credit Report Analysis',
              style: TextStyle(
                color: AppColors.primaryButtonColor,
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              )),
          actions: [
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: Colors.grey[700]),
              onSelected: (value) async {
                if (value == 'delete_data') {
                  // Show confirmation dialog
                  final bool confirm = await showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: const Text('Delete Credit Report Data'),
                            content: const Text(
                                'This will permanently delete your current credit report data. You will need to upload a new report after this. Are you sure?'),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                child: const Text('Delete'),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                              ),
                            ],
                          );
                        },
                      ) ??
                      false;

                  if (confirm) {
                    // Delete credit report data
                    await AppData.shared.clearCreditReportData();

                    // Clear the JSON data from SharedPreferences
                    await APIController.clearCreditReportFromSharedPrefs();

                    // Also delete the issues data from local storage
                    try {
                      final storageController =
                          chatController.localStorageController;
                      await storageController.prefs?.remove(_issuesStorageKey);
                      log("Credit report issues data deleted from storage");
                    } catch (e) {
                      log("Error removing issues data: $e");
                    }

                    // Show success message
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text('Credit report data deleted successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );

                      // Navigate back to no activity screen
                      Get.offAll(() => const CustomNavBar());
                    }
                  }
                }
              },
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem<String>(
                  value: 'delete_data',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete Credit Report Data'),
                    ],
                  ),
                ),
              ],
            ),
          ],
          backgroundColor: Colors.white,
          scrolledUnderElevation: 0,
          elevation: 0,
          bottom: bureauTabs.isNotEmpty &&
                  !(bureauTabs.length == 1 && bureauTabs.first == "No Data")
              ? PreferredSize(
                  preferredSize: Size.fromHeight(50.h),
                  child: TabBar(
                    isScrollable: bureauTabs.length > 3,
                    dividerHeight: 1,
                    controller: _tabController,
                    indicatorColor: AppColors.primaryButtonColor,
                    indicatorWeight: 2.5.h,
                    labelColor: AppColors.primaryButtonColor,
                    unselectedLabelColor: Colors.grey.shade600,
                    labelStyle: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.normal,
                    ),
                    tabs: bureauTabs.map((name) => Tab(text: name)).toList(),
                  ),
                )
              : null,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10.h),

              if (tabViews.isNotEmpty &&
                  bureauTabs.isNotEmpty &&
                  !(bureauTabs.length == 1 && bureauTabs.first == "No Data"))
                SizedBox(
                  height: 250.h,
                  child: TabBarView(
                    controller: _tabController,
                    children: tabViews,
                  ),
                ),

              // SizedBox(height: 20.h),

              // Card(
              //   elevation: 2,
              //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              //   color: Colors.white,
              //   child: ListTile(
              //     leading: CircleAvatar(
              //         radius: 18.r,
              //         backgroundColor: AppColors.primaryButtonColor.withOpacity(0.1),
              //         child: Icon(Icons.star, color: AppColors.primaryButtonColor, size: 20.r)),
              //     title: Text(
              //       'Great Job! You have earned 70 points since joining Swappin Numbers Academy.',
              //       style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500),
              //     ),
              //   ),
              // ),
              SizedBox(height: tabViews.isNotEmpty ? 0 : 20.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(7.w),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.lightbulb_outline,
                          color: Colors.orange.shade700, size: 20.r),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Factors Affecting Your Credit',
                            style: TextStyle(
                                fontSize: 15.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            'Review the top factors impacting your credit score.',
                            style: TextStyle(
                                fontSize: 12.sp, color: Colors.grey.shade700),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // TextButton(
                    //   onPressed: () { /* TODO: Implement View Factors navigation */ },
                    //   child: Row(
                    //     mainAxisSize: MainAxisSize.min,
                    //     children: [
                    //       Text('View', style: TextStyle(fontSize: 12.sp, color: AppColors.primaryButtonColor)),
                    //       Icon(Icons.arrow_forward_ios, size: 14.r, color: AppColors.primaryButtonColor)
                    //     ],
                    //   )
                    // )
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                    color: Colors.white,
                    border:
                        Border.all(width: 0.8.w, color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10.r),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.grey.withOpacity(0.08),
                          spreadRadius: 1,
                          blurRadius: 3,
                          offset: Offset(0, 1.0))
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Potential Problems in Accounts',
                          style: TextStyle(
                              fontSize: 15.sp, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'The AI has identified the following potential items to review for dispute:',
                      style: TextStyle(
                          fontSize: 12.sp, color: Colors.grey.shade700),
                    ),
                    SizedBox(height: 10.h),
                    Divider(thickness: 0.8.w, color: Colors.grey.shade300),
                    SizedBox(height: 5.h),
                    if (issuesList.isNotEmpty)
                      ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: issuesList.length,
                          itemBuilder: (context, index) {
                            final issue = issuesList[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 8.h),
                              decoration: BoxDecoration(
                                  color: _getSeverityColor(
                                          issue['severity'] ?? 'Unknown')
                                      .withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                      color: _getSeverityColor(
                                              issue['severity'] ?? 'Unknown')
                                          .withOpacity(0.2),
                                      width: 1.w)),
                              child: ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 6.h, horizontal: 10.w),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        issue['personName'] ?? '',
                                        style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    if (issue['severity'] != null &&
                                        issue['severity'] != 'Unknown')
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.w, vertical: 2.h),
                                        decoration: BoxDecoration(
                                          color: _getSeverityColor(
                                              issue['severity']!),
                                          borderRadius:
                                              BorderRadius.circular(4.r),
                                        ),
                                        child: Text(
                                          issue['severity']!,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    SizedBox(width: 8.w),
                                    Checkbox(
                                      value: index < _selectedIssues.length ? _selectedIssues[index] : false,
                                      onChanged: (value) {
                                        setState(() {
                                          if (index < _selectedIssues.length) {
                                            _selectedIssues[index] = value ?? false;
                                          }
                                        });
                                      },
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (issue['creditor'] != null &&
                                        issue['creditor']!.isNotEmpty)
                                      Padding(
                                        padding: EdgeInsets.only(
                                            top: 4.h, bottom: 2.h),
                                        child: Text(
                                          'Creditor: ${issue['creditor']}',
                                          style: TextStyle(
                                              color: Colors.black87,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    if (issue['accountNumber'] != null &&
                                        issue['accountNumber']!.isNotEmpty &&
                                        issue['accountNumber'] != 'N/A')
                                      Padding(
                                        padding: EdgeInsets.only(
                                            top: 2.h, bottom: 2.h),
                                        child: Text(
                                          'Account: ${issue['accountNumber']}',
                                          style: TextStyle(
                                              color: Colors.grey.shade800,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    Padding(
                                      padding: EdgeInsets.only(
                                          top: 2.h, bottom: 4.h),
                                      child: Text(
                                        issue['issue'] ??
                                            'No specific details.',
                                        style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 12.sp),
                                      ),
                                    ),
                                    if (issue['recommendation'] != null &&
                                        issue['recommendation']!.isNotEmpty)
                                      Padding(
                                        padding: EdgeInsets.only(
                                            top: 2.h, bottom: 2.h),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(Icons.lightbulb_outline,
                                                size: 14.sp,
                                                color: Colors.amber.shade700),
                                            SizedBox(width: 4.w),
                                            Expanded(
                                              child: Text(
                                                issue['recommendation']!,
                                                style: TextStyle(
                                                    color: Colors.grey.shade800,
                                                    fontSize: 11.sp,
                                                    fontStyle:
                                                        FontStyle.italic),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),

                              ),
                            );
                          })
                    else
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 15.h),
                        child: Center(
                          child: Text(
                            _isIssuesLoaded
                                ? 'No specific issues were identified by the AI.'
                                : 'Processing credit report...',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13.sp, color: Colors.grey.shade700),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 25.h),

              Center(
                child: Column(
                  children: [
                    ElevatedButton.icon(
                      icon: Icon(Icons.edit_document,
                          size: 18.r, color: Colors.white),
                      label: Text('Write Dispute Letter',
                          style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                      onPressed: !_selectedIssues.any((isSelected) => isSelected) ? null : () {
                        // Get selected issues
                        List<Map<String, String>> selectedIssues = [];
                        for (int i = 0; i < _selectedIssues.length && i < issuesList.length; i++) {
                          if (_selectedIssues[i]) {
                            selectedIssues.add(issuesList[i]);
                          }
                        }
                        
                        if (selectedIssues.isEmpty) {
                          Get.snackbar("Error", "Please select at least one issue to dispute");
                          return;
                        }
                        
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => DisputeDetailsScreen(selectedIssues: selectedIssues),
                        ));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButtonColor,
                        disabledBackgroundColor: AppColors.primaryButtonColor.withOpacity(0.5),
                        padding: EdgeInsets.symmetric(
                            horizontal: 25.w, vertical: 12.h),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.r)),
                        elevation: 2,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    TextButton.icon(
                      icon: Icon(Icons.delete_outline,
                          size: 18.r, color: Colors.red),
                      label: Text('Delete Credit Report Data',
                          style: TextStyle(fontSize: 14.sp, color: Colors.red)),
                      onPressed: () async {
                        // Show confirmation dialog
                        final bool confirm = await showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title:
                                      const Text('Delete Credit Report Data'),
                                  content: const Text(
                                      'This will permanently delete your current credit report data. You will need to upload a new report after this. Are you sure?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: const Text('Delete'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ) ??
                            false;

                        if (confirm) {
                          // _isLoading = true;
                          // Delete credit report data
                          await AppData.shared.clearCreditReportData();

                          // Clear the JSON data from SharedPreferences
                          await APIController
                              .clearCreditReportFromSharedPrefs();

                          // Also delete the issues data from local storage
                          try {
                            final storageController =
                                chatController.localStorageController;
                            await storageController.prefs
                                ?.remove(_issuesStorageKey);
                            Get.offAll(() => const CustomNavBar());
                            log("Credit report issues data deleted from storage");
                          } catch (e) {
                            log("Error removing issues data: $e");
                          }

                          // Show success message
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Credit report data deleted successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );

                            // Navigate back to no activity screen
                            Get.offAll(() => const CustomNavBar());
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
