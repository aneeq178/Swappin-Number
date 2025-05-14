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
  File? _selectedFile;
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
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        files.clear(); // Only keep one file at a time for simplicity
        files.add(UploadFile(file: result.files.first));
        _selectedFile = File(result.files.first.path!);
      });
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

    if (_selectedFile == null) {
      Get.snackbar(
        "Error", 
        "Please upload a PDF document for your dispute.",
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
      
      // Use DisputeController to create a new dispute with the uploaded PDF
      final disputeController = Get.put(DisputeController());
      final success = await disputeController.createDispute(
        _titleController.text,
        _descriptionController.text,
        letterContent,
        uploadedPdfFile: _selectedFile,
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
          _selectedFile = null;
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
              GestureDetector(
                onTap: _pickFiles,
                child: Container(
                  height: 150.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.neutralText),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.upload_file, size: 50.w, color: Colors.grey),
                        SizedBox(height: 8.h),
                        const Text('Click to Upload', textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                width: 1.sw,
                height: 0.07.sh,
                child: ListView.builder(
                  itemCount: files.length,
                  itemBuilder: (context, index) {
                    final file = files[index];
                    return ListTile(
                      leading: file.file.extension == 'png'
                          ? const Icon(Icons.image, color: Colors.blue)
                          : const Icon(Icons.insert_drive_file, color: Colors.blue),
                      title: Text(file.file.name),
                    );
                  },
                ),
              ),
              SizedBox(height: 16.h),
              // Row(
              //   children: [
              //     Checkbox(
              //       value: true,
              //       onChanged: (value) {},
              //       activeColor: AppColors.primaryButtonColor,
              //     ),
              //     GestureDetector(
              //       onTap: () {
              //         // handle T&C and Policy tap
              //       },
              //       child: SizedBox(
              //         width: 0.7.sw,
              //         child: const Text(
              //           'I agree with the Terms & Conditions and Policy',
              //           style: TextStyle(decoration: TextDecoration.underline),
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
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
