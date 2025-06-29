import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart' as dio; // Alias Dio imports
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/dean_office/controller/dispute_controller.dart';
import '../../constants/colors.dart';
import '../model/post_grid_model.dart';
import 'package:get/get_connect/http/src/multipart/form_data.dart'
    as get_form_data; // Alias GetX FormData import

class UploadDocumentScreen extends StatefulWidget {
  const UploadDocumentScreen({super.key});

  @override
  _UploadDocumentScreenState createState() => _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends State<UploadDocumentScreen> {
  List<UploadFile> files = [];
  bool isUploading = false;
  String? _disputeText;
  List<File> _selectedFiles = [];
  bool _isLoading = false;
  String? _responseMessage;
  String? _selectedBureau;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  // Credit bureau options
  final List<Map<String, String>> _bureaus = [
    {
      'name': 'Equifax',
      'address': 'Equifax Information Services LLC\nP.O. Box 740256\nAtlanta, GA 30374-0256\nUSA',
    },
    {
      'name': 'Experian',
      'address': 'Experian\nP.O. Box 4500\nAllen, TX 75013\nUSA',
    },
    {
      'name': 'TransUnion',
      'address': 'TransUnion Consumer Solutions\nP.O. Box 2000\nChester, PA 19016-2000\nUSA',
    },
  ];

  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
        allowCompression: false,
      );

