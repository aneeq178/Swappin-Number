import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:convert';
import 'package:swappin_numbers/dean_office/model/dispute_model.dart';
import 'package:swappin_numbers/dean_office/model/post_grid_model.dart';

class DisputeController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  // Observable list of user's disputes
  var userDisputes = <DisputeModel>[].obs;
  
  // Loading state
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserDisputes();
  }

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Stream of all disputes for admin
  Stream<List<DisputeModel>> getAllDisputesStream() {
    return _firestore
        .collection('disputes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => DisputeModel.fromMap(doc.data())).toList());
  }

  // Stream of user's disputes
  Stream<List<DisputeModel>> getUserDisputesStream() {
    if (currentUserId == null) return Stream.value([]);
    
    return _firestore
        .collection('disputes')
        .where('userId', isEqualTo: currentUserId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => DisputeModel.fromMap(doc.data())).toList());
  }

  // Fetch user's disputes
  Future<void> fetchUserDisputes() async {
    if (currentUserId == null) return;
    
    try {
      isLoading.value = true;
      
      log('Fetching disputes for user: $currentUserId');
      
      final snapshot = await _firestore
          .collection('disputes')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('createdAt', descending: true)
          .get();
      
      log('Found ${snapshot.docs.length} disputes');
      
      final disputes = snapshot.docs
          .map((doc) => DisputeModel.fromMap(doc.data()))
          .toList();
      
      userDisputes.value = disputes;
      
      log('Updated userDisputes with ${userDisputes.length} items');
    } catch (e) {
      log('Error fetching user disputes: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Create a new dispute
  Future<bool> createDispute(String title, String description, String letterContent, {
    List<File>? uploadedPdfFiles,
    String? bureauAddress,
  }) async {
    if (currentUserId == null) return false;
    
    try {
      isLoading.value = true;
      
      // Get user info
      final userDoc = await _firestore.collection('users').doc(currentUserId).get();
      final userData = userDoc.data() as Map<String, dynamic>? ?? {};
      
      List<String> pdfUrls = [];
      
      // Use uploaded PDF files if provided, otherwise generate one
      if (uploadedPdfFiles != null && uploadedPdfFiles.isNotEmpty) {
        // Upload provided PDF files to Firebase Storage
        for (int i = 0; i < uploadedPdfFiles.length; i++) {
          final pdfFile = uploadedPdfFiles[i];
          final pdfFilename = 'disputes/${currentUserId}_${DateTime.now().millisecondsSinceEpoch}_$i.pdf';
          final storageRef = _storage.ref().child(pdfFilename);
          final uploadTask = storageRef.putFile(pdfFile);
          final snapshot = await uploadTask;
          final pdfUrl = await snapshot.ref.getDownloadURL();
          pdfUrls.add(pdfUrl);
        }
      } else {
        // Generate PDF file as fallback
        final pdfFile = await _generatePdf(letterContent);
        
        // Upload generated PDF to Firebase Storage
        final pdfFilename = 'disputes/${currentUserId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final storageRef = _storage.ref().child(pdfFilename);
        final uploadTask = storageRef.putFile(pdfFile);
        final snapshot = await uploadTask;
        final pdfUrl = await snapshot.ref.getDownloadURL();
        pdfUrls.add(pdfUrl);
      }

      // Create new dispute document
      final disputeId = _firestore.collection('disputes').doc().id;
      final dispute = DisputeModel(
        id: disputeId,
        userId: currentUserId!,
        userName: userData['name'] ?? 'Unknown User',
        userAvatar: userData['userAvatar'] ?? 'https://via.placeholder.com/150',
        title: title,
        description: description,
        letterContent: letterContent,
        createdAt: Timestamp.now(),
        pdfUrls: pdfUrls,
        bureauAddress: bureauAddress,
      );
      
      // Save to Firestore
      await _firestore.collection('disputes').doc(disputeId).set(dispute.toMap());
      
      // Refresh user disputes
      await fetchUserDisputes();
      
      return true;
    } catch (e) {
      log('Error creating dispute: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Generate PDF from content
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
    final filePath = '${output.path}/dispute_letter_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  // Admin approve dispute
  Future<bool> approveDispute(String disputeId, String adminComment) async {
    try {
      isLoading.value = true;
      
      // Get dispute details
      final disputeDoc = await _firestore.collection('disputes').doc(disputeId).get();
      final dispute = DisputeModel.fromMap(disputeDoc.data() ?? {});
      
      // Send to PostGrid API
      final postGridResult = await _sendToPostGrid(dispute);
      if (!postGridResult.success) {
        return false;
      }

      // Update dispute status
      await _firestore.collection('disputes').doc(disputeId).update({
        'status': DisputeStatus.approved.toString().split('.').last,
        'adminComment': adminComment,
        'reviewedAt': Timestamp.now(),
        'reviewedBy': currentUserId,
        'postGridResponse': postGridResult.response,
        'letterId': postGridResult.letterId,
      });
      
      return true;
    } catch (e) {
      log('Error approving dispute: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Admin reject dispute
  Future<bool> rejectDispute(String disputeId, String adminComment) async {
    try {
      isLoading.value = true;
      
      // Update dispute status
      await _firestore.collection('disputes').doc(disputeId).update({
        'status': DisputeStatus.rejected.toString().split('.').last,
        'adminComment': adminComment,
        'reviewedAt': Timestamp.now(),
        'reviewedBy': currentUserId,
      });
      
      return true;
    } catch (e) {
      log('Error rejecting dispute: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Send dispute to PostGrid API
  Future<PostGridResult> _sendToPostGrid(DisputeModel dispute) async {
    log('Sending dispute to PostGrid: ${dispute.pdfUrls.join(', ')}');
    try {
      // PostGrid API endpoint and headers
      final url = Uri.parse('https://api.postgrid.com/print-mail/v1/letters');
      final headers = {
        'x-api-key': 'test_sk_nJeyXTtoYFq6dcfTCk3zxT',
        'Content-Type': 'multipart/form-data'
      };

      // Create request
      final request = http.MultipartRequest('POST', url);
      request.headers.addAll(headers);

      // Add required fields
      request.fields['metadata[test]'] = 'test';
      
      // Default recipient if bureau address not specified
      String defaultRecipient = "contact_wrgRQUZnoB9hFBAnzZvCzU";
      
      // If a bureau address is specified, create a new contact for it
      if (dispute.bureauAddress != null && dispute.bureauAddress!.isNotEmpty) {
        try {
          // Parse the bureau address
          final addressLines = dispute.bureauAddress!.split('\n');
          if (addressLines.length >= 3) {
            final contactUrl = Uri.parse('https://api.postgrid.com/print-mail/v1/contacts');
            
            // Extract address components
            final name = addressLines[0].trim();
            
            // Parse P.O. Box line for street address
            final poBoxLine = addressLines[1].trim();
            
            // Parse city, state, zip from the third line
            final cityStateZipLine = addressLines[2].trim();
            final cityStateZipParts = cityStateZipLine.split(', ');
            
            String city = '';
            String state = '';
            String zip = '';
            
            if (cityStateZipParts.length >= 2) {
              city = cityStateZipParts[0].trim();
              final stateZipParts = cityStateZipParts[1].trim().split(' ');
              
              if (stateZipParts.length >= 2) {
                state = stateZipParts[0].trim();
                zip = stateZipParts[1].trim();
              }
            }
            
            // Create contact payload
            final contactPayload = {
              'firstName': name,
              'line1': poBoxLine,
              'city': city,
              'provinceOrState': state,
              'postalOrZip': zip,
              'countryCode': 'US',
            };
            
            // Send request to create contact
            final contactResponse = await http.post(
              contactUrl,
              headers: {
                'x-api-key': 'test_sk_nJeyXTtoYFq6dcfTCk3zxT',
                'Content-Type': 'application/json',
              },
              body: jsonEncode(contactPayload),
            );
            
            if (contactResponse.statusCode == 200 || contactResponse.statusCode == 201) {
              final contactData = jsonDecode(contactResponse.body);
              final contactId = contactData['id'];
              
              if (contactId != null) {
                // Use the newly created contact ID
                request.fields['to'] = contactId;
              } else {
                // Fallback to default recipient
                request.fields['to'] = defaultRecipient;
              }
            } else {
              log('Failed to create contact. Using default recipient.');
              request.fields['to'] = defaultRecipient;
            }
          } else {
            log('Invalid bureau address format. Using default recipient.');
            request.fields['to'] = defaultRecipient;
          }
        } catch (e) {
          log('Error creating contact from bureau address: $e');
          request.fields['to'] = defaultRecipient;
        }
      } else {
        // No bureau address specified, use default recipient
        request.fields['to'] = defaultRecipient;
      }
      
      request.fields['from'] = 'contact_4sT9zpLTbmTA5Et5xAsbDc';

      // Generate a standardized PDF with exact 8.5x11 dimensions regardless of input
      File standardizedPdf;
      
      if (dispute.pdfUrls.isEmpty) {
        // Create PDF from letter content
        standardizedPdf = await _generateStandardizedPdf(
          content: dispute.letterContent,
          title: dispute.title,
          description: dispute.description,
        );
      } else {
        // Use the first PDF from the list (PostGrid typically handles one PDF per letter)
        final firstPdfUrl = dispute.pdfUrls.first;
        final http.Response response = await http.get(Uri.parse(firstPdfUrl));
        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/temp_dispute_${dispute.id}.pdf');
        await tempFile.writeAsBytes(response.bodyBytes);
        
        // Create a new standardized PDF using the content/title
        standardizedPdf = await _generateStandardizedPdf(
          content: dispute.letterContent,
          title: dispute.title,
          description: dispute.description,
        );
      }
      
      // Add the standardized PDF to the request
      request.files.add(await http.MultipartFile.fromPath('pdf', standardizedPdf.path));

      // Send request
      final response = await request.send();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = await response.stream.bytesToString();
        final json = jsonDecode(responseData);
        final postGridResponse = PostGridResponse.fromJson(json);
        
        return PostGridResult(
          success: true, 
          response: responseData,
          status: postGridResponse.status,
          letterId: postGridResponse.id
        );
      } else {
        final responseBody = await response.stream.bytesToString();
        log('Failed with status code: ${response.statusCode}');
        log('Response body: $responseBody');
        
        return PostGridResult(
          success: false,
          response: responseBody,
          error: 'Failed to send dispute. Status code: ${response.statusCode}',
          letterId: null
        );
      }
    } catch (e) {
      log('Error sending to PostGrid: $e');
      return PostGridResult(
        success: false,
        error: e.toString(),
        letterId: null
      );
    }
  }
  
  // Create a PDF that is exactly 8.5x11 inches (US Letter)
  Future<File> _generateStandardizedPdf({required String content, required String title, required String description}) async {
    final pdf = pw.Document();

    // Create a PDF with the exact size of 8.5x11 inches
    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.letter, // Standard US Letter size (exactly 8.5x11 inches)
      margin: const pw.EdgeInsets.all(72.0), // 1-inch margin (72 points)
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'DISPUTE LETTER',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Date: ${DateTime.now().toString().substring(0, 10)}',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 24),
            pw.Text(
              'Dear Credit Bureau,',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'RE: $title',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              description,
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 36),
            pw.Text(
              'Please investigate this matter and correct the error in my credit report.',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 24),
            pw.Text(
              'Sincerely,',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 36),
            pw.Text(
              'John Doe',
              style: const pw.TextStyle(fontSize: 12),
            ),
          ],
        );
      },
    ));

    // Save the PDF to a file
    final output = await getTemporaryDirectory();
    final filePath = '${output.path}/standardized_dispute_letter_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  // Add this method to check letter status by ID
  Future<PostGridResult> getLetterStatus(String letterId) async {
    try {
      // PostGrid API endpoint and headers
      final url = Uri.parse('https://api.postgrid.com/print-mail/v1/letters/$letterId');
      final headers = {
        'x-api-key': 'test_sk_nJeyXTtoYFq6dcfTCk3zxT',
      };

      // Send GET request
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final responseData = response.body;
        final json = jsonDecode(responseData);
        final postGridResponse = PostGridResponse.fromJson(json);
        
        return PostGridResult(
          success: true, 
          response: responseData,
          status: postGridResponse.status,
          letterId: postGridResponse.id
        );
      } else {
        log('Failed to get letter status. Status code: ${response.statusCode}');
        log('Response body: ${response.body}');
        
        return PostGridResult(
          success: false,
          response: response.body,
          error: 'Failed to get letter status. Status code: ${response.statusCode}',
          letterId: null
        );
      }
    } catch (e) {
      log('Error getting letter status: $e');
      return PostGridResult(
        success: false,
        error: e.toString(),
        letterId: null
      );
    }
  }
}

class PostGridResult {
  final bool success;
  final String? response;
  final String? status;
  final String? error;
  final String? letterId;
  
  PostGridResult({
    required this.success,
    this.response,
    this.status,
    this.error,
    this.letterId,
  });
} 