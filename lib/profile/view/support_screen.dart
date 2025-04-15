import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({Key? key}) : super(key: key);

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@swappinnumbers.com',
      query: encodeQueryParameters({
        'subject': 'Support Request - Swappin Numbers App',
      }),
    );
    
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      Get.snackbar(
        'Error',
        'Could not launch email client',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
  
  Future<void> _launchPhone() async {
    final Uri phoneLaunchUri = Uri(
      scheme: 'tel',
      path: '+1234567890',  // Replace with actual support phone number
    );
    
    if (await canLaunchUrl(phoneLaunchUri)) {
      await launchUrl(phoneLaunchUri);
    } else {
      Get.snackbar(
        'Error',
        'Could not launch phone app',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Support'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'We\'re Here to Help',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'If you need assistance with your account or have questions about our services, please reach out to our support team.',
              style: TextStyle(fontSize: 16.sp),
            ),
            SizedBox(height: 32.h),
            
            // Contact Methods
            _buildSectionTitle('Contact Methods'),
            
            // Email Support
            _buildContactCard(
              context,
              icon: Icons.email_outlined,
              title: 'Email Support',
              description: 'support@swappinnumbers.com',
              onTap: _launchEmail,
            ),
            
            SizedBox(height: 16.h),
            
            // Phone Support
            _buildContactCard(
              context,
              icon: Icons.phone_outlined,
              title: 'Phone Support',
              description: '+1 (234) 567-890',
              onTap: _launchPhone,
            ),
            
            SizedBox(height: 32.h),
            
            // FAQ Section
            _buildSectionTitle('Frequently Asked Questions'),
            
            _buildFaqItem(
              context,
              question: 'How do I update my profile information?',
              answer: 'To update your profile, go to the Profile tab and tap on your profile picture. From there, you can edit your personal information.',
            ),
            
            _buildFaqItem(
              context,
              question: 'How can I reset my password?',
              answer: 'If you forgot your password, go to the login screen and tap on "Forgot Password". Follow the instructions sent to your email to reset your password.',
            ),
            
            _buildFaqItem(
              context,
              question: 'Can I change my email address?',
              answer: 'Yes, you can change your email address from your profile settings. You will need to verify the new email address before the change takes effect.',
            ),
            
            _buildFaqItem(
              context,
              question: 'How do I cancel my subscription?',
              answer: 'To cancel your subscription, go to the Subscription section in your profile and select "Cancel Subscription". Follow the prompts to complete the cancellation.',
            ),
            
            SizedBox(height: 32.h),
            
            Center(
              child: Text(
                'Support Hours: Monday-Friday, 9AM-5PM EST',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: theme.textTheme.bodySmall?.color,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
  
  Widget _buildContactCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              Icon(
                icon,
                size: 32.sp,
                color: theme.colorScheme.primary,
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16.sp,
                color: theme.iconTheme.color?.withOpacity(0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildFaqItem(
    BuildContext context, {
    required String question,
    required String answer,
  }) {
    return ExpansionTile(
      title: Text(
        question,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            answer,
            style: TextStyle(fontSize: 14.sp),
          ),
        ),
      ],
    );
  }
} 