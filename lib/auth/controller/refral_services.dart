import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReferralEmailService {
  static const String _baseUrl = 'https://api-xmoaqn3sna-uc.a.run.app';

  static Future<String?> getAuthToken() async {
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

  static Future<Map<String, dynamic>> sendReferralEmail({
    required String recipientEmail,
    required String referrerName,
    required String referralCode,
  }) async {
    try {
      // Get authentication token
      final token = await getAuthToken();

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'error': 'Authentication required',
          'message': 'Authentication required. Please login again.'
        };
      }

      final url = Uri.parse('$_baseUrl/send-email');
      
      // Create the email content with the referral information
      final emailContent = _createEmailContent(referrerName, referralCode);
      
      final requestBody = {
        "email": recipientEmail,
        "subject": "Join me on SwappinNumbers",
        "content": emailContent,
      };

      log('Sending referral email to: $recipientEmail');
      log('Request body: ${json.encode(requestBody)}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(requestBody),
      );

      log('Email API Response: ${response.statusCode} ${response.reasonPhrase}');
      log('Response Body: ${response.body}');

      if (response.statusCode == 201) {
        final responseData = json.decode(response.body);
        log('Referral email sent successfully to: $recipientEmail');
        return {
          'success': true,
          'data': responseData,
          'message': 'Referral email sent successfully!'
        };
      } else if (response.statusCode == 401) {
        log('Failed to send email. Status: ${response.statusCode} - ${response.body}');
        return {
          'success': false,
          'error': 'Authentication failed',
          'message': 'Authentication failed. Please login again.'
        };
      } else {
        log('Failed to send email. Status: ${response.statusCode} - ${response.body}');
        return {
          'success': false,
          'error': 'Failed to send email. Status: ${response.statusCode}',
          'message': 'Failed to send referral email. Please try again.'
        };
      }
    } catch (e) {
      log('Error sending email: $e');
      return {
        'success': false,
        'error': e.toString(),
        'message': 'An error occurred while sending the email.'
      };
    }
  }

  static String _createEmailContent(String referrerName, String referralCode) {
    return '''
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html dir="ltr" lang="en">
<head>
    <link rel="preload" as="image" href="https://swappingnumbersacademy.com/FavIcon.png"/>
    <meta content="text/html; charset=UTF-8" http-equiv="Content-Type"/>
    <meta name="x-apple-disable-message-reformatting"/>
</head>
<body style="background-color:#ffffff;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Oxygen-Sans,Ubuntu,Cantarell,'Helvetica Neue',sans-serif">
    <div style="display:none;overflow:hidden;line-height:1px;opacity:0;max-height:0;max-width:0" data-skip-in-text="true">
        Join Swappin Numbers Academy!
    </div>
    <table align="center" width="100%" border="0" cellPadding="0" cellSpacing="0" role="presentation" style="max-width:37.5em;margin:0 auto;padding:20px 10px 48px">
        <tbody>
            <tr style="width:100%">
                <td>
                    <img alt="Swappin Numbers Logo" height="170" src="https://swappingnumbersacademy.com/FavIcon.png" style="display:block;outline:none;border:none;text-decoration:none;margin:0 auto" width="170"/>
                    <p style="font-size:16px;line-height:26px;margin-top:16px;margin-bottom:16px">Hi there,</p>
                    <p style="font-size:16px;line-height:26px;margin-top:16px;margin-bottom:16px">Your friend $referrerName has invited you to join Swappin Numbers Academy!</p>
                    <p style="font-size:16px;line-height:26px;margin-top:16px;margin-bottom:16px">You've been invited to join Swappin Numbers Academy, a platform designed to help you achieve financial success.</p>
                    <p style="font-size:16px;line-height:26px;margin-top:16px;margin-bottom:16px">Click the button below to get started:</p>
                    <table align="center" width="100%" border="0" cellPadding="0" cellSpacing="0" role="presentation" style="text-align:center">
                        <tbody>
                            <tr>
                                <td>
                                    <a href="https://swappingnumbersacademy.com/referral/$referralCode" style="line-height:100%;text-decoration:none;display:block;max-width:100%;mso-padding-alt:0px;background-color:#444B8C;border-radius:5px;color:#fff;font-size:16px;font-weight:bold;text-align:center;padding:10px 20px;padding-top:10px;padding-right:20px;padding-bottom:10px;padding-left:20px" target="_blank">
                                        <span style="max-width:100%;display:inline-block;line-height:120%;mso-padding-alt:0px;mso-text-raise:7.5px">Join Swappin Numbers</span>
                                    </a>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                    <p style="font-size:16px;line-height:26px;margin-top:16px;margin-bottom:16px">Best regards,<br/>The Swappin Numbers Team</p>
                    <hr style="border-color:#cccccc;margin:20px 0"/>
                    <p style="font-size:12px;line-height:24px;color:#8898aa;margin-top:16px;margin-bottom:16px">Swappin Numbers Academy, Your Success Is Limitless.</p>
                    <p style="font-size:12px;line-height:24px;color:#8898aa;margin-top:16px;margin-bottom:16px">P.S. If you don't see this email in your inbox, please check your spam or junk folder.</p>
                </td>
            </tr>
        </tbody>
    </table>
</body>
</html>
''';
  }

  static void showResultDialog(BuildContext context, Map<String, dynamic> result) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(result['success'] ? 'Success' : 'Error'),
          content: Text(result['message']),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
