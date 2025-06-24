import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../dean_office/model/credit_report_model.dart';

class APIController extends GetxController {
  static const String baseUrl = 'https://api-xmoaqn3sna-uc.a.run.app';

  Future<String?> getAuthToken() async {
    try {
      // Try to get token from Firebase Auth current user first
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        return await user.getIdToken();
      }

      // Fallback to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('authToken');
    } catch (e) {
      log('Error getting auth token: $e');
      return null;
    }
  }

  Future<CreditReportResponse?> getReportIssues(String text) async {
    try {
      // Get authentication token
      final token = await getAuthToken();

      if (token == null || token.isEmpty) {
        Get.snackbar('Error', 'Authentication required. Please login again.');
        return null;
      }

      // Prepare request data
      final requestData = {
        'text': text,
      };

      // Prepare headers
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      // Build the URL
      final url = Uri.parse('$baseUrl/get-credit-issues');

      log('API Request: POST ${url.toString()}');
      log('Request Data: ${jsonEncode(requestData)}');

      // Make the API call
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(requestData),
      );

      log('API Response: ${response.statusCode} ${response.reasonPhrase}');
      log('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        log('Credit issues retrieved successfully');
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;

        // Save the JSON response to SharedPreferences
        await _saveCreditReportToSharedPrefs(response.body);

        // Parse response using the model
        final creditReport = CreditReportResponse.fromJson(responseData);

        // Log only the scores (as requested)
        log('Credit Scores: ${creditReport.result.scores.toString()}');

        // Optional: Use helper method for detailed logging
        logCreditReportDetails(creditReport);

        return creditReport;
      } else {
        log('Failed to get credit issues: ${response.statusCode}');
        _handleHttpError(response.statusCode, response.body);
        return null;
      }
    } catch (e) {
      log('Error in getReportIssues: $e');

      if (e.toString().contains('timeout')) {
        Get.snackbar('Error', 'Request timeout. Please try again.');
      } else if (e.toString().contains('SocketException')) {
        Get.snackbar('Error', 'Network error. Please check your connection.');
      } else {
        Get.snackbar('Error', 'An unexpected error occurred');
      }

      return null;
    }
  }

  void _handleHttpError(int statusCode, String responseBody) {
    switch (statusCode) {
      case 401:
        Get.snackbar('Error', 'Authentication failed. Please login again.');
        break;
      case 400:
        Get.snackbar('Error', 'Invalid request. Please check your input.');
        break;
      case 500:
        Get.snackbar('Error', 'Server error. Please try again later.');
        break;
      case 404:
        Get.snackbar('Error', 'Service not found. Please try again later.');
        break;
      default:
        Get.snackbar('Error', 'Request failed with status: $statusCode');
        break;
    }
  }

  // Helper method to demonstrate usage of the credit report model
  void logCreditReportDetails(CreditReportResponse creditReport) {
    final scores = creditReport.result.scores;

    // Log individual scores
    log('=== CREDIT SCORES ===');
    log('Experian Score: ${scores.experianScore ?? "N/A"}');
    log('Equifax Score: ${scores.equifaxScore ?? "N/A"}');
    log('TransUnion Score: ${scores.transunionScore ?? "N/A"}');

    // Log total issues count
    final issues = creditReport.result.issues;
    log('=== ISSUES SUMMARY ===');
    log('TransUnion Issues: ${issues.transunionIssues.length}');
    log('Experian Issues: ${issues.experianIssues.length}');
    log('Equifax Issues: ${issues.equifaxIssues.length}');

    // Log high severity issues count
    final highSeverityIssues = [
      ...issues.transunionIssues,
      ...issues.experianIssues,
      ...issues.equifaxIssues,
    ].where((issue) => issue.severity == 'High').length;

    log('High Severity Issues: $highSeverityIssues');
  }

  // Save credit report JSON to SharedPreferences
  Future<void> _saveCreditReportToSharedPrefs(String jsonResponse) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('credit_report_json', jsonResponse);
      log('Credit report JSON saved to SharedPreferences');
    } catch (e) {
      log('Error saving credit report to SharedPreferences: $e');
    }
  }

  // Get credit report JSON from SharedPreferences
  static Future<String?> getCreditReportFromSharedPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('credit_report_json');
    } catch (e) {
      log('Error retrieving credit report from SharedPreferences: $e');
      return null;
    }
  }

  // Clear credit report JSON from SharedPreferences
  static Future<void> clearCreditReportFromSharedPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('credit_report_json');
      log('Credit report JSON cleared from SharedPreferences');
    } catch (e) {
      log('Error clearing credit report from SharedPreferences: $e');
    }
  }

  // Generate dispute letter using the new API
  Future<String?> generateDisputeLetter({
    required List<Map<String, dynamic>> accounts,
    required Map<String, dynamic> user,
    int round = 1,
    bool isFinal = false,
  }) async {
    try {
      // Get authentication token
      final token = await getAuthToken();

      if (token == null || token.isEmpty) {
        Get.snackbar('Error', 'Authentication required. Please login again.');
        return null;
      }

      // Prepare request data matching the expected format
      final requestData = {
        'accounts': accounts,
        'user': user,
        'round': round,
        'final': isFinal,
      };

      // Prepare headers
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      // Build the URL
      final url = Uri.parse('$baseUrl/generate-credit-report');

      log('API Request: POST ${url.toString()}');
      log('Request Data: ${jsonEncode(requestData)}');

      // Make the API call
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(requestData),
      );

      log('API Response: ${response.statusCode} ${response.reasonPhrase}');
      log('Response Body: ${response.body}');

      if (response.statusCode == 201) {
        log('Dispute letter generated successfully');
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        return responseData['response'] as String?;
      } else {
        log('Failed to generate dispute letter: ${response.statusCode}');
        _handleHttpError(response.statusCode, response.body);
        return null;
      }
    } catch (e) {
      log('Error in generateDisputeLetter: $e');

      if (e.toString().contains('timeout')) {
        Get.snackbar('Error', 'Request timeout. Please try again.');
      } else if (e.toString().contains('SocketException')) {
        Get.snackbar('Error', 'Network error. Please check your connection.');
      } else {
        Get.snackbar('Error', 'An unexpected error occurred');
      }

      return null;
    }
  }
}
