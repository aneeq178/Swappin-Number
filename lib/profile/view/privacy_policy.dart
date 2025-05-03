import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  _PrivacyPolicyScreenState createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  bool isHumanFriendly = true;

  // Human-friendly privacy policy content
  Widget _buildHumanFriendlyContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Effective Date: June 24, 2024',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
        SizedBox(height: 10.h),
        Text(
          'Welcome to Swappin Number Academy. We are committed to protecting your privacy and ensuring that your personal information is handled in a safe and responsible manner. This Privacy Policy explains how we collect, use, and share your personal data when you use our mobile app.',
          style: TextStyle(height: 1.4, fontSize: 14.sp),
        ),
        SizedBox(height: 15.h),
        Text(
          'Personal Information',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
        SizedBox(height: 10.h),
        Text(
          'We may collect the following personal information when you use our app:\n\n'
          '- Identification Information: Name, email address, phone number, and other contact details.\n'
          '- Credit Information: Credit reports and scores retrieved from Equifax, Experian, and TransUnion.\n'
          '- Account Information: Login credentials, user preferences, and profile settings.\n'
          '- Financial Information: Credit card or payment information for any in-app purchases.',
          style: TextStyle(height: 1.4, fontSize: 14.sp),
        ),
        SizedBox(height: 15.h),
        Text(
          'Data Security',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
        SizedBox(height: 10.h),
        Text(
          'We implement appropriate security measures to protect your personal information from unauthorized access, alteration, disclosure, or destruction. These measures include:',
          style: TextStyle(height: 1.4, fontSize: 14.sp),
        ),
      ],
    );
  }

  // Legal privacy policy content
  Widget _buildLegalContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PRIVACY POLICY',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
        ),
        SizedBox(height: 10.h),
        Text(
          'Last Updated: June 24, 2024',
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14.sp),
        ),
        SizedBox(height: 15.h),
        Text(
          '1. INTRODUCTION',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
        SizedBox(height: 10.h),
        Text(
          'Swappin Number Academy ("we," "us," or "our") respects your privacy and is committed to protecting it through compliance with this policy. This Privacy Policy describes the types of information we may collect from you or that you may provide when you use our mobile application (the "App") and our practices for collecting, using, maintaining, protecting, and disclosing that information.',
          style: TextStyle(height: 1.4, fontSize: 14.sp),
        ),
        SizedBox(height: 15.h),
        Text(
          '2. INFORMATION WE COLLECT',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
        SizedBox(height: 10.h),
        Text(
          'We collect several types of information from and about users of our App, including information:\n\n'
          '• By which you may be personally identified, such as name, email address, telephone number, or any other identifier by which you may be contacted online or offline ("personal information");\n'
          '• Financial information including credit reports, credit scores, and payment information;\n'
          '• About your internet connection, the equipment you use to access our App, and usage details.',
          style: TextStyle(height: 1.4, fontSize: 14.sp),
        ),
        SizedBox(height: 15.h),
        Text(
          '3. LEGAL BASIS FOR PROCESSING',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
        SizedBox(height: 10.h),
        Text(
          'We process your personal information based on:\n\n'
          '• Your consent;\n'
          '• The necessity to perform our contractual obligations;\n'
          '• Compliance with our legal obligations;\n'
          '• Our legitimate interests, provided these do not override your fundamental rights and freedoms.',
          style: TextStyle(height: 1.4, fontSize: 14.sp),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Privacy Policy',
          style: TextStyle(
              color: Colors.black, 
              fontSize: 20.sp, 
              fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black, size: 24.sp),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toggle buttons
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 0.9.sw,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: ToggleButtons(
                  constraints: BoxConstraints.expand(
                    width: (0.9.sw - 2) / 2, // Account for border width
                    height: 40.h,
                  ),
                  borderRadius: BorderRadius.circular(30.r),
                  selectedBorderColor: Colors.transparent,
                  fillColor: Colors.blue,
                  splashColor: Colors.white,
                  selectedColor: Colors.white,
                  isSelected: [isHumanFriendly, !isHumanFriendly],
                  onPressed: (int index) {
                    setState(() {
                      isHumanFriendly = index == 0;
                    });
                  },
                  children: [
                    Text(
                      'HUMAN-FRIENDLY',
                      style: TextStyle(
                        color: isHumanFriendly ? Colors.white : Colors.black,
                        fontSize: 12.sp,
                      ),
                    ),
                    Text(
                      'LEGAL-MUMBO-JUMBO',
                      style: TextStyle(
                        color: isHumanFriendly ? Colors.black : Colors.white,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.h),
            
            // Privacy Policy Content - Now wrapped in Expanded and SingleChildScrollView
            Expanded(
              child: SingleChildScrollView(
                child: Card(
                  color: Colors.white,
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(16.sp),
                    child: isHumanFriendly
                        ? _buildHumanFriendlyContent()
                        : _buildLegalContent(),
                  ),
                ),
              ),
            ),
            
            SizedBox(height: 16.h),
            Text(
              ' Last Updated on June 24, 2024',
              style: TextStyle(height: 1.2, fontSize: 12.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 16.h),

          ],
        ),
      ),
    );
  }
}
