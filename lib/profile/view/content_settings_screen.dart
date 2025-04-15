import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../auth/model/User_model.dart';
import '../controller/profile_controller.dart';
import '../../common/custom_loading_indicator.dart';

class ContentSettingsScreen extends StatefulWidget {
  const ContentSettingsScreen({Key? key}) : super(key: key);

  @override
  State<ContentSettingsScreen> createState() => _ContentSettingsScreenState();
}

class _ContentSettingsScreenState extends State<ContentSettingsScreen> {
  final ProfileController profileController = Get.find<ProfileController>();
  String _selectedFilterLevel = 'medium';

  @override
  void initState() {
    super.initState();
    _selectedFilterLevel = profileController.userModel.value?.contentFilterLevel ?? 'medium';
  }

  Future<void> _updateFilterLevel(String level) async {
    try {
      // Update the contentFilterLevel in Firestore
      await profileController.updateContentFilterLevel(level);
      Get.snackbar('Success', 'Content filter settings updated.');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update content filter settings.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Content Settings'),
      ),
      body: Obx(() {
        if (profileController.isLoading.value) {
          return Center(child: CustomLoadingIndicator(size: 25));
        }

        if (profileController.userModel.value == null) {
          return const Center(child: Text('No user data found.'));
        }

        final theme = Theme.of(context);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Content Filter Level',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose how strictly you want to filter objectionable content:',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
              const SizedBox(height: 16),
              
              // Low filter
              _buildFilterOption(
                title: 'Low',
                description: 'Show all content. You may see posts that contain potentially offensive content.',
                isSelected: _selectedFilterLevel == 'low',
                onTap: () {
                  setState(() {
                    _selectedFilterLevel = 'low';
                  });
                  _updateFilterLevel('low');
                },
              ),
              
              // Medium filter
              _buildFilterOption(
                title: 'Medium',
                description: 'Posts with potentially offensive content will be shown with a warning.',
                isSelected: _selectedFilterLevel == 'medium',
                onTap: () {
                  setState(() {
                    _selectedFilterLevel = 'medium';
                  });
                  _updateFilterLevel('medium');
                },
              ),
              
              // High filter
              _buildFilterOption(
                title: 'High',
                description: 'Hide or automatically filter out offensive content and potentially harmful posts.',
                isSelected: _selectedFilterLevel == 'high',
                onTap: () {
                  setState(() {
                    _selectedFilterLevel = 'high';
                  });
                  _updateFilterLevel('high');
                },
              ),
              
              const Divider(height: 32),
              
              // Blocked Users Section
              const Text(
                'Blocked Users',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Manage users you\'ve blocked:',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
              const SizedBox(height: 16),
              
              // Blocked users list or button to manage
              ListTile(
                title: const Text('Manage Blocked Users'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // Navigate to a screen to manage blocked users
                  Get.toNamed('/blocked-users');
                },
              ),
              
              const Divider(height: 32),
              
              // Help Section
              const Text(
                'Report Content',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'If you see objectionable content, please report it:',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
              const SizedBox(height: 16),
              
              ListTile(
                title: const Text('How to Report Content'),
                subtitle: const Text('Tap the menu on any post or comment and select "Report"'),
                leading: const Icon(Icons.report_problem),
                tileColor: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildFilterOption({
    required String title,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary.withOpacity(0.1) : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : theme.dividerColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? theme.colorScheme.primary : theme.textTheme.bodySmall?.color,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? theme.colorScheme.primary : theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: theme.textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 