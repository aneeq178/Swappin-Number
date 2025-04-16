import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';

import '../model/post_grid_model.dart';

class DisputeLetterScreen extends StatefulWidget {
  const DisputeLetterScreen({super.key});

  @override
  _DisputeLetterScreenState createState() => _DisputeLetterScreenState();
}

class _DisputeLetterScreenState extends State<DisputeLetterScreen> {
  File? _selectedFile;
  bool _isLoading = false;
  String? _responseMessage;
  final String? _disputeText =
      "Dear Credit Bureau,\n\nThis is a dispute letter regarding my credit report.\n\nSincerely,\nJohn Doe";

  Future<void> _pickFile() async {
    final result = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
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

  Future<void> _sendDisputeLetter(String recipientId) async {
    if (_selectedFile == null) {
      setState(() {
        _responseMessage = 'Please select a PDF file or generate one.';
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
        _responseMessage =
            'Dispute sent successfully. Status: ${postGridResponse.status}';
      });
    } else {
      final responseBody = await response.stream.bytesToString();
      log('Failed with status code: ${response.statusCode}');
      log('Response body: $responseBody');
      setState(() {
        _isLoading = false;
        _responseMessage =
            'Failed to send dispute. Status code: ${response.statusCode}. Details: $responseBody';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Replace this with the actual recipient ID you want to send to
    const recipientId = 'contact_dk6G7aFruyzTfAMzDstUBp';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Dispute Letter'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _pickFile,
              child: const Text('Select PDF File (optional)'),
            ),
            if (_selectedFile != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text('Selected file: ${_selectedFile!.path}'),
              ),
            ElevatedButton(
              onPressed:
                  _isLoading ? null : () => _sendDisputeLetter(recipientId),
              child: _isLoading
                  ? CustomLoadingIndicator(size: 25.w)
                  : const Text('Send to Credit Bureau'),
            ),
            if (_responseMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Text(_responseMessage!),
              ),
          ],
        ),
      ),
    );
  }
}
