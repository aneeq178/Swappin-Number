import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/dean_office/view/send_dispute.dart';
import 'package:swappin_numbers/dean_office/view/upload_doc.dart';
import '../../ai_buddy/controller/chat_controller.dart';
import '../../auth/controller/api_controller.dart';
import '../../constants/colors.dart';

class CreditDisputeLetterScreen extends StatefulWidget {
  final String letter; // Passed from the previous screen
  final String name;
  final String accountNumber;
  final String natureOfDispute;
  final String address;
  final String zipCode;
  final String date;
  final String emailAddress;
  final String disputeReason;
  final String bankName;
  final String otherReason;
  final String FCRA;
  final String Metro2;
  final String CivilCase;
  final String demand;
  final bool hasAccountData;
  final List<Map<String, dynamic>> accounts;
  final List<Map<String, dynamic>>? selectedIssuesForAPI;
  final Map<String, dynamic>? userData;
  final int round;
  final bool isFinal;
  const CreditDisputeLetterScreen({super.key, 
    required this.letter, // Required as a parameter
    required this.name,
    required this.accountNumber,
    required this.natureOfDispute,
    required this.address,
    required this.zipCode,
    required this.date,
    required this.emailAddress,
    required this.disputeReason,
    required this.bankName,
    required this.otherReason,
    required this.FCRA,
    required this.Metro2,
    required this.CivilCase,
    required this.demand,
    required this.accounts,
    required this.hasAccountData,
    this.selectedIssuesForAPI,
    this.userData,
    required this.round,
    required this.isFinal,
    
  });

  @override
  State<CreditDisputeLetterScreen> createState() =>
      _CreditDisputeLetterScreenState();
}

class _CreditDisputeLetterScreenState extends State<CreditDisputeLetterScreen> {
  TextEditingController _letterController = TextEditingController();
  bool _isLoading = false;
  final chatController = Get.put(ChatController());
  final apiController = Get.put(APIController());

  @override
  void initState() {
    super.initState();
    _letterController.text = widget.letter; // Set the initial letter
  }

  @override
  void dispose() {
    _letterController.dispose();
    super.dispose();
  }

  Future<void> _regenerateLetter() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String? regeneratedLetter;
      
