import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class BookPdfViewer extends StatelessWidget {
  final String pdfUrl;

  const BookPdfViewer({required this.pdfUrl, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final PdfViewerController pdfViewerController = PdfViewerController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Viewer'),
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
