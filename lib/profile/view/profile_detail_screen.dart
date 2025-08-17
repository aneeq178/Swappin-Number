// lib/profile/view/profile_detail_screen.dart

import 'dart:developer';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/constants/colors.dart';

import '../controller/profile_controller.dart';

class ProfileDetailScreen extends StatefulWidget {
  const ProfileDetailScreen({super.key});

  @override
  State<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends State<ProfileDetailScreen> {
  // Variables to store initial values
  String _initialFullName = "";
  String _initialEmail = "";
  String _initialAddress = "";
  String _initialDob = "";
  String _initialGender = "";
  String _initialPhoneNumber = "";
  String _initialPass = "";
  String _userSubId = "";
  var _SubStatus = "";

  // Controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  // Password is optional; handle with care
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // Remove _otpController from here

  final PhoneNumber _initialNumber = PhoneNumber(isoCode: 'PK');
  String phonecode = "+92";
  final ProfileController profileController = Get.find<ProfileController>();

  File? _imageFile; // To store the selected image
  final ImagePicker _picker = ImagePicker();
  bool isEmailVerified = false;
  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _addressController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _phoneController.dispose();

    super.dispose();
  }

  void _showOTPBottomSheet(BuildContext context, String verificationId) {
    // Define a local controller within the bottom sheet
    final TextEditingController localOtpController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false, // Prevent dismissing by tapping outside
      enableDrag: false, // Prevent dismissing by dragging
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Enter the 6-digit OTP",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text(
                "Code sent to +${phonecode.replaceAll('+', '')} ${_phoneController.text}",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 20),
              PinCodeTextField(
                appContext: context,
                length: 6,
                obscureText: false,
                animationType: AnimationType.fade,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(5),
                  fieldHeight: 50,
                  fieldWidth: 40,
                  activeFillColor: Colors.white,
                  inactiveFillColor: Colors.grey[200],
                  selectedFillColor: Colors.white,
                  inactiveColor: Colors.grey,
                  activeColor: Colors.blue,
                  selectedColor: Colors.blue,
                ),
                animationDuration: const Duration(milliseconds: 300),
                enableActiveFill: true,
                controller: localOtpController,
                onCompleted: (value) {},
                onChanged: (value) {
                  print(value);
                },
                beforeTextPaste: (text) {
                  return true; // Allow paste
                },
              ),
              const SizedBox(height: 20),
              Obx(() => SizedBox(
                width: double.infinity,
                height: 44.h,
                child: ElevatedButton(
                  onPressed: profileController.isLoading.value
                      ? null
                      : () {
                          String otp = localOtpController.text;
                          if (otp.length == 6) {
                            confirmPhoneNumber(verificationId, otp);
                            print("OTP Verified: $otp");
                          } else {
                            Get.snackbar("Error", "Please enter the complete 6-digit OTP");
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButtonColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: profileController.isLoading.value
                      ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text("Verify OTP"),
                ),
              )),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close current bottom sheet
                  // Resend OTP
                  startPhoneVerification(phonecode + _phoneController.text);
                },
                child: Text(
                  "Didn't receive code? Resend",
                  style: TextStyle(
                    color: AppColors.primaryButtonColor,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<String> _showReauthDialog() async {
    String password = "";
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Re-authenticate'),
          content: TextField(
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Current Password',
            ),
            onChanged: (value) {
              password = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cancel
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (password.isNotEmpty) {
                  Navigator.of(context).pop(); // Submit
                } else {
                  Get.snackbar('Error', 'Please enter your current password.');
                }
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
    return password;
  }

  @override
  void initState() {
    super.initState();

    // Initialize variables with user data, fallback to empty strings
    _initialFullName = profileController.userModel.value?.name ?? "";
    _initialEmail = profileController.userModel.value?.email ?? "";
    _initialAddress = profileController.userModel.value?.address ?? "";
    _initialDob = profileController.userModel.value?.dateOfBirth ?? "";
    _initialGender = profileController.userModel.value?.gender ?? "";
    _initialPhoneNumber = profileController.userModel.value?.phoneNumber ?? "";
    _initialPass = profileController.userModel.value?.password ?? "";
    _userSubId = profileController.userModel.value?.subscriptionId ?? "";
    // Set these values as initial text for the TextEditingControllers
    _fullNameController.text = _initialFullName;
    _emailController.text = _initialEmail;
    _passwordController.text = _initialPass;
    _addressController.text = _initialAddress;
    _dobController.text = _initialDob;
    _genderController.text = _initialGender;
    _phoneController.text = _initialPhoneNumber;
    isEmailVerified = FirebaseAuth.instance.currentUser!.emailVerified;
    setSubscriptionStatus();
    log(_initialPhoneNumber);
    log(_userSubId);
  }

  void setSubscriptionStatus() async {
    final tempSub = await profileController.getSubscriptionStatus();

    setState(() {
      _SubStatus = tempSub;
    });
  }

  /// Pick image from gallery
  Future<void> _pickImage() async {
    log('in pick image');
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (image != null) {
      if (!mounted) return; // Ensure widget is still mounted
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  void startPhoneVerification(String phoneNumber) {
    profileController.verifyPhoneNumber(
      phoneNumber,
      (message) {
        print(
            message); // This will print if verification is completed automatically
        Get.snackbar("Success", message);
        // Optionally, call _handleProfileUpdate here if verification is auto completed
        if (mounted) {
          // Check if the widget is still mounted
          _handleProfileUpdate();
        }
      },
      (error) {
        print(error); // Handle verification failed
        Get.snackbar("Error", error);
      },
      (verificationId) {
        // Save verificationId to use in code verification step
        if (mounted) {
          // Ensure widget is still mounted
          _showOTPBottomSheet(context, verificationId);
        }

        print('Code sent to $phoneNumber. Verification ID: $verificationId');
      },
      (verificationId) {
        print('Auto retrieval timeout: $verificationId');
        Get.snackbar(
            "Timeout", "Auto retrieval timeout. Please enter OTP manually.");
      },
      // Increased timeout
    );
  }

  void confirmPhoneNumber(String verificationId, String smsCode) async {
    if (!mounted) return; // Ensure widget is still mounted

    Map<String, dynamic> result =
        await profileController.updatePhoneNumber(verificationId, smsCode);

    if (result['success']) {
      Get.snackbar("Success", result['message']);
      Navigator.pop(context); // Close the bottom sheet on success
      await _handleProfileUpdate(); // Call the profile update function
    } else {
      Get.snackbar("Error", result['message']);
      // Don't close the bottom sheet on failure, allow user to try again
    }
  }

  Future<void> _handleProfileUpdate() async {
    if (!mounted) return;

    String fullName = _fullNameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String phoneNumber = _phoneController.text.trim();
    String address = _addressController.text.trim();
    String dateOfBirth = _dobController.text.trim();
    String gender = _genderController.text.trim();

    // Basic validation
    if (fullName.isEmpty ||
        // email.isEmpty ||
        // phoneNumber.isEmpty ||
        address.isEmpty ||
        dateOfBirth.isEmpty ||
        gender.isEmpty) {
      Get.snackbar('Error', 'Please fill in all required fields.');
      return;
    }

    // Check if sensitive fields (email or password) are being changed
    bool isEmailChanged = email != _initialEmail;
    bool isPasswordChanged = password.isNotEmpty && password != _initialPass;
    bool needsReauth = isEmailChanged || isPasswordChanged;

    String currentPassword = '';
    if (needsReauth) {
      // Show reauthentication dialog and get current password
      currentPassword = await _showReauthDialog();
      if (currentPassword.isEmpty) {
        return; // User canceled
      }

      // Re-authenticate the user
      bool reauthSuccess =
          await profileController.reAuthenticate(currentPassword);
      if (!reauthSuccess) {
        Get.snackbar('Error',
            'Re-authentication failed. Please try again or if user email is changed the user must sign in again.');
        return;
      }
    }

    // Proceed with the profile update
    await profileController.updateProfileAfterVerification(
      fullName: fullName,
      email: email,
      password: password,
      phoneNumber: phoneNumber,
      address: address,
      dateOfBirth: dateOfBirth,
      gender: gender,
      profileImage: _imageFile,
      phoneCode: phonecode,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add Detail to your Profile',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: true,
        centerTitle: true,
      ),
      body: Obx(() {
        if (profileController.isLoading.value) {
          return const Center(
              child: CustomLoadingIndicator(
            size: 25,
          ));
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 20.h),

                // Profile Picture and Name
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 50.r,
                            backgroundImage: _imageFile != null
                                ? FileImage(
                                    _imageFile!) // Display the picked image
                                : (profileController.userModel.value?.userAvatar !=
                                                null &&
                                            profileController.userModel.value!
                                                .userAvatar.isNotEmpty
                                        ? NetworkImage(profileController
                                            .userModel.value!.userAvatar)
                                        : const NetworkImage(
                                            'https://via.placeholder.com/100'))
                                    as ImageProvider,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primaryButtonColor,
                                ),
                                padding: EdgeInsets.all(8.r),
                                child: Icon(
                                  Icons.camera_alt_outlined,
                                  size: 20.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        profileController.userModel.value?.name ?? 'Your Name',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        profileController.userModel.value?.email ??
                            'your.email@example.com',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20.h),

                // Full Name Field
                _buildInputField(
                  label: 'Full Name',
                  initialValue: _initialFullName,
                  controller: _fullNameController,
                  icon: Icons.person_outline,
                ),

                // Email Address Field
                _buildInputField(
                  label: 'Email Address',
                  isReadOnly: true,
                  initialValue: _initialEmail,
                  controller: _emailController,
                  icon: Icons.email_outlined,
                ),

                // Password Field (Optional)
                _buildInputField(
                  label: 'Password',
                  controller: _passwordController,
                  icon: Icons.lock_outline,
                  isPassword: false, // Change to true for password fields
                  hintText: '********',
                ),

                // Phone Field
                _buildPhoneInputField(),

                // Address Field
                _buildInputField(
                  label: 'Address',
                  controller: _addressController,
                  icon: Icons.location_on_outlined,
                ),

                // Date of Birth Field
                _buildDobField(),

                // Gender Selection Field
                _buildGenderPicker(),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(height: 16.h),
                  Padding(
                    padding: EdgeInsets.only(bottom: 5.0.r),
                    child: Text(
                      "Subscription Status",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                      padding: EdgeInsets.all(2.r),
                      width: 1.sw,
                      height: 48.h,
                      decoration: BoxDecoration(
                          border: Border.all(
                            width: 1.w,
                          ),
                          borderRadius: BorderRadius.circular(8.w)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: 10.h, horizontal: 10.w),
                        child: Text(
                          _SubStatus.toUpperCase(),
                          textAlign: TextAlign.start,
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.w500),
                        ),
                      )),
                ]),
                // Continue Button
                SizedBox(height: 20.h),
                SizedBox(
                  width: double.infinity,
                  height: 44.h,
                  child: ElevatedButton(
                    onPressed: profileController.isLoading.value
                        ? null
                        : () {
                            // Start phone verification before updating profile
                            if (_initialPhoneNumber != _phoneController.text) {
                              startPhoneVerification(
                                  phonecode + _phoneController.text);
                              log(phonecode + _phoneController.text);
                              log(_initialPhoneNumber);
                            } else {
                              _handleProfileUpdate();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButtonColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: profileController.isLoading.value
                        ? SizedBox(
                            width: 20.w,
                            height: 20.h,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            _initialPhoneNumber != _phoneController.text
                                ? 'Verify Phone'
                                : 'Save Profile',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        );
      }),
    );
  }

  // Helper Method for Input Fields
  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String initialValue = "",
    bool isPassword = false,
    String hintText = '',
    bool isReadOnly = false, // New parameter to make the TextField read-only
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.h),
        Padding(
          padding: EdgeInsets.only(bottom: 5.0.r),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.all(2.r),
          width: 1.sw,
          height: 48.h,
          child: TextField(
            controller: controller,
            obscureText: isPassword,
            readOnly: isReadOnly, // Disable input if isReadOnly is true
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: Icon(icon),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Helper Method for Phone Field
  Widget _buildPhoneInputField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.h),
        Padding(
          padding: EdgeInsets.only(bottom: 5.0.r),
          child: Text(
            'Telephone',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(width: 1, color: AppColors.neutralText),
          ),
          child: Padding(
            padding: EdgeInsets.all(1.r),
            child: Row(
              children: [
                // Country Code Picker
                Expanded(
                  flex: 2,
                  child: InternationalPhoneNumberInput(
                    onInputChanged: (PhoneNumber number) {
                      setState(() {
                        phonecode = number.phoneNumber.toString();
                      });
                      log(phonecode);
                    },
                    selectorConfig: const SelectorConfig(
                      selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                      showFlags: true,
                    ),
                    ignoreBlank: false,
                    autoValidateMode: AutovalidateMode.disabled,
                    selectorTextStyle: TextStyle(fontSize: 14.sp),
                    initialValue: _initialNumber,
                    formatInput: false,
                    isEnabled: false,
                    inputDecoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: '',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                      decimal: true,
                    ),
                  ),
                ),
                // Phone Number Text Field
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _phoneController,
                    readOnly: true,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: '3122278737',
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                      ),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                // Telephone Icon
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0.r),
                  child: const Icon(Icons.phone),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Helper Method for Gender Picker
  Widget _buildGenderPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.h),
        Padding(
          padding: EdgeInsets.only(bottom: 5.0.r),
          child: Text(
            'Select Gender',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
          ),
        ),
        SizedBox(
          width: 1.sw,
          height: 50.h,
          child: DropdownButtonFormField<String>(
            value: _genderController.text.isNotEmpty
                ? _genderController.text
                : null,
            items: ['Male', 'Female', 'Other'].map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value, style: TextStyle(fontSize: 14.sp)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _genderController.text = value ?? '';
              });
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              hintText: 'Select Gender',
              hintStyle: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w400),
              // suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
          ),
        ),
      ],
    );
  }

  // Helper Method for Date of Birth Field
  Widget _buildDobField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.h),
        Padding(
          padding: EdgeInsets.only(bottom: 5.0.r),
          child: Text(
            'Date of Birth',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
          ),
        ),
        SizedBox(
          width: 1.sw,
          height: 48.h,
          child: GestureDetector(
            onTap: () {
                              DatePicker.showDatePicker(
                  context,
                  pickerMode: DateTimePickerMode.date,
                  minDateTime: DateTime(1900, 1, 1),
                  maxDateTime: DateTime.now(),
                  initialDateTime: DateTime.now(),
                  dateFormat: 'MM/dd/yyyy',
                  onConfirm: (date, List<int> indexes) {
                    if (!mounted) return; // Ensure widget is still mounted
                    setState(() {
                      _dobController.text =
                          "${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year.toString().substring(2)}";
                    });
                  },
                );
            },
            child: AbsorbPointer(
              child: TextField(
                controller: _dobController,
                decoration: InputDecoration(
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                  hintText: 'Select your date of birth',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