      // Use new API if selectedIssuesForAPI and userData are available
      if (widget.selectedIssuesForAPI != null && widget.userData != null) {
        regeneratedLetter = await apiController.generateDisputeLetter(
          accounts: widget.accounts,
          user: widget.userData!,
          round: widget.round,
          isFinal: widget.isFinal,
        );
        
        if (regeneratedLetter != null) {
          setState(() {
            _letterController.text = regeneratedLetter!;
          });
        } else {
          Get.snackbar("Error", "Failed to regenerate letter");
        }
      } else {
        // Fallback to original method
        final originalLetter = await chatController.sendMessageGPT(
          hasAccountData: widget.hasAccountData,
          name: widget.name,
          accountNumber: widget.accountNumber,
          creditReport: widget.natureOfDispute,
          emailAddress: widget.emailAddress,
          date: DateTime.now().toString(),
          zipCode: widget.zipCode,
          address: widget.address,
          accounts: widget.accounts,
        );
        
        setState(() {
          _letterController.text = originalLetter;
        });
      }
    } catch (error) {
      Get.snackbar("Error", "Failed to regenerate letter: $error");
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
        automaticallyImplyLeading: true,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        title: const Text('Credit Dispute Letter'),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.r),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                width: 0.9.sw,
                child: _isLoading
                    ? Padding(
                        padding: EdgeInsets.all(300.0.r),
                        child: const Center(),
                      )
                    : TextField(
                        controller: _letterController,
                        maxLines: null, // Allows for unlimited lines
                        keyboardType: TextInputType.multiline,
                        textAlign: TextAlign.start,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Your dispute letter will appear here...',
                        ),
                        style: TextStyle(fontSize: 14.sp),
                      ),
              ),
              SizedBox(
                height: 20.h,
              ),
              SizedBox(
                width: 0.4.sw,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        AppColors.primaryButtonColor.withOpacity(0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: _isLoading ? null : _regenerateLetter,
                  child: _isLoading
                      ? const CustomLoadingIndicator(
                          size: 30,
                        )
                      : Row(
                          children: [
                            Icon(
                              Icons.rotate_left_rounded,
                              color: Colors.white,
                              size: 20.r,
                            ),
                            SizedBox(
                              width: 4.w,
                            ),
                            Text(
                              'Regenerate',
                              style: TextStyle(
                                  fontSize: 12.sp, color: Colors.white),
                            ),
                          ],
                        ),
                ),
              ),
              SizedBox(
                height: 20.h,
              ),
              Row(
                children: [
                  Container(
                    width: 0.42.sw,
                    height: 34.h,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryButtonGradient,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors.primaryButtonColor.withOpacity(0),
                      ),
                      onPressed: generatePdf,
                      child: Row(
                        children: [
                          Text(
                            'Download as Pdf',
                            style:
                                TextStyle(fontSize: 12.sp, color: Colors.white),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Icon(
                              Icons.download_for_offline_rounded,
                              color: Colors.white,
                              size: 20.r,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 5.w,
                  ),
                  Container(
                    width: 0.355.sw,
                    height: 34.h,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryButtonGradient,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors.primaryButtonColor.withOpacity(0),
                      ),
                      onPressed: () {
                        Get.to(UploadDocumentScreen());
                      },
                      child: Row(
                        children: [
                          Text(
                            'Send Dispute',
                            style:
                                TextStyle(fontSize: 12.sp, color: Colors.white),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20.r,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // GestureDetector(
                  //   onTap: () {
                  //     Navigator.of(context).push(MaterialPageRoute(
                  //       builder: (context) {
                  //         return UploadDocumentScreen();
                  //       },
                  //     ));
                  //   },
                  //   child: Icon(
                  //     Icons.share_outlined,
                  //     size: 20.r,
                  //   ),
                  // ),
                  SizedBox(
                    width: 10.w,
                  ),
                  Icon(
                    Icons.file_copy_outlined,
                    size: 20.r,
                  ),
                ],
              ),
              SizedBox(
                height: 40.h,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> generatePdf() async {
    final pdf = pw.Document();

    // Explicitly set the size to US Letter (8.5 x 11 inches)
    final pageFormat =
        const PdfPageFormat(612, 792) // 612 x 792 points for 8.5 x 11 inches
            .copyWith(
      marginTop: 36.0, // 0.5 inch margin (36 points)
      marginBottom: 36.0,
      marginLeft: 36.0,
      marginRight: 36.0,
    );

    // Get content from the text controller
    String content = _letterController.text.isNotEmpty
        ? _letterController.text
        : "No content available";

    final font = await PdfGoogleFonts.openSansRegular();
    final lines = content.split('\n');
    const lineHeight = 20.0; // Line height in points
    final linesPerPage =
        ((pageFormat.height - pageFormat.marginTop - pageFormat.marginBottom) /
                lineHeight)
            .floor();
    for (int i = 0; i < lines.length; i += linesPerPage) {
      final pageContent = lines
          .sublist(
            i,
            i + linesPerPage > lines.length ? lines.length : i + linesPerPage,
          )
          .join('\n');
      // Add page with content
      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          build: (pw.Context context) {
            return pw.Padding(
              padding: const pw.EdgeInsets.all(10.0),
              child: pw.Text(
                pageContent,
                style: pw.TextStyle(fontSize: 10, font: font),
              ),
            );
          },
        ),
      );
    }

    // Save the generated PDF to the device
    final outputDirectory = await getTemporaryDirectory();
    final outputPath = '${outputDirectory.path}/generated_dispute_letter.pdf';
    final file = File(outputPath);
    await file.writeAsBytes(await pdf.save());

    // Optionally, show the file path or allow the user to select the generated file
    print('PDF generated and saved to: $outputPath');

    // Optionally, allow printing or display the PDF to the user
    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
