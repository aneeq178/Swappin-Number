import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class BookPdfViewer extends StatelessWidget {
  final String pdfUrl;
  final String bookName;

  const BookPdfViewer({required this.pdfUrl, required this.bookName, super.key});

  @override
  Widget build(BuildContext context) {
    final PdfViewerController pdfViewerController = PdfViewerController();

    return Scaffold(
      appBar: AppBar(
        title: Text(bookName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SfPdfViewer.network(
        pdfUrl,
        controller: pdfViewerController,
      ),
    );
  }
}
