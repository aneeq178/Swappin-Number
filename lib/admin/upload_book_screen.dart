import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart' as path;
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import '../../constants/colors.dart';

class UploadBookScreen extends StatefulWidget {
  const UploadBookScreen({super.key});

  @override
  State<UploadBookScreen> createState() => _UploadBookScreenState();
}

class _UploadBookScreenState extends State<UploadBookScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController authorController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  PlatformFile? selectedFile;
  PlatformFile? selectedThumbnail;
  final FirebaseStorage storage = FirebaseStorage.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Track upload state
  bool isUploading = false;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      setState(() {
        selectedFile = result.files.first;
      });
    }
  }

  Future<void> _pickThumbnail() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      setState(() {
        selectedThumbnail = result.files.first;
      });
    }
  }

  Future<void> _uploadFiles() async {
    if (selectedFile != null && selectedThumbnail != null) {
      setState(() {
        isUploading = true; // Start uploading
      });

      try {
        String fileName = path.basename(selectedFile!.path!);
        String thumbnailName = 'thumb_$fileName';

        // Convert PlatformFile to File
        File file = File(selectedFile!.path!);
        File thumbnail = File(selectedThumbnail!.path!);

        // Upload file to Firebase Storage
        TaskSnapshot fileUploadTask = await storage
            .ref('books/${titleController.text}/$fileName')
            .putFile(file);
        String fileUrl = await fileUploadTask.ref.getDownloadURL();

        // Upload thumbnail to Firebase Storage
        TaskSnapshot thumbnailUploadTask = await storage
            .ref('books/${titleController.text}/$thumbnailName')
            .putFile(thumbnail);
        String thumbnailUrl = await thumbnailUploadTask.ref.getDownloadURL();

        // Add document to Firestore and get the document reference
        CollectionReference booksRef = firestore.collection('books');
        DocumentReference bookRef = await booksRef.add({
          'name': titleController.text,
          'author': authorController.text,
          'price': priceController.text,
          'description': descriptionController.text,
          'url': fileUrl,
          'image': thumbnailUrl,
          'isPurchased': false,
          'addToCart': false,
        });

        // Get the bookId (document ID)
        String bookId = bookRef.id;

        // Update the document with the bookId field
        await bookRef.update({
          'bookId': bookId, // Add the bookId field with the document ID
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Book uploaded successfully!'),
          ));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error uploading to Firestore: $e'),
          ));
        }
      } finally {
        setState(() {
          isUploading = false; // Stop uploading
        });
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select both a file and a thumbnail')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        title: const Text(
          'Upload New Book',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('Title', 'Enter Title', titleController),
              _buildTextField('Author', 'Enter Author', authorController),
              _buildTextField('Price', 'Enter Price', priceController),
              _buildTextField(
                  'Description', 'Enter Description', descriptionController,
                  maxLines: 5),
              const SizedBox(height: 16),
              _buildFilePicker('Click to Upload PDF', _pickFile, selectedFile),
              const SizedBox(height: 16),
              _buildFilePicker('Click to Upload Thumbnail', _pickThumbnail,
                  selectedThumbnail),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44.h,
                child: ElevatedButton(
                  onPressed: isUploading
                      ? null
                      : _uploadFiles, // Disable button while uploading
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButtonColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                    ),
                  ),
                  child: isUploading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CustomLoadingIndicator(
                            size: 25.w,
                          ),
                        )
                      : Text(
                          "Send",
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label, String hint, TextEditingController controller,
      {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.3.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: 8.h),
        SizedBox(
          width: 1.sw,
          height: maxLines == 1 ? 40.h : null,
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            decoration: InputDecoration(
              labelText: hint,
              labelStyle: TextStyle(
                fontSize: 13.3.sp,
                fontWeight: FontWeight.w400,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildFilePicker(
      String label, VoidCallback onTap, PlatformFile? file) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.upload_file, size: 50, color: Colors.grey),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center),
              if (file != null) // Show the selected file name
                Text(
                  'Selected: ${file.name}',
                  style: const TextStyle(color: Colors.black),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
