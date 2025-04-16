import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/colors.dart';

class UploadProfileDocs extends StatefulWidget {
  const UploadProfileDocs({super.key});

  @override
  State<UploadProfileDocs> createState() => _UploadProfileDocsState();
}

class _UploadProfileDocsState extends State<UploadProfileDocs> {

  List<UploadFile> files = [];
  bool isUploading = false;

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
    final dio = Dio();

    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(file.path!, filename: file.name),
    });

    try {
      await dio.post(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickFiles,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child:  Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.upload_file, size: 50.w, color: Colors.grey),
                      SizedBox(height: 8.h),
                      const Text(
                          'Click to Upload\nPdf, Doc or PowerPoint File (max 2GB)',
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: 1.sw,
              height: 0.25.sh,
              child: ListView.builder(
                itemCount: files.length,
                itemBuilder: (context, index) {
                  final file = files[index];
                  return ListTile(
                    leading: file.file.extension == 'png'
                        ? const Icon(Icons.image, color: Colors.blue)
                        : const Icon(Icons.insert_drive_file, color: Colors.blue),
                    title: Text(file.file.name),
                    subtitle: LinearProgressIndicator(
                      value: file.progress,
                      backgroundColor: Colors.grey[200],
                    ),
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
              width: double.infinity,
              height: 44.h,
              child: ElevatedButton(
                onPressed: () {
                  //      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) {
        
                  //   return AnalyticsScreen();
                  // },));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButtonColor,
                  // padding: EdgeInsets.symmetric(vertical: 1.0.r),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0.r),
                  ),
                ),
                child: Text(
                  "Send",
                  style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class UploadFile {
  final PlatformFile file;
  double progress;

  UploadFile({required this.file, this.progress = 0.2});
}
