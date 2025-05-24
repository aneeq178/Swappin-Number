import 'dart:io';
import 'dart:typed_data';
import 'dart:async';
import 'dart:developer';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/ai_buddy/controller/chat_controller.dart';

class OCRController extends GetxController {
  final picker = ImagePicker();
  List<String> rawTextList = [];
  Rxn<bool> isLoading = Rxn<bool>(false);
  // Add tracking of active processing
  bool _isCurrentlyProcessing = false;
  
  // Check if currently processing
  bool get isCurrentlyProcessing => _isCurrentlyProcessing;

  Future<String> performOCR(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    String recognizedText0 = "";

    final textRecognizer = GoogleMlKit.vision.textRecognizer();
    final recognizedText = await textRecognizer.processImage(inputImage);
    textRecognizer.close();

    List<List<String>> tableData = organizeTextInRows(recognizedText.blocks);

    recognizedText0 = tableData.map((row) => row.join(" | ")).join("\n");

    String rawText = recognizedText0;

    rawTextList.add(rawText);
    print('======================================');
    print(recognizedText0);

    return rawText;
  }

  List<List<String>> organizeTextInRows(List<TextBlock> blocks) {
    List<List<String>> rows = [];

    // Sort blocks by the top position to get rows
    blocks.sort((a, b) => a.boundingBox.top.compareTo(b.boundingBox.top));

    double rowThreshold = 20.0;
    List<TextBlock> currentRow = [];
    double lastTop = blocks.first.boundingBox.top;

    for (var block in blocks) {
      if ((block.boundingBox.top - lastTop).abs() > rowThreshold) {
        currentRow
            .sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
        rows.add(currentRow.map((b) => b.text).toList());
        currentRow = [];
      }

      currentRow.add(block);
      lastTop = block.boundingBox.top;
    }

    // Add the last row if it exists
    if (currentRow.isNotEmpty) {
      currentRow
          .sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
      rows.add(currentRow.map((b) => b.text).toList());
    }

    return rows;
  }

