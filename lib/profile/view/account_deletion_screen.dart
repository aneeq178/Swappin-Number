import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auth/controller/auth_controller.dart';
import 'package:swappin_numbers/profile/controller/profile_controller.dart';

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  final ProfileController _profileController = Get.find<ProfileController>();
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _confirmDelete = false;
  bool _understandConsequences = false;
  bool _isLoading = false;
  
  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Deletion'),
        elevation: 0,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delete Your Account',
                style: TextStyle(
                  fontSize: 24.sp, 
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24.h),
              
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, 
                          color: theme.colorScheme.error,
                          size: 24.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Warning',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Deleting your account is permanent and cannot be undone. When you delete your account:',
                      style: TextStyle(fontSize: 16.sp),
                    ),
                    SizedBox(height: 12.h),
                    _buildBulletPoint('All your personal information will be permanently deleted'),
                    _buildBulletPoint('Your posts, comments, and other content will be removed'),
                    _buildBulletPoint('You will lose access to any purchases or subscriptions'),
                    _buildBulletPoint('You will not be able to recover your account'),
                  ],
                ),
              ),
              
              SizedBox(height: 24.h),
              
              // Password confirmation for security
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  hintText: 'Enter your current password',
                  border: OutlineInputBorder(),
                ),
              ),
              
              SizedBox(height: 24.h),
              
              // First confirmation checkbox
              CheckboxListTile(
                title: Text(
                  'I understand that deleting my account will permanently remove all my data',
                  style: TextStyle(fontSize: 16.sp),
                ),
                value: _understandConsequences,
                activeColor: theme.colorScheme.primary,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (bool? value) {
                  setState(() {
                    _understandConsequences = value ?? false;
                  });
                },
              ),
              
              // Second confirmation checkbox
              CheckboxListTile(
                title: Text(
                  'I confirm I want to delete my account',
                  style: TextStyle(fontSize: 16.sp),
                ),
                value: _confirmDelete,
                activeColor: theme.colorScheme.primary,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (bool? value) {
                  setState(() {
                    _confirmDelete = value ?? false;
                  });
                },
              ),
              
              SizedBox(height: 32.h),
              
              // Delete account button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_understandConsequences && _confirmDelete)
                    ? _deleteAccount
                    : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    disabledBackgroundColor: theme.colorScheme.error.withOpacity(0.3),
                  ),
                  child: Text(
                    'Delete My Account',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: 16.h),
              
              // Cancel button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(fontSize: 16.sp),
                  ),
                ),
              ),
              
              SizedBox(height: 32.h),
              
              // Help text
              Text(
                'Need help? If you have concerns about your account but don\'t want to delete it, consider reaching out to our support team.',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
              
              SizedBox(height: 8.h),
              
              InkWell(
                onTap: () => Get.toNamed('/support'),
                child: Text(
                  'Contact Support',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: theme.colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }
  
  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: TextStyle(fontSize: 16.sp)),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 16.sp)),
          ),
        ],
      ),
    );
  }
  
  Future<void> _deleteAccount() async {
    // Validate password
    if (_passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter your password to confirm');
      return;
    }
    
    setState(() {
      _isLoading = true;
    });
    
    // Authenticate user before allowing account deletion
    bool authenticated = await _profileController.reAuthenticate(_passwordController.text);
    
    if (!authenticated) {
      setState(() {
        _isLoading = false;
      });
      Get.snackbar('Error', 'Incorrect password. Please try again.');
      return;
    }
    
    // Show final confirmation dialog
    bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Are you absolutely sure?'),
        content: const Text(
          'This action is permanent and cannot be undone. All your data will be permanently deleted.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Yes, Delete My Account'),
          ),
        ],
      ),
    ) ?? false;
    
    if (confirmDelete) {
      try {
        // Proceed with account deletion
        await _profileController.deleteAccount();
        
        // Sign out the user
        _authController.logOut();
        
        // Navigate to login screen with message
        Get.offAllNamed('/');
        Get.snackbar(
          'Account Deleted', 
          'Your account has been successfully deleted.',
          duration: const Duration(seconds: 5),
        );
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        Get.snackbar('Error', 'Failed to delete account: $e');
      }
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }
} 