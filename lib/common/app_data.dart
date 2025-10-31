import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'dart:convert';

class AppData {
  static final AppData shared = AppData();
  List<String> rawTextList = [];

  String? transunionScore;
  String? experianScore;
  String? equifaxScore;
  String? name;
  String? dateOfBirth;
  String? currentAddress;
  String? previousAddress;
  String? employer;
  String? date;
  Map<String, dynamic>? reportIssuesResult;
  bool? signatureSaved;

  Future<void> saveScores() async {
    print('SAVING IT HERE ===== $transunionScore $experianScore $equifaxScore');

    saveCurrentDate();
    final prefs = await SharedPreferences.getInstance();
    if (transunionScore != null) {
      await prefs.setString('transunionScore', transunionScore!);
    }
    if (experianScore != null) {
      await prefs.setString('experianScore', experianScore!);
    }
    if (equifaxScore != null) {
      await prefs.setString('equifaxScore', equifaxScore!);
    }
  }

  Future<void> saveExtractedText() async {
    print('SAVING IT HERE =====');

    final prefs = await SharedPreferences.getInstance();

    // Save each value
    await prefs.setStringList('rawTextList', rawTextList);

    // Save report issues result if it exists
    if (reportIssuesResult != null) {
      await prefs.setString(
          'reportIssuesResult', jsonEncode(reportIssuesResult!));
    }
  }

  Future<void> loadFromSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    rawTextList = prefs.getStringList('rawTextList') ?? [];
    String? transunionScoreTemp = prefs.getString('transunionScore');
    String? experianScoreTemp = prefs.getString('experianScore');
    String? equifaxScoreTemp = prefs.getString('equifaxScore');
    date = prefs.getString('savedDate');
    signatureSaved = prefs.getBool('signatureSaved') ?? false;

    // Load report issues result
    String? reportIssuesResultString = prefs.getString('reportIssuesResult');
    if (reportIssuesResultString != null) {
      try {
        reportIssuesResult =
            jsonDecode(reportIssuesResultString) as Map<String, dynamic>;
      } catch (e) {
        print('Error loading report issues result: $e');
        reportIssuesResult = null;
      }
    }

    print('OOO === $equifaxScoreTemp');
    print('OOO === $equifaxScoreTemp');

    print('OOO === $equifaxScoreTemp');

    if (transunionScoreTemp?.contains("can't") ?? false) {
      transunionScore = "Can't be \ncalculated";
    } else {
      transunionScore = transunionScoreTemp;
    }

    if (experianScoreTemp?.contains("can't") ?? false) {
      experianScore = "Can't be \ncalculated";
    } else {
      experianScore = experianScoreTemp;
    }

    if (equifaxScoreTemp?.contains("can't") ?? false) {
      equifaxScore = "Can't be \ncalculated";
    } else {
      equifaxScore = equifaxScoreTemp;
    }
  }

  static Future<void> saveCurrentDate() async {
    final prefs = await SharedPreferences.getInstance();

    // Get the current date and format it as "November 16"
    DateTime now = DateTime.now();
    String formattedDate = DateFormat('MMMM d').format(now);

    // Save the formatted date in shared preferences
    await prefs.setString('savedDate', formattedDate);
  }

  Future<void> saveSignatureStatus(bool saved) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('signatureSaved', saved);
    signatureSaved = saved;
    print('Signature status saved: $saved');
  }

  Future<bool> getSignatureStatus() async {
    final prefs = await SharedPreferences.getInstance();
    signatureSaved = prefs.getBool('signatureSaved') ?? false;
    return signatureSaved!;
  }

  Future<void> clearSignatureStatus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('signatureSaved');
    signatureSaved = null;
    print('Signature status cleared');
  }

  Future<void> clearCreditReportData() async {
    final prefs = await SharedPreferences.getInstance();

    // Clear all credit report data
    await prefs.remove('transunionScore');
    await prefs.remove('experianScore');
    await prefs.remove('equifaxScore');
    await prefs.remove('rawTextList');
    await prefs.remove('savedDate');
    await prefs.remove('reportIssuesResult');

    // Reset in-memory data
    transunionScore = null;
    experianScore = null;
    equifaxScore = null;
    rawTextList = [];
    date = null;
    reportIssuesResult = null;

    print('Credit report data cleared');
  }

  // Save signup form data
  Future<void> saveSignupFormData({
    String? fullName,
    String? email,
    String? password,
    String? phone,
    String? phoneCode,
    bool? termsAccepted,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (fullName != null) {
      await prefs.setString('signup_fullName', fullName);
    }
    if (email != null) {
      await prefs.setString('signup_email', email);
    }
    if (password != null) {
      await prefs.setString('signup_password', password);
    }
    if (phone != null) {
      await prefs.setString('signup_phone', phone);
    }
    if (phoneCode != null) {
      await prefs.setString('signup_phoneCode', phoneCode);
    }
    if (termsAccepted != null) {
      await prefs.setBool('signup_termsAccepted', termsAccepted);
    }
  }

  // Load signup form data
  Future<Map<String, dynamic>> loadSignupFormData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'fullName': prefs.getString('signup_fullName'),
      'email': prefs.getString('signup_email'),
      'password': prefs.getString('signup_password'),
      'phone': prefs.getString('signup_phone'),
      'phoneCode': prefs.getString('signup_phoneCode'),
      'termsAccepted': prefs.getBool('signup_termsAccepted') ?? false,
    };
  }

  // Clear signup form data (call after successful signup)
  Future<void> clearSignupFormData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('signup_fullName');
    await prefs.remove('signup_email');
    await prefs.remove('signup_password');
    await prefs.remove('signup_phone');
    await prefs.remove('signup_phoneCode');
    await prefs.remove('signup_termsAccepted');
  }
}