  Future<bool> pickAndProcessPdf() async {
    try {
      // Set processing flag
      _isCurrentlyProcessing = true;
      
      // Clear previous results
      rawTextList = [];
      transunionScore = null;
      experianScore = null;
      equifaxScore = null;
      
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.isNotEmpty) {
        // Get the selected PDF file
        File pdfFile = File(result.files.single.path!);
        
        // Check if file is valid and exists
        if (!await pdfFile.exists()) {
          print('Selected PDF file does not exist');
          _isCurrentlyProcessing = false;
          return false;
        }
        
        // Process the PDF with timeout for safety
        bool processed = false;
        try {
          processed = await _processWithTimeout(pdfFile.path);
        } catch (e) {
          print('PDF processing timed out or was interrupted: $e');
          _isCurrentlyProcessing = false;
          return false;
        }
        
        // Only proceed if processing was successful
        if (!processed) {
          _isCurrentlyProcessing = false;
          return false;
        }

        // Save extracted text and update app data
        AppData.shared.rawTextList = rawTextList;
        await AppData.shared.saveExtractedText();

        // Set a date stamp to indicate successful processing
        await AppData.saveCurrentDate();
        
        // Reset processing flag
        _isCurrentlyProcessing = false;
        
        // Return success if we have data
        return rawTextList.isNotEmpty;
      } else {
        // User canceled the picker
        print('File picking canceled by user');
        _isCurrentlyProcessing = false;
        return false;
      }
    } catch (e) {
      print('Error in pickAndProcessPdf: $e');
      _isCurrentlyProcessing = false;
      return false;
    }
  }
  
  // Process with timeout protection
  Future<bool> _processWithTimeout(String filePath) async {
    try {
      // Create a timeout of 60 seconds for the PDF processing
      return await processPdf(filePath).timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          print('PDF processing timed out');
          return false;
        },
      );
    } catch (e) {
      print('Error in _processWithTimeout: $e');
      return false;
    }
  }

  // Function to process the PDF
  Future<bool> processPdf(String filePath) async {
    try {
      final pdfDocument = await PdfDocument.openFile(filePath);
      final pageCount = pdfDocument.pagesCount;
      String allExtractedText = "";

      print('PDF PAGE COUNT IS $pageCount');
      
      // Handle case where PDF has no pages or only one page
      if (pageCount <= 1) {
        print('PDF has only one page or is empty');
        if (pageCount == 1) {
          final page = await pdfDocument.getPage(1);
          
          // Render the page as raw bytes
          final pdfPageImage = await page.render(
            width: page.width,
            height: page.height,
            format: PdfPageImageFormat.png,
          );
          
          if (pdfPageImage != null) {
            final imageFile = await saveImageToFile(pdfPageImage.bytes, 1);
            await performOCR2(imageFile);
            String extractedText = await performOCR(imageFile);
            rawTextList.add(extractedText);
            allExtractedText = extractedText;
          }
          
          await page.close();
        }
      } else {
        // Process each page in the PDF
        for (int i = 1; i <= pageCount && i <= 10; i++) { // Limit to 10 pages for safety
          try {
            final page = await pdfDocument.getPage(i);

            // Render the page as raw bytes
            final pdfPageImage = await page.render(
              width: page.width,
              height: page.height,
              format: PdfPageImageFormat.png,
            );

            if (pdfPageImage != null) {
              // Save the raw image bytes to a file
              final imageFile = await saveImageToFile(pdfPageImage.bytes, i);

              // Extract text from the saved image file using OCR
              if (i == 1) {
                await performOCR2(imageFile);
              }
              
              String extractedText = await performOCR(imageFile);
              allExtractedText += "Page $i:\n$extractedText\n\n";
            }

            await page.close();
          } catch (e) {
            print('Error processing page $i: $e');
          }
        }
      }

      // Update the UI with the extracted text
      _extractedText = allExtractedText;
      
      // Ensure we have at least one text entry
      if (rawTextList.isEmpty && allExtractedText.isNotEmpty) {
        rawTextList.add(allExtractedText);
      }
      
      print('Extracted text available: ${rawTextList.isNotEmpty}');
      return true; // Successful processing
      
    } catch (e) {
      print('Error in processPdf: $e');
      return false; // Processing failed
    } finally {
      // Clean up even if an exception occurs
      try {
        // Any cleanup needed
      } catch (e) {
        print('Error during PDF processing cleanup: $e');
      }
    }
  }

  String _recognizedTextVariables = "";

  Future<void> performOCR2(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = GoogleMlKit.vision.textRecognizer();
    final recognizedText = await textRecognizer.processImage(inputImage);
    textRecognizer.close();

    // Organize text into rows and columns
    List<List<String>> tableData = organizeTextInRows(recognizedText.blocks);

    // Convert the tableData to a string to display
    _recognizedTextVariables = tableData.map((row) => row.join(" | ")).join("\n");

    _extractData(_recognizedTextVariables);

    // If no scores were found through OCR, try using GPT
    if (transunionScore == null && experianScore == null && equifaxScore == null) {
      try {
        final chatController = Get.find<ChatController>();
        final gptResponse = await chatController.analyzeCreditReport(_recognizedTextVariables);
        
        // Extract scores from GPT response
        for (var issue in gptResponse) {
          if (issue['creditor']?.toLowerCase().contains('transunion') == true) {
            transunionScore = issue['accountNumber'];
          } else if (issue['creditor']?.toLowerCase().contains('experian') == true) {
            experianScore = issue['accountNumber'];
          } else if (issue['creditor']?.toLowerCase().contains('equifax') == true) {
            equifaxScore = issue['accountNumber'];
          }
        }
      } catch (e) {
        log('Error getting scores from GPT: $e');
      }
    }

    _recognizedTextVariables = '''
Transunion Score: $transunionScore
Experian Score: $experianScore
Equifax Score: $equifaxScore
Name: $name
Date of Birth: $dateOfBirth
Current Address: $currentAddress
Previous Address: $previousAddress
Employer: $employer
      ''';

    AppData.shared.transunionScore = transunionScore;
    AppData.shared.experianScore = experianScore;
    AppData.shared.equifaxScore = equifaxScore;

    await AppData.shared.saveScores();
  }

  String _extractedText = '';

  Future<File> saveImageToFile(Uint8List imageBytes, int pageNumber) async {
    final directory = await getTemporaryDirectory();
    final imagePath = '${directory.path}/page_$pageNumber.png';
    final file = File(imagePath);
    await file.writeAsBytes(imageBytes);
    return file;
  }

  void _extractData(String text) {
    // Split text into lines for line-by-line processing
    List<String> lines = text.split('\n');

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i].trim();

      // Detect Transunion, Experian, and Equifax scores
      if (line.startsWith("Transunion") && transunionScore == null) {
        // Split the same line to get scores directly
        List<String> scores = line.split('|');

        if (scores.length >= 3) {
          transunionScore = scores[1]
              .replaceAll("Transunion", "")
              .trim(); // Clean up the string
          experianScore = scores[3].trim();
          equifaxScore = scores.last;
        }
      }

      if (line.contains("Known As")) {
        if (i + 1 < lines.length) {
          String nameLine = lines[i].trim();
          int startIndex = nameLine.indexOf("Known As") + "Known As".length + 4;
          if (startIndex < nameLine.length) {
            name = nameLine.substring(startIndex).trim();
          }
        }
      }

      // Detect Date of Birth (three characters after "Evans")
      if (line.contains("133 EVANS")) {
        print('YES CONTAINS======');
        int dobIndex = line.indexOf("133 EVANS") + "133 EVANS".length + 3;
        if (dobIndex < line.length) {
          dateOfBirth = line.substring(dobIndex).split('|').first.trim();
        }
      }

      // Detect Current Address (two characters after "Date of Birth |")
      if (line.contains("Date of Birth") && line.contains("Current Address")) {
        int addressIndex =
            line.indexOf("Date of Birth") + "Date of Birth".length + 2;
        if (addressIndex < line.length) {
          currentAddress = line.substring(addressIndex).trim();
        }
      }
      // Detect Previous Address
      if (line.startsWith("Previous Address")) {
        previousAddress = _extractNextValue(lines, i);
      }

      // Detect Employer
      if (line.startsWith("Employer")) {
        employer = _extractNextValue(lines, i);
      }
    }
  }

  // Helper function to find the next non-empty line after a header
  String? _extractNextValue(List<String> lines, int startIndex) {
    for (int i = startIndex + 1; i < lines.length; i++) {
      String value = lines[i].trim();
      if (value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }

  String? transunionScore;
  String? experianScore;
  String? equifaxScore;
  String? name;
  String? dateOfBirth;
  String? currentAddress;
  String? previousAddress;
  String? employer;

  List<List<String>> organizeTextInRows2(List<TextBlock> blocks) {
    List<List<String>> rows = [];

    // Sort blocks by the top position to get rows
    blocks.sort((a, b) => a.boundingBox.top.compareTo(b.boundingBox.top));

    double rowThreshold = 20.0;
    List<TextBlock> currentRow = [];
    double lastTop = blocks.first.boundingBox.top;

    for (var block in blocks) {
      if ((block.boundingBox.top - lastTop).abs() > rowThreshold) {
        currentRow
            .sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
        rows.add(currentRow.map((b) => b.text).toList());
        currentRow = [];
      }

      currentRow.add(block);
      lastTop = block.boundingBox.top;
    }

    // Add the last row if it exists
    if (currentRow.isNotEmpty) {
      currentRow
          .sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
      rows.add(currentRow.map((b) => b.text).toList());
    }

    return rows;
  }
}
