import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:swappin_numbers/common/app_data.dart';

class OCRController {
  final picker = ImagePicker();
  List<String> rawTextList = [];

  Future<String> performOCR(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    String _recognizedText = "";

    final textRecognizer = GoogleMlKit.vision.textRecognizer();
    final recognizedText = await textRecognizer.processImage(inputImage);
    textRecognizer.close();

    List<List<String>> tableData = organizeTextInRows(recognizedText.blocks);

    _recognizedText = tableData.map((row) => row.join(" | ")).join("\n");

    String rawText = _recognizedText;

    rawTextList.add(rawText);
    print('======================================');
    print(_recognizedText);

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

  Future<void> pickAndProcessPdf() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.isNotEmpty) {
      // Get the selected PDF file
      File pdfFile = File(result.files.single.path!);
      await processPdf(pdfFile.path);

      AppData.shared.rawTextList = rawTextList;

      AppData.shared.saveExtractedText();
    }
  }

  // Function to process the PDF
  Future<void> processPdf(String filePath) async {
    final pdfDocument = await PdfDocument.openFile(filePath);
    final pageCount = pdfDocument.pagesCount;
    String allExtractedText = "";

    // Process each page in the PDF

    print('PAGE COUNT IS ${pageCount}');
    for (int i = 1; i < pageCount; i++) {
      final page = await pdfDocument.getPage(i);

      // Render the page as raw bytes (Uint8List)
      final pdfPageImage = await page.render(
        width: page.width,
        height: page.height,
        format: PdfPageImageFormat.png,
      );

      // Save the raw image bytes to a file
      final imageFile = await saveImageToFile(pdfPageImage!.bytes, i);

      // Extract text from the saved image file using OCR

      if (i == 1) {
        await performOCR2(imageFile);
      } else {
        String extractedText = await performOCR(imageFile);
        allExtractedText += "Page 1:\n$extractedText\n\n";

        print(allExtractedText);
      }
      String extractedText = await performOCR(imageFile);
      allExtractedText += "Page 1:\n$extractedText\n\n";

      await page.close();
    }

    // Update the UI with the extracted text

    _extractedText = allExtractedText;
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

    _recognizedTextVariables =
        tableData.map((row) => row.join(" | ")).join("\n");

    _extractData(_recognizedTextVariables);

    // Display organized data as a string for debugging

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
