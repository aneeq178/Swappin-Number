import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auditorium/model/course_model.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';

class EditCourseScreen extends StatefulWidget {
  const EditCourseScreen({super.key});

  @override
  State<EditCourseScreen> createState() => _EditCourseScreenState();
}

class _EditCourseScreenState extends State<EditCourseScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  
  List<CourseFileEdit> courseFiles = [];
  PlatformFile? selectedThumbnail;
  double thumbnailProgress = 0.0;
  bool isUpdating = false;
  bool hasNewThumbnail = false;
  
  late CourseModel course;
  
  // Firebase instances
  final FirebaseStorage storage = FirebaseStorage.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    // Get course data from arguments
    course = Get.arguments as CourseModel;
    
    // Initialize controllers with course data
    titleController.text = course.title;
    descriptionController.text = course.description;
    
    // Initialize course files
    courseFiles = course.files.map((file) => 
      CourseFileEdit(
        id: UniqueKey().toString(),
        originalTitle: file.title,
        originalUrl: file.url,
        titleController: TextEditingController(text: file.title),
        file: null,
        hasNewFile: false,
        progress: 0.0,
      ),
    ).toList();
  }

  Future<void> _pickThumbnail() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedThumbnail = result.files.first;
        hasNewThumbnail = true;
        thumbnailProgress = 0.0; // Reset progress when new thumbnail is selected
      });
    }
  }

  Future<void> _addNewFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.video, // Restrict to video files
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        courseFiles.add(
          CourseFileEdit(
            id: UniqueKey().toString(),
            originalTitle: '',
            originalUrl: '',
            titleController: TextEditingController(),
            file: result.files.first,
            hasNewFile: true,
            progress: 0.0,
          ),
        );
      });
    }
  }

  void _removeFile(int index) {
    setState(() {
      courseFiles.removeAt(index);
    });
  }

  Future<void> _updateCourse() async {
    if (titleController.text.isEmpty || descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    // Check if all files have titles
    for (var courseFile in courseFiles) {
      if (courseFile.titleController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please provide a title for all files')),
        );
        return;
      }
    }

    setState(() => isUpdating = true);

    try {
      // Start with basic course data
      Map<String, dynamic> updatedData = {
        'title': titleController.text,
        'description': descriptionController.text,
      };

      // Handle thumbnail upload if a new one was selected
      if (hasNewThumbnail) {
        String thumbnailName = 'thumb_${path.basename(selectedThumbnail!.path!)}';
        File thumbnail = File(selectedThumbnail!.path!);
        
        UploadTask thumbnailUploadTask = storage
            .ref('courses/${titleController.text}/$thumbnailName')
            .putFile(thumbnail);

        thumbnailUploadTask.snapshotEvents.listen((event) {
          setState(() {
            thumbnailProgress = (event.bytesTransferred / event.totalBytes) * 100;
          });
        });

        TaskSnapshot thumbnailSnapshot = await thumbnailUploadTask;
        String uploadedThumbnailUrl = await thumbnailSnapshot.ref.getDownloadURL();
        
        updatedData['thumbnailUrl'] = uploadedThumbnailUrl;
      }

      // Process course files
      List<Map<String, String>> updatedFiles = [];
      
      for (var courseFile in courseFiles) {
        Map<String, String> fileData = {};
        
        // If this file has a new upload
        if (courseFile.hasNewFile && courseFile.file != null) {
          String fileName = path.basename(courseFile.file!.path!);
          File videoFile = File(courseFile.file!.path!);
          
          UploadTask uploadTask = storage
              .ref('courses/${titleController.text}/$fileName')
              .putFile(videoFile);
          
          int lastReportedProgress = 0;
          uploadTask.snapshotEvents.listen((event) {
            int currentProgress = ((event.bytesTransferred / event.totalBytes) * 100).round();
            
            if (currentProgress >= lastReportedProgress + 10) {
              setState(() {
                courseFile.progress = currentProgress.toDouble();
                lastReportedProgress = currentProgress;
              });
            }
          });
          
          TaskSnapshot taskSnapshot = await uploadTask;
          String fileUrl = await taskSnapshot.ref.getDownloadURL();
          
          fileData = {
            'title': courseFile.titleController.text,
            'url': fileUrl,
          };
        } else {
          // Use existing URL with potentially updated title
          fileData = {
            'title': courseFile.titleController.text,
            'url': courseFile.originalUrl,
          };
        }
        
        updatedFiles.add(fileData);
      }
      
      updatedData['files'] = updatedFiles;
      
      // Update Firestore document
      await firestore.collection('courses').doc(course.id).update(updatedData);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Course updated successfully!')),
        );
        Get.back(); // Navigate back to the previous screen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating course: $e')),
        );
      }
    } finally {
      setState(() => isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Course')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Course title field
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Course Title',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.h),
            
            // Description field
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            SizedBox(height: 24.h),
            
            // Current thumbnail
            Text(
              'Current Thumbnail:',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.network(
                course.thumbnailUrl,
                height: 150.h,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => 
                    Container(
                      height: 150.h,
                      color: Colors.grey[300],
                      child: const Center(child: Icon(Icons.error)),
                    ),
              ),
            ),
            SizedBox(height: 16.h),
            
            // Pick thumbnail button
            ElevatedButton.icon(
              onPressed: _pickThumbnail,
              icon: const Icon(Icons.image),
              label: const Text('Choose New Thumbnail'),
            ),
            
            // Show selected thumbnail if any
            if (hasNewThumbnail) ...[
              SizedBox(height: 16.h),
              Text(
                'New Thumbnail: ${selectedThumbnail!.name}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8.h),
              LinearProgressIndicator(
                value: thumbnailProgress / 100,
                minHeight: 8,
              ),
              SizedBox(height: 8.h),
              Text('Thumbnail Upload Progress: ${thumbnailProgress.toInt()}%'),
            ],
            
            SizedBox(height: 32.h),
            
            // Course files section
            Text(
              'Course Files (${courseFiles.length})',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            
            // List of course files
            ...List.generate(courseFiles.length, (index) {
              final file = courseFiles[index];
              return Card(
                margin: EdgeInsets.only(bottom: 16.h),
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'File ${index + 1}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _removeFile(index),
                            icon: const Icon(Icons.delete, color: Colors.red),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      TextField(
                        controller: file.titleController,
                        decoration: const InputDecoration(
                          labelText: 'File Title',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        file.hasNewFile && file.file != null
                            ? 'New File: ${file.file!.name}'
                            : 'Current File: ${file.originalTitle}',
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton.icon(
                        onPressed: () async {
                          FilePickerResult? result = await FilePicker.platform.pickFiles(
                            type: FileType.video,
                          );
                          
                          if (result != null && result.files.isNotEmpty) {
                            setState(() {
                              courseFiles[index].file = result.files.first;
                              courseFiles[index].hasNewFile = true;
                              courseFiles[index].progress = 0.0;
                            });
                          }
                        },
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Choose New File'),
                      ),
                      if (file.hasNewFile && file.progress > 0) ...[
                        SizedBox(height: 8.h),
                        LinearProgressIndicator(
                          value: file.progress / 100,
                          minHeight: 8,
                        ),
                        SizedBox(height: 8.h),
                        Text('Upload Progress: ${file.progress.toInt()}%'),
                      ],
                    ],
                  ),
                ),
              );
            }),
            
            // Add new file button
            ElevatedButton.icon(
              onPressed: _addNewFile,
              icon: const Icon(Icons.add),
              label: const Text('Add New File'),
            ),
            
            SizedBox(height: 32.h),
            
            // Update button
            SizedBox(
              height: 50.h,
              child: ElevatedButton(
                onPressed: isUpdating ? null : _updateCourse,
                child: isUpdating
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomLoadingIndicator(size: 24.w),
                          SizedBox(width: 16.w),
                          const Text('Updating Course...'),
                        ],
                      )
                    : const Text('Update Course'),
              ),
            ),
            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }
}

class CourseFileEdit {
  final String id;
  final String originalTitle;
  final String originalUrl;
  final TextEditingController titleController;
  PlatformFile? file;
  bool hasNewFile;
  double progress;
  
  CourseFileEdit({
    required this.id,
    required this.originalTitle,
    required this.originalUrl,
    required this.titleController,
    required this.file,
    required this.hasNewFile,
    required this.progress,
  });
} 