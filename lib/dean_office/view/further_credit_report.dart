import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/view/write_dispute.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/ai_buddy/controller/chat_controller.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'dart:math' as math;
import 'dart:developer';
import 'dart:convert';
import 'package:swappin_numbers/dean_office/view/user_disputes_screen.dart';
import 'package:swappin_numbers/ai_buddy/controller/local_storage_controller.dart';
import 'package:swappin_numbers/common/nav_bar.dart';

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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 0, vsync: this, initialIndex: 0);

    if(AppData.shared.rawTextList.isNotEmpty) {
     log("Raw text list is not empty"+ AppData.shared.rawTextList.toString());
    }
    else {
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
  }
  
  Future<void> _loadSavedIssues() async {
    // Set a timeout to prevent indefinite loading
    Future.delayed(const Duration(seconds: 15), () {
      if (mounted && _isLoading) {
        setState(() {
          _isLoading = false;
          _isIssuesLoaded = true;
          issuesList = [
            {'creditor': 'Timeout', 'accountNumber': '', 'issue': 'Analysis took too long. Please try refreshing.', 'severity': 'Medium'}
          ];
        });
        log("Analysis timed out");
      }
    });
    
    final storageController = chatController.localStorageController;
    
    try {
      final savedIssuesJson = storageController.prefs?.getString(_issuesStorageKey);
      if (savedIssuesJson != null && savedIssuesJson.isNotEmpty) {
        final List<dynamic> savedIssues = json.decode(savedIssuesJson);
        if (savedIssues.isNotEmpty) {
          if (mounted) {
            setState(() {
              issuesList = savedIssues.map((item) => Map<String, String>.from(
                {
                  'personName': item['personName'] ?? '',
                  'creditor': item['creditor'] ?? '',
                  'accountNumber': item['accountNumber'] ?? '',
                  'issue': item['issue'] ?? '',
                  'severity': item['severity'] ?? '',
                  'recommendation': item['recommendation'] ?? ''
                }
              )).toList();
              _isIssuesLoaded = true;
              _isLoading = false;
            });
          }
          log("Loaded ${issuesList.length} issues from local storage");
          return;
        }
      }
    } catch (e) {
      log("Error loading saved issues: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isIssuesLoaded = true;
          issuesList = [
            {'creditor': 'Error', 'accountNumber': '', 'issue': 'Failed to load saved analysis. Tap refresh to try again.', 'severity': 'Medium'}
          ];
        });
      }
      return;
    }
    
    // If we get here, nothing was loaded from storage
    _parseIssuesFromCreditReport();
  }
  
  Future<void> _saveIssuesToStorage() async {
    if (issuesList.isEmpty) return;
    
    try {
      final storageController = chatController.localStorageController;
      final issuesJson = json.encode(issuesList);
      await storageController.prefs?.setString(_issuesStorageKey, issuesJson);
      log("Saved ${issuesList.length} issues to local storage");
    } catch (e) {
      log("Error saving issues to storage: $e");
    }
  }
  
  void _refreshAnalysis() {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
      _isIssuesLoaded = false;
    });
    
    _parseIssuesFromCreditReport(forceRefresh: true);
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
          (double.tryParse(score.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0) > 0) {
        tempBureauTabs.add(name);
        tempBureauScores.add(score);
        tempTabViews.add(_buildScoreIndicator(score));
      }
    }

    addBureau("Experian", AppData.shared.experianScore);
    addBureau("Equifax", AppData.shared.equifaxScore);
    addBureau("Transunion", AppData.shared.transunionScore);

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
          _tabController = TabController(length: bureauTabs.length, vsync: this);
        } else if (_tabController.index >= bureauTabs.length && bureauTabs.isNotEmpty) {
          _tabController.index = 0;
        }
      });
    }
    
    if (AppData.shared.rawTextList.isNotEmpty && AppData.shared.rawTextList.any((text) => text.trim().isNotEmpty)) {
      if (mounted) {
        setState(() => _isLoading = true);
        log("Credit report data found. Loading issues...");
      }
      _loadSavedIssues();
    } else {
      if (mounted) {
        setState(() {
          issuesList = [
            {'creditor': 'N/A', 'accountNumber': '', 'issue': 'Upload a credit report to see potential issues.'}
          ];
          _isLoading = false;
          _isIssuesLoaded = true;
        });
      }
      log("No credit report data to parse issues from.");
    }
  }
  
  void _parseIssuesFromCreditReport({bool forceRefresh = false}) async {
    // Set a timeout for API calls
    bool isCompleted = false;
    
    log("Starting credit report parsing process...");
    
    Future.delayed(const Duration(seconds: 20), () {
      if (!isCompleted && mounted && _isLoading) {
        log("WARNING: API call timeout triggered after 20 seconds");
        setState(() {
          _isLoading = false;
          _isIssuesLoaded = true;
          issuesList = [
            {'creditor': 'API Timeout', 'accountNumber': '', 'issue': 'API took too long to respond. Please try again later.', 'severity': 'Medium'}
          ];
        });
        log("API call timed out in _parseIssuesFromCreditReport");
      }
    });
    
    if (AppData.shared.rawTextList.every((text) => text.trim().isEmpty)) {
      log("Credit report is empty. Skipping issue parsing.");
      if (mounted) {
        setState(() {
          issuesList = [
            {'creditor': 'N/A', 'accountNumber': '', 'issue': 'Credit report data is empty or invalid.'}
          ];
          _isLoading = false;
          _isIssuesLoaded = true;
        });
      }
      isCompleted = true;
      return;
    }

    try {
      log('FURTHER_CREDIT_REPORT: AppData.shared.rawTextList contains \\${AppData.shared.rawTextList.length} entries.');
      for(int i = 0; i < AppData.shared.rawTextList.length; i++) {
        log('FURTHER_CREDIT_REPORT: AppData.shared.rawTextList[$i] (length \\${AppData.shared.rawTextList[i].length}): \\${AppData.shared.rawTextList[i].substring(0, math.min(100, AppData.shared.rawTextList[i].length))}...');
      }
      final String fullCreditReportText = AppData.shared.rawTextList.join('\n').trim();
      log("FURTHER_CREDIT_REPORT: Sending this text for FULL ANALYSIS (length: \\${fullCreditReportText.length}):\n$fullCreditReportText");
      log("Calling analyzeCreditReport API...");

      // Use the new specialized function instead of sendMessageGPT
      final result = await chatController.analyzeCreditReport(fullCreditReportText);
      final List<Map<String, String>> extractedIssues = result['issues'] ?? [];
      final String rawGptResponse = result['rawResponse'] ?? '';

      log('FURTHER_CREDIT_REPORT: Received rawGptResponse (length: \\${rawGptResponse.length}):\n$rawGptResponse'); // Log the full raw response

      // Try to extract scores from the raw GPT response if present
      final jsonMatch = RegExp(r'\{\s*"transunionScore".*?\}', dotAll: true).firstMatch(rawGptResponse);
      
      if (jsonMatch != null) {
        log('FURTHER_CREDIT_REPORT: Found a potential scores JSON block: \\${jsonMatch.group(0)}');
        try {
          final scoreJson = json.decode(jsonMatch.group(0)!);
          log('FURTHER_CREDIT_REPORT: Successfully decoded scores JSON: $scoreJson');
          AppData.shared.transunionScore = scoreJson['transunionScore']?.toString();
          AppData.shared.experianScore = scoreJson['experianScore']?.toString();
          AppData.shared.equifaxScore = scoreJson['equifaxScore']?.toString();
          await AppData.shared.saveScores();
          log('FURTHER_CREDIT_REPORT: Extracted scores from GPT: TU=${AppData.shared.transunionScore}, EX=${AppData.shared.experianScore}, EQ=${AppData.shared.equifaxScore}');
          _initializeBureaus(); // Refresh the UI with new scores
        } catch (e) {
          log('FURTHER_CREDIT_REPORT: Failed to parse scores JSON from GPT: $e');
        }
      } else {
        log('FURTHER_CREDIT_REPORT: Did NOT find a scores JSON block in rawGptResponse using regex.');
      }
      
      // Mark as completed to prevent timeout from triggering
      isCompleted = true;
      
      log("API call completed successfully");
      
      if (!mounted) {
        log("Widget no longer mounted after API call");
        return;
      }
      
      log("Issues extraction completed. Found ${extractedIssues.length} issues");
      
      setState(() {
        if (extractedIssues.isNotEmpty) {
          issuesList = extractedIssues;
          log("Populated issues list with ${extractedIssues.length} items from analysis");
        } else {
          issuesList = [
            {'creditor': 'Credit Report Analysis', 'accountNumber': '', 'issue': 'AI could not identify specific issues. Please review your report or add dispute details manually.', 'severity': 'Low'}
          ];
          log("Using default message as no issues were parsed from analysis.");
        }
        _isLoading = false;
        _isIssuesLoaded = true;
      });
      
      log("Saving issues to local storage...");
      // Save the issues to local storage
      _saveIssuesToStorage();
    } catch (error, stackTrace) {
      // Mark as completed to prevent timeout from triggering
      isCompleted = true;
      
      log("CRITICAL ERROR parsing credit report issues: $error\n$stackTrace");
      if (mounted) {
        setState(() {
          issuesList = [
            {'creditor': 'Error', 'accountNumber': '', 'issue': 'Could not analyze issues from the report using AI: ${error.toString()}', 'severity': 'High'}
          ];
          _isLoading = false;
          _isIssuesLoaded = true;
        });
      }
    }
  }
  
  List<Map<String, String>> _extractBasicIssuesFromText(String letter) {
    List<Map<String, String>> extractedIssues = [];
    try {
      final problemSentenceRegex = RegExp(r'([A-Z][^\.\?!]*\b(?:issue|problem|error|incorrect|inaccurate|discrepancy|dispute|concern|violates|fails to report|negative item|adverse action)[^\.\?!]*[\.\?!])', multiLine: true);
      for (final match in problemSentenceRegex.allMatches(letter)) {
        final issue = match.group(1)?.trim() ?? 'Potential issue noted.';
        if (issue.length > 20 && issue.length < 300) { 
             if(!extractedIssues.any((i) => i['issue'] == issue)) {
                extractedIssues.add({'creditor': 'General Report Note', 'accountNumber': 'N/A', 'issue': issue});
             }
        }
      }
       log("_extractBasicIssuesFromText found ${extractedIssues.length} general notes as fallback.");
       if (extractedIssues.isEmpty && letter.length > 50) { 
           String summaryIssue = 'Could not parse specific issues. GPT response started with: ${letter.substring(0, math.min(letter.length, 150))}...';
           extractedIssues.add({'creditor': 'General Note', 'accountNumber':'', 'issue': summaryIssue});
       }
    } catch (e) {
      log("Error in _extractBasicIssuesFromText: $e");
    }
    return extractedIssues;
  }
  
  List<Map<String, String>> _extractIssuesFromLetter(String letter) {
    List<Map<String, String>> issues = [];
    // Regex 1: Creditor: [Name], Account: [Number], Issue: [Text]
    final regex1 = RegExp(r'Creditor(?:\s*Name)?\s*:\s*([^\n]+)\s*(?:Account\s*(?:Number|#)?\s*:\s*([^\n]+))?\s*Issue\s*:\s*([^\n]+(?:\n\s*[^\n]+)*)', caseSensitive: false, multiLine: true);
    for (final match in regex1.allMatches(letter)) {
      final creditor = match.group(1)?.trim() ?? 'Unknown Creditor';
      final accountNumber = match.group(2)?.trim() ?? 'N/A';
      final issueText = match.group(3)?.trim().replaceAll(RegExp(r'^\s*-\s*'), '') ?? 'No details';
      if (issueText.isNotEmpty && issueText.toLowerCase() != 'n/a' && issueText.toLowerCase() != 'none') issues.add({'creditor': creditor, 'accountNumber': accountNumber, 'issue': issueText});
    }

    // Regex 2: [Creditor Name] account ([Account Number]) - [Issue]
    // final regex2 = RegExp(r'([\w\s.&\'-]+(?:Bank|Inc\.|LLC|Credit Union|Financial|Services)?)\s*(?:account|acct)?\s*\(?#?([\w\d\*-]{3,})\)?\s*[-–—:]\s*([^\n]+)', caseSensitive: false, multiLine: true);
    // for (final match in regex2.allMatches(letter)) {
    //   final creditor = match.group(1)?.trim() ?? 'Unknown Creditor';
    //   final accountNumber = match.group(2)?.trim() ?? 'N/A';
    //   final issueText = match.group(3)?.trim() ?? 'No details';
    //   if (issueText.isNotEmpty && issueText.toLowerCase() != 'n/a' && issueText.toLowerCase() != 'none' && !issues.any((i) => i['creditor'] == creditor && i['issue'] == issueText && i['accountNumber'] == accountNumber) ) {
    //       issues.add({'creditor': creditor, 'accountNumber': accountNumber, 'issue': issueText});
    //   }
    // }
    
    // Regex 3: Bullet points for issues under a creditor/account section
    final sectionRegex = RegExp(r'(?:Regarding|Dispute for|Details for|Account:|Concerning)\s*([^\n:]+?):\s*\n((?:\s*[-*•◦]\s*.+?(?:\n|$))+)', caseSensitive: false, multiLine: true);
    for (final sectionMatch in sectionRegex.allMatches(letter)) {
      final sectionIdentifier = sectionMatch.group(1)?.trim() ?? 'General Section';
      final issuesBlock = sectionMatch.group(2)?.trim() ?? '';
      final bulletRegex = RegExp(r'[-*•◦]\s*([^\n]+)', multiLine: true);
      for (final bulletMatch in bulletRegex.allMatches(issuesBlock)) {
        final issueText = bulletMatch.group(1)?.trim() ?? 'No details';
        String creditor = sectionIdentifier;
        String accountNumber = 'N/A';
        final accNumMatch = RegExp(r'(?:account|acct)\s*#?([\w\d\*-]{3,})', caseSensitive: false).firstMatch(sectionIdentifier);
        if(accNumMatch != null) {
           accountNumber = accNumMatch.group(1)?.trim() ?? 'N/A';
           creditor = sectionIdentifier.replaceFirst(accNumMatch.group(0)!, '').trim();
           if (creditor.isEmpty || creditor.toLowerCase().startsWith('account')) creditor = 'Account $accountNumber';
        }
        if (issueText.isNotEmpty && issueText.toLowerCase() != 'n/a' && issueText.toLowerCase() != 'none' && !issues.any((i) => i['creditor'] == creditor && i['issue'] == issueText && i['accountNumber'] == accountNumber) ) {
             issues.add({'creditor': creditor, 'accountNumber': accountNumber, 'issue': issueText});
        }
      }
    }
    log("_extractIssuesFromLetter found ${issues.length} issues after main patterns.");
    return issues; 
  }
  
  Widget _buildScoreIndicator(String score) {
    double numericScore = double.tryParse(score.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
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
                    color: progressColor == Colors.grey.shade400 ? Colors.black54 : Colors.black)
                ),
            SizedBox(height: 4.h),
            Text(
                'Updated on ${AppData.shared.date}',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.black54)
                ),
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
          title: Text(
            'Credit Report Analysis',
                                style: TextStyle(
                                  color: AppColors.primaryButtonColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.sp,
            )
          ),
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
                          'This will permanently delete your current credit report data. You will need to upload a new report after this. Are you sure?'
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Delete'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          ),
                        ],
                      );
                    },
                  ) ?? false;
                  
                  if (confirm) {
                    // Delete credit report data
                    await AppData.shared.clearCreditReportData();
                    
                    // Also delete the issues data from local storage
                    try {
                      final storageController = chatController.localStorageController;
                      await storageController.prefs?.remove(_issuesStorageKey);
                      log("Credit report issues data deleted from storage");
                    } catch (e) {
                      log("Error removing issues data: $e");
                    }
                    
                    // Show success message
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Credit report data deleted successfully'),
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
          bottom: bureauTabs.isNotEmpty && !(bureauTabs.length == 1 && bureauTabs.first == "No Data") ? PreferredSize(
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
          ) : null,
        ),
        body: _isLoading 
          ? Center(
        child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomLoadingIndicator(size: 45.w),
                  SizedBox(height: 20.h),
                          Text(
                    "Analyzing your credit report...",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                      fontSize: 15.sp,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),

            if (tabViews.isNotEmpty && bureauTabs.isNotEmpty && !(bureauTabs.length == 1 && bureauTabs.first == "No Data"))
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
                    child: Icon(Icons.lightbulb_outline, color: Colors.orange.shade700, size: 20.r),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          'Factors Affecting Your Credit',
                          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 3.h),
                            Text(
                          'Review the top factors impacting your credit score.',
                          style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700),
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
                border: Border.all(width: 0.8.w, color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10.r),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.08), spreadRadius: 1, blurRadius: 3, offset: Offset(0, 1.0))
                ]
              ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        'Potential Problems in Accounts',
                        style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: _isLoading 
                          ? SizedBox(
                              width: 20.r,
                              height: 20.r,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryButtonColor),
                              ),
                            )
                          : Icon(Icons.refresh, color: AppColors.primaryButtonColor, size: 20.r),
                        tooltip: 'Refresh analysis',
                        onPressed: _isLoading ? null : _refreshAnalysis,
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                    Text(
                    'The AI has identified the following potential items to review for dispute:',
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700),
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
                              color: _getSeverityColor(issue['severity'] ?? 'Unknown').withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(color: _getSeverityColor(issue['severity'] ?? 'Unknown').withOpacity(0.2), width: 1.w)
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 10.w),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      issue['personName'] ?? '',
                                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  if (issue['severity'] != null && issue['severity'] != 'Unknown')
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                                      decoration: BoxDecoration(
                                        color: _getSeverityColor(issue['severity']!),
                                        borderRadius: BorderRadius.circular(4.r),
                                      ),
                                      child: Text(
                                        issue['severity']!,
                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.w500
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (issue['creditor'] != null && issue['creditor']!.isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.only(top: 4.h, bottom: 2.h),
                                      child: Text(
                                        'Creditor: ${issue['creditor']}',
                                        style: TextStyle(color: Colors.black87, fontSize: 12.sp, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  if (issue['accountNumber'] != null && issue['accountNumber']!.isNotEmpty && issue['accountNumber'] != 'N/A')
                                    Padding(
                                      padding: EdgeInsets.only(top: 2.h, bottom: 2.h),
                                      child: Text(
                                        'Account: ${issue['accountNumber']}',
                                        style: TextStyle(color: Colors.grey.shade800, fontSize: 12.sp, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 2.h, bottom: 4.h),
                                    child: Text(
                                      issue['issue'] ?? 'No specific details.',
                                      style: TextStyle(color: Colors.grey.shade700, fontSize: 12.sp),
                                    ),
                                  ),
                                  if (issue['recommendation'] != null && issue['recommendation']!.isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.only(top: 2.h, bottom: 2.h),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Icon(Icons.lightbulb_outline, size: 14.sp, color: Colors.amber.shade700),
                                          SizedBox(width: 4.w),
                                          Expanded(
                                            child: Text(
                                              issue['recommendation']!,
                        style: TextStyle(
                                                color: Colors.grey.shade800, 
                                                fontSize: 11.sp, 
                                                fontStyle: FontStyle.italic
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              trailing: Icon(Icons.arrow_forward_ios, size: 14.sp, color: Colors.grey.shade500),
                              onTap: () {
                                log("Tapped on issue: ${issue['issue']}");
                                // Navigate to dispute screen with pre-filled data
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) => DisputeDetailsScreen(),
                                ));
                              },
                            ),
                          );
                        }
                    )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 15.h),
                      child: Center(
                        child: Text(
                          _isIssuesLoaded ? 'No specific issues were identified by the AI.' : 'Processing credit report...',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade700),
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
                    icon: Icon(Icons.edit_document, size: 18.r, color: Colors.white),
                    label: Text('Write Dispute Letter', style: TextStyle(fontSize: 14.sp, color: Colors.white, fontWeight: FontWeight.w600)),
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => DisputeDetailsScreen(),
                      ));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButtonColor,
                      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 12.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
                      elevation: 2,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  TextButton.icon(
                    icon: Icon(Icons.delete_outline, size: 18.r, color: Colors.red),
                    label: Text('Delete Credit Report Data', style: TextStyle(fontSize: 14.sp, color: Colors.red)),
                    onPressed: () async {
                      // Show confirmation dialog
                      final bool confirm = await showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: const Text('Delete Credit Report Data'),
                            content: const Text(
                              'This will permanently delete your current credit report data. You will need to upload a new report after this. Are you sure?'
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(true),
                                child: const Text('Delete'),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                              ),
                            ],
                          );
                        },
                      ) ?? false;
                      
                      if (confirm) {
                        // _isLoading = true;
                        // Delete credit report data
                        await AppData.shared.clearCreditReportData();
                        
                        // Also delete the issues data from local storage
                        try {
                          final storageController = chatController.localStorageController;
                          await storageController.prefs?.remove(_issuesStorageKey);
                          Get.offAll(() => const CustomNavBar());
                          log("Credit report issues data deleted from storage");
                        } catch (e) {
                          log("Error removing issues data: $e");
                        }
                        
                        // Show success message
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Credit report data deleted successfully'),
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
