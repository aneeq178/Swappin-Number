import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auditorium/model/book_model.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';

class EditBookScreen extends StatefulWidget {
  const EditBookScreen({super.key});

  @override
  State<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends State<EditBookScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController authorController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  
  PlatformFile? selectedFile;
  PlatformFile? selectedThumbnail;
  double uploadProgress = 0.0;
  double thumbnailProgress = 0.0;
  bool isUpdating = false;
  
  late Book book;
  bool hasNewFile = false;
  bool hasNewThumbnail = false;
  
  // Firebase instances
  final FirebaseStorage storage = FirebaseStorage.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    // Get book data from arguments
    book = Get.arguments as Book;
    
    // Initialize controllers with book data
    nameController.text = book.name;
    authorController.text = book.author;
    priceController.text = book.price;
    descriptionController.text = book.description;
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedFile = result.files.first;
        hasNewFile = true;
        uploadProgress = 0.0; // Reset progress when new file is selected
      });
    }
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

  Future<void> _updateBook() async {
    if (nameController.text.isEmpty ||
        authorController.text.isEmpty ||
        priceController.text.isEmpty ||
        descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => isUpdating = true);

    try {
      // Update data map with values from text controllers
      Map<String, dynamic> updatedData = {
        'name': nameController.text,
        'author': authorController.text,
        'price': priceController.text,
        'description': descriptionController.text,
      };

      // Handle file uploads if new files were selected
      if (hasNewFile) {
        String fileName = path.basename(selectedFile!.path!);
        File file = File(selectedFile!.path!);

        // Upload the file to Firebase Storage
        UploadTask uploadTask = storage
            .ref('books/${nameController.text}/$fileName')
            .putFile(file);

        // Track upload progress
        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          setState(() {
            uploadProgress =
                (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
          });
        });

        // Wait for upload to complete and get the URL
        TaskSnapshot uploadTaskSnapshot = await uploadTask;
        String fileUrl = await uploadTaskSnapshot.ref.getDownloadURL();

        // Add URL to updatedData
        updatedData['url'] = fileUrl;
      }

      if (hasNewThumbnail) {
        String thumbnailName = 'thumb_${path.basename(selectedThumbnail!.path!)}';
        File thumbnail = File(selectedThumbnail!.path!);

        // Upload the thumbnail to Firebase Storage
        UploadTask thumbnailUploadTask = storage
            .ref('books/${nameController.text}/$thumbnailName')
            .putFile(thumbnail);

        // Track upload progress
        thumbnailUploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          setState(() {
            thumbnailProgress =
                (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
          });
        });

        // Wait for upload to complete and get the URL
        TaskSnapshot thumbnailUploadTaskSnapshot = await thumbnailUploadTask;
        String thumbnailUrl =
            await thumbnailUploadTaskSnapshot.ref.getDownloadURL();

        // Add URL to updatedData
        updatedData['image'] = thumbnailUrl;
      }

      // Update Firestore document
      await firestore.collection('books').doc(book.bookId).update(updatedData);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book updated successfully!')),
        );
        Get.back(); // Navigate back to the previous screen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating book: $e')),
        );
      }
    } finally {
      setState(() => isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Book')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Book name field
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Book Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.h),
            
            // Author field
            TextField(
              controller: authorController,
              decoration: const InputDecoration(
                labelText: 'Author',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.h),
            
            // Price field
            TextField(
              controller: priceController,
              decoration: const InputDecoration(
                labelText: 'Price',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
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
                book.image,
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
            
            SizedBox(height: 24.h),
            
            // Current file info
            Text(
              'Current File: PDF',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            SizedBox(height: 16.h),
            
            // Pick file button
            ElevatedButton.icon(
              onPressed: _pickFile,
              icon: const Icon(Icons.attach_file),
              label: const Text('Choose New File'),
            ),
            
            // Show selected file if any
            if (hasNewFile) ...[
              SizedBox(height: 16.h),
              Text(
                'New File: ${selectedFile!.name}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8.h),
              LinearProgressIndicator(
                value: uploadProgress / 100,
                minHeight: 8,
              ),
              SizedBox(height: 8.h),
              Text('File Upload Progress: ${uploadProgress.toInt()}%'),
            ],
            
            SizedBox(height: 32.h),
            
            // Update button
            SizedBox(
              height: 50.h,
              child: ElevatedButton(
                onPressed: isUpdating ? null : _updateBook,
                child: isUpdating
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomLoadingIndicator(size: 24.w),
                          SizedBox(width: 16.w),
                          const Text('Updating...'),
                        ],
                      )
                    : const Text('Update Book'),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 