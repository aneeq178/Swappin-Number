import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:country_picker/country_picker.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/profile/view/upload_profile_doc.dart'; // Country picker package

class ProofOfResidencyScreen extends StatefulWidget {
  const ProofOfResidencyScreen({super.key});

  @override
  _ProofOfResidencyScreenState createState() => _ProofOfResidencyScreenState();
}

class _ProofOfResidencyScreenState extends State<ProofOfResidencyScreen> {
  String selectedMethod = 'ID Card';
  String countryName = "United States";
  String countryFlag = "https://flagcdn.com/us.svg"; // Default flag for the US

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subtitle for residency proof
            Center(
              child: Column(
                children: [
                  Text(
                    'Proof of Residency',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 28.sp,
                    ),
                  ),
                  Text(
                    "Prove that you live in $countryName",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Nationality Section
            Text(
              'Nationality',
              style: TextStyle(
                fontSize: 16.sp,
                color: const Color(0xFF35424A),
              ),
            ),
            Container(
              height: 56.h,
              margin: EdgeInsets.symmetric(vertical: 8.h),
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFC0C4C7), width: 1.w),
                borderRadius: BorderRadius.circular(9.r),
              ),
              child: Row(
                children: [
                  // Flag and nationality
                  Row(
                    children: [
                      // Uncomment this if you want to display the flag
                      // Image.network(
                      //   countryFlag,
                      //   width: 30.w,
                      //   height: 30.h,
                      // ),
                      SizedBox(width: 10.w),
                      Text(
                        countryName,
                        style: TextStyle(fontSize: 16.sp),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Change Button
                  TextButton(
                    onPressed: () {
                      showCountryPicker(
                        context: context,
                        showPhoneCode: false,
                        onSelect: (Country country) {
                          setState(() {
                            countryName = country.name;
                            countryFlag =
                                "https://flagcdn.com/${country.countryCode.toLowerCase()}.svg";
                          });
                        },
                      );
                    },
                    child: Text('Change',
                        style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.primaryButtonColor)),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Choose Verification Method Text
            Text(
              "Choose Verification Method",
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 20.h),

            // ID Card Selection
            _buildVerificationMethod(
              imagePath: 'assets/images/id_card.png',
              title: 'ID Card',
              value: 'ID Card',
            ),

            // Passport Selection
            _buildVerificationMethod(
              imagePath: 'assets/images/passport.png',
              title: 'Passport',
              value: 'Passport',
            ),

            // Driving License Selection
            _buildVerificationMethod(
              imagePath: 'assets/images/driving_liscence.png',
              title: 'Driving License',
              value: 'Driving License',
            ),

            SizedBox(height: 20.h),

            // Continue Button
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButtonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (context) {
                      return const UploadProfileDocs();
                    },
                  ));
                },
                child: Text(
                  "Continue",
                  style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
            SizedBox(height: 20.h), // Add some space at the bottom
          ],
        ),
      ),
    );
  }

  // Widget for verification method with images and radio buttons
  Widget _buildVerificationMethod({
    required String imagePath,
    required String title,
    required String value,
  }) {
    return Container(
      height: 56.h,
      margin: EdgeInsets.symmetric(vertical: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFC0C4C7), width: 1.w),
        borderRadius: BorderRadius.circular(9.r),
      ),
      child: ListTile(
        leading: Container(
          width: 30.w,
          height: 24.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9.r),
          ),
          child: Image.asset(
            imagePath,
            fit: BoxFit.contain,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(fontSize: 16.sp),
        ),
        trailing: Radio<String>(
          value: value,
          focusColor: AppColors.primaryButtonColor,
          activeColor: AppColors.primaryButtonColor,
          groupValue: selectedMethod,
          onChanged: (String? newValue) {
            setState(() {
              selectedMethod = newValue!;
            });
          },
        ),
      ),
    );
  }
}