      if (result != null && result.files.isNotEmpty) {
        print('Selected ${result.files.length} files');
        
        setState(() {
          // Add all selected files to existing files (don't clear)
          for (var platformFile in result.files) {
            if (platformFile.path != null) {
              // Check if file is already added to avoid duplicates
              bool alreadyAdded = files.any((f) => f.file.name == platformFile.name && f.file.size == platformFile.size);
              if (!alreadyAdded) {
                files.add(UploadFile(file: platformFile));
                _selectedFiles.add(File(platformFile.path!));
                print('Added file: ${platformFile.name} (${platformFile.size} bytes)');
              } else {
                print('File ${platformFile.name} already exists, skipping');
              }
            }
          }
        });
        
        Get.snackbar(
          "Success",
          "Selected ${result.files.length} PDF file(s). Total files: ${files.length}",
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          "Info",
          "No files selected",
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      print('Error picking files: $e');
      Get.snackbar(
        "Error",
        "Failed to select files: $e",
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Future<void> _uploadFile(PlatformFile file) async {
    final dioInstance = dio.Dio();

    dio.FormData formData = dio.FormData.fromMap({
      "file": await dio.MultipartFile.fromFile(file.path!, filename: file.name),
    });

    try {
      await dioInstance.post(
        "https://your-upload-api-url.com/upload",
        data: formData,
        onSendProgress: (int sent, int total) {
          setState(() {
            files.firstWhere((f) => f.file.name == file.name).progress =
                (sent / total);
          });
        },
      );
    } catch (e) {
      print("Error uploading file: $e");
    }
  }

  Future<File> _generatePdf(String content) async {
    final pdf = pw.Document();

    // Create a PDF with the correct size (8.5x11 inches)
    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.letter, // Standard letter size 8.5x11
      build: (pw.Context context) {
        return pw.Center(
          child: pw.Text(content, style: const pw.TextStyle(fontSize: 12)),
        );
      },
    ));

    // Save the PDF to a file
    final output = await getTemporaryDirectory();
    final filePath = '${output.path}/dispute_letter.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  Future<void> _sendDisputeLetter() async {
    if (_titleController.text.isEmpty || _descriptionController.text.isEmpty) {
      Get.snackbar(
        "Error", 
        "Please enter both dispute title and description.",
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (_selectedFiles.isEmpty) {
      Get.snackbar(
        "Error", 
        "Please upload at least one PDF document for your dispute.",
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (_selectedBureau == null) {
      Get.snackbar(
        "Error", 
        "Please select a credit bureau to send your dispute to.",
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Create the letter content
      final letterContent = 'Dear Credit Bureau,\n\n'
          '${_titleController.text}\n\n${_descriptionController.text}\n\nSincerely,\nJohn Doe';
      
      // Get the selected bureau address
      final selectedBureauAddress = _bureaus
          .firstWhere((bureau) => bureau['name'] == _selectedBureau)['address'];
      
      // Use DisputeController to create a new dispute with the uploaded PDFs
      final disputeController = Get.put(DisputeController());
      final success = await disputeController.createDispute(
        _titleController.text,
        _descriptionController.text,
        letterContent,
        uploadedPdfFiles: _selectedFiles,
        bureauAddress: selectedBureauAddress,
      );

      if (success) {
        Get.snackbar(
          "Success",
          "Dispute submitted for review",
          snackPosition: SnackPosition.TOP,
        );
        
        // Clear form fields
        _titleController.clear();
        _descriptionController.clear();
        setState(() {
          files.clear();
          _selectedFiles.clear();
          _selectedBureau = null;
        });
      } else {
        log("Failed to submit dispute. Please try again. $success");
        Get.snackbar(
          "Error",
          "Failed to submit dispute. Please try again.",
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      log('Error submitting dispute: $e');
      Get.snackbar(
        "Error",
        "An error occurred: $e",
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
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
          'Send Dispute',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dispute Title',
                style: TextStyle(
                  fontSize: 13.3.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 8.h),
              SizedBox(
                width: 1.sw,
                height: 40.h,
                child: TextField(
                  controller: _titleController,
                  onChanged: (value) {
                    setState(() {
                      _disputeText = 'Dear Credit Bureau,\n\n'
                          '$value\n\nSincerely,\nJohn Doe';
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Enter Title',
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
              Text(
                'Description',
                style: TextStyle(
                  fontSize: 13.3.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 8.h),
              SizedBox(
                width: 1.sw,
                child: TextField(
                  controller: _descriptionController,
                  maxLines: 5,
                  onChanged: (value) {
                    setState(() {
                      _disputeText = 'Dear Credit Bureau,\n\n'
                          '${_titleController.text}\n\n$value\n\nSincerely,\nJohn Doe';
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Enter Description',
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
              Text(
                'Select Credit Bureau',
                style: TextStyle(
                  fontSize: 13.3.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                width: 1.sw,
                height: 50.h,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedBureau,
                    hint: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Text(
                        'Select a credit bureau',
                        style: TextStyle(
                          fontSize: 13.3.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    isExpanded: true,
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    items: _bureaus.map((bureau) {
                      return DropdownMenuItem<String>(
                        
                        value: bureau['name'],
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              bureau['name']!,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2.h),
                           
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBureau = value;
                      });
                    },
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Text(
                    'Upload PDF Documents',
                    style: TextStyle(
                      fontSize: 13.3.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Spacer(),
                  if (files.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          files.clear();
                          _selectedFiles.clear();
                        });
                        Get.snackbar(
                          "Success",
                          "All files cleared",
                          snackPosition: SnackPosition.TOP,
                        );
                      },
                      child: Text(
                        'Clear All',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: _pickFiles,
                child: Container(
                  height: 150.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: files.isNotEmpty ? Colors.green : AppColors.neutralText,
                      width: files.isNotEmpty ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    color: files.isNotEmpty ? Colors.green.withOpacity(0.05) : null,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          files.isNotEmpty ? Icons.add_circle : Icons.upload_file,
                          size: 50.w,
                          color: files.isNotEmpty ? Colors.green : Colors.grey,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          files.isEmpty 
                            ? 'Click to Upload PDF Files'
                            : '${files.length} file(s) selected\nClick to add more',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: files.isNotEmpty ? Colors.green[700] : null,
                            fontWeight: files.isNotEmpty ? FontWeight.w500 : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              if (files.isNotEmpty) ...[
                Row(
                  children: [
                    Text(
                      'Selected Files (${files.length})',
                      style: TextStyle(
                        fontSize: 13.3.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        String debugInfo = 'Files Debug Info:\n';
                        for (int i = 0; i < files.length; i++) {
                          final file = files[i];
                          debugInfo += '${i + 1}. ${file.file.name} (${file.file.size} bytes)\n';
                          debugInfo += '   Path: ${file.file.path ?? 'null'}\n';
                        }
                        debugInfo += '\n_selectedFiles length: ${_selectedFiles.length}';
                        
                        print(debugInfo);
                        
                        Get.dialog(
                          AlertDialog(
                            title: const Text('Debug Info'),
                            content: SingleChildScrollView(
                              child: Text(debugInfo),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Text(
                        'Debug',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Container(
                  width: 1.sw,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: files.length,
                    itemBuilder: (context, index) {
                      final file = files[index];
                      final fileSizeInBytes = file.file.size;
                      final fileSizeInMB = (fileSizeInBytes / (1024 * 1024)).toStringAsFixed(2);
                      
                      return Container(
                        decoration: BoxDecoration(
                          border: index > 0 ? Border(top: BorderSide(color: Colors.grey.shade200)) : null,
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                          title: Text(
                            file.file.name,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            'PDF Document • ${fileSizeInMB} MB',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                files.removeAt(index);
                                _selectedFiles.removeAt(index);
                              });
                              Get.snackbar(
                                "File Removed",
                                "Removed ${file.file.name}",
                                snackPosition: SnackPosition.TOP,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              SizedBox(height: 16.h),
              SizedBox(
                width: 1.sw,
                height: 45.h,
                child: ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: !_isLoading
                        ? WidgetStateProperty.all(
                            AppColors.primaryButtonColor)
                        : WidgetStateProperty.all(Colors.grey.shade100),
                  ),
                  onPressed: _sendDisputeLetter,
                  child: _isLoading
                      ? CustomLoadingIndicator(
                          size: 25.w,
                        )
                      : Text(
                          'Send Dispute',
                          style:
                              TextStyle(color: Colors.white, fontSize: 16.sp),
                        ),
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
  final PlatformFile file;
  double progress = 0;

  UploadFile({required this.file});
}
