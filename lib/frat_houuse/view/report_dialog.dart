import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/moderation_controller.dart';
import '../models/moderation_model.dart';

class ReportDialog extends StatefulWidget {
  final String contentId;
  final String contentType; // "post" or "comment"
  final String reportedUserId;

  const ReportDialog({
    Key? key,
    required this.contentId,
    required this.contentType,
    required this.reportedUserId,
  }) : super(key: key);

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final TextEditingController _reasonController = TextEditingController();
  final ModerationController _moderationController = Get.find<ModerationController>();
  ReportType _selectedType = ReportType.offensive;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 0,
      backgroundColor: Colors.white,
      child: ContentReport(
        context: context,
        contentId: widget.contentId,
        contentType: widget.contentType,
        reportedUserId: widget.reportedUserId,
      ),
    );
  }

  Widget ContentReport({
    required BuildContext context,
    required String contentId,
    required String contentType,
    required String reportedUserId,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          const Text(
            'Report Content',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Report Type Selection
          const Text(
            'What type of issue are you reporting?',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          // Radio buttons for report types
          RadioListTile<ReportType>(
            title: const Text('Offensive Content'),
            value: ReportType.offensive,
            groupValue: _selectedType,
            onChanged: (ReportType? value) {
              setState(() {
                _selectedType = value!;
              });
            },
          ),
          RadioListTile<ReportType>(
            title: const Text('Spam'),
            value: ReportType.spam,
            groupValue: _selectedType,
            onChanged: (ReportType? value) {
              setState(() {
                _selectedType = value!;
              });
            },
          ),
          RadioListTile<ReportType>(
            title: const Text('Inappropriate Content'),
            value: ReportType.inappropriate,
            groupValue: _selectedType,
            onChanged: (ReportType? value) {
              setState(() {
                _selectedType = value!;
              });
            },
          ),
          RadioListTile<ReportType>(
            title: const Text('Violence or Harmful Content'),
            value: ReportType.violence,
            groupValue: _selectedType,
            onChanged: (ReportType? value) {
              setState(() {
                _selectedType = value!;
              });
            },
          ),
          RadioListTile<ReportType>(
            title: const Text('Other'),
            value: ReportType.other,
            groupValue: _selectedType,
            onChanged: (ReportType? value) {
              setState(() {
                _selectedType = value!;
              });
            },
          ),
          
          const SizedBox(height: 16),
          // Reason Text Field
          TextField(
            controller: _reasonController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Please provide additional details',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () async {
                  if (_reasonController.text.isEmpty) {
                    Get.snackbar('Error', 'Please provide a reason for your report.');
                    return;
                  }
                  
                  await _moderationController.reportContent(
                    contentId: contentId,
                    contentType: contentType,
                    reportedUserId: reportedUserId,
                    reason: _reasonController.text,
                    type: _selectedType,
                  );
                  
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                child: const Text('Report'),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 