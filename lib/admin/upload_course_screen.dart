import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';

class UploadCourseScreen extends StatefulWidget {
  const UploadCourseScreen({super.key});

  @override
  State<UploadCourseScreen> createState() => _UploadCourseScreenState();
}

class _UploadCourseScreenState extends State<UploadCourseScreen> {
  List<UploadFile> selectedFiles = [];
  PlatformFile? selectedThumbnail;
  double thumbnailProgress = 0.0;
  bool isUploading = false;

  // Firebase storage and Firestore instances
  final FirebaseStorage storage = FirebaseStorage.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Controllers for title and description
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  Future<void> _addNewFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.video, // Restrict to video files
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedFiles.add(UploadFile(
          file: result.files.first,
          titleController: TextEditingController(),
          progress: 0.0,
        ));
      });
    }
  }

  Future<void> _pickThumbnail() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedThumbnail = result.files.first;
        thumbnailProgress =
            0.0; // Reset progress when new thumbnail is selected
      });
    }
  }

  Future<void> _uploadFiles() async {
    if (selectedFiles.isNotEmpty && selectedThumbnail != null) {
      setState(() => isUploading = true);

      try {
        // Upload thumbnail to Firebase Storage with progress tracking
        String thumbnailName =
            'thumb_${path.basename(selectedThumbnail!.path!)}';
        File thumbnail = File(selectedThumbnail!.path!);

        UploadTask thumbnailUploadTask = storage
            .ref('courses/${titleController.text}/$thumbnailName')
            .putFile(thumbnail);

        int lastThumbnailProgress = 0;
        thumbnailUploadTask.snapshotEvents.listen((event) {
          int currentProgress =
              ((event.bytesTransferred / event.totalBytes) * 100).round();

          if (currentProgress >= lastThumbnailProgress + 10) {
            setState(() {
              thumbnailProgress = currentProgress.toDouble();
              lastThumbnailProgress = currentProgress;
            });
          }
        });

        TaskSnapshot thumbnailSnapshot = await thumbnailUploadTask;
        String uploadedThumbnailUrl =
            await thumbnailSnapshot.ref.getDownloadURL();

        List<Map<String, String>> uploadedFiles = [];

        // Loop through each video file and upload with progress tracking
        for (var file in selectedFiles) {
          String fileName = path.basename(file.file.path!);
          File videoFile = File(file.file.path!);

          UploadTask uploadTask = storage
              .ref('courses/${titleController.text}/$fileName')
              .putFile(videoFile);

          int lastReportedProgress = 0;
          uploadTask.snapshotEvents.listen((event) {
            int currentProgress =
                ((event.bytesTransferred / event.totalBytes) * 100).round();

            if (currentProgress >= lastReportedProgress + 10) {
              setState(() {
                file.progress = currentProgress.toDouble();
                lastReportedProgress = currentProgress;
              });
            }
          });

          TaskSnapshot taskSnapshot = await uploadTask;
          String fileUrl = await taskSnapshot.ref.getDownloadURL();

          uploadedFiles.add({
            'url': fileUrl,
            'title': file.titleController.text,
          });
        }

        // Add document to Firestore
        await firestore.collection('courses').add({
          'title': titleController.text,
          'description': descriptionController.text,
          'files': uploadedFiles,
          'thumbnailUrl': uploadedThumbnailUrl,
          'isPurchased': false,
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Course uploaded successfully!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error uploading to Firestore: $e')),
          );
        }
      } finally {
        setState(() => isUploading = false);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please select both files and a thumbnail')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload New Course')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Enter Title',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Enter Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
              ),
              SizedBox(height: 16.h),
              // Thumbnail Upload Section
              GestureDetector(
                onTap: _pickThumbnail,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      selectedThumbnail != null
                          ? 'Thumbnail: ${selectedThumbnail!.name}'
                          : 'Click to Upload Thumbnail',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              if (selectedThumbnail != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(
                      value: thumbnailProgress / 100,
                      minHeight: 8,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation(Colors.green),
                    ),
                    SizedBox(height: 8.h),
                    Text('Thumbnail Progress: ${thumbnailProgress.toInt()}%'),
                  ],
                ),
              SizedBox(height: 16.h),
              // Add files and titles
              ListView.builder(
                shrinkWrap: true,
                itemCount: selectedFiles.length,
                itemBuilder: (context, index) {
                  final file = selectedFiles[index];
                  return Column(
                    children: [
                      TextField(
                        controller: file.titleController,
                        decoration: InputDecoration(
                          labelText: 'Enter Title for File ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text('Selected File: ${file.file.name}'),
                      LinearProgressIndicator(
                        value: file.progress / 100,
                        minHeight: 8,
                        backgroundColor: Colors.grey[200],
                        valueColor: const AlwaysStoppedAnimation(Colors.blue),
                      ),
                      SizedBox(height: 16.h),
                    ],
                  );
                },
              ),
              ElevatedButton(
                onPressed: _addNewFile,
                child: const Text('Add New File'),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isUploading ? null : _uploadFiles,
                  child: isUploading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomLoadingIndicator(size: 25.w),
                            SizedBox(width: 12.w),
                            const Text('Uploading...'),
                          ],
                        )
                      : const Text('Upload Course'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UploadFile {
  PlatformFile file;
  TextEditingController titleController;
  double progress;

  UploadFile({
    required this.file,
    required this.titleController,
    required this.progress,
  });
}
