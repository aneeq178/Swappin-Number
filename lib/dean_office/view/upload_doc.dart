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
import '../../constants/colors.dart';
import '../model/post_grid_model.dart';
import 'package:get/get_connect/http/src/multipart/form_data.dart'
    as get_form_data; // Alias GetX FormData imports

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

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
    );

    if (result != null) {
      for (var file in result.files) {
        setState(() {
          files.add(UploadFile(file: file));
        });
        _uploadFile(file);
      }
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
    if (_disputeText == null || _disputeText!.isEmpty) {
      setState(() {
        _responseMessage = 'Please enter dispute title and description.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _responseMessage = null;
    });

    final url = Uri.parse('https://api.postgrid.com/print-mail/v1/letters');
    final headers = {
      'x-api-key': 'test_sk_nJeyXTtoYFq6dcfTCk3zxT',
      'Content-Type': 'multipart/form-data'
    };

    final request = http.MultipartRequest('POST', url);
    request.headers.addAll(headers);

    request.fields['metadata[test]'] = 'test';
    request.fields['to'] = "contact_wrgRQUZnoB9hFBAnzZvCzU";
    request.fields['from'] = 'contact_4sT9zpLTbmTA5Et5xAsbDc';

    // Add the generated PDF file
    final generatedFile = await _generatePdf(_disputeText!);
    request.files
        .add(await http.MultipartFile.fromPath('pdf', generatedFile.path));

    final response = await request.send();

    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseData = await response.stream.bytesToString();
      final json = jsonDecode(responseData);
      final postGridResponse = PostGridResponse.fromJson(json);

      setState(() {
        _isLoading = false;

        Get.snackbar("Success",
            "Dispute sent successfully. Status: ${postGridResponse.status}");
      });
    } else {
      final responseBody = await response.stream.bytesToString();
      log('Failed with status code: ${response.statusCode}');
      log('Response body: $responseBody');
      setState(() {
        _isLoading = false;

        Get.snackbar("Success",
            "Failed to send dispute. Status code: ${response.statusCode}");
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
              Row(
                children: [
                  Checkbox(
                    value: true,
                    onChanged: (value) {},
                    activeColor: AppColors.primaryButtonColor,
                  ),
                  GestureDetector(
                    onTap: () {
                      // handle T&C and Policy tap
                    },
                    child: SizedBox(
                      width: 0.7.sw,
                      child: const Text(
                        'I agree with the Terms & Conditions and Policy',
                        style: TextStyle(decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
                ],
              ),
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
