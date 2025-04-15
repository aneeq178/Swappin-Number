import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/colors.dart';
import '../controller/chat_controller.dart';

Color themeColor = AppColors.primaryButtonColor;
Color textColor = Colors.white;

class GPTImageSearchScreen extends StatefulWidget {
  const GPTImageSearchScreen({super.key});

  @override
  State<GPTImageSearchScreen> createState() => _GPTImageSearchScreenState();
}

class _GPTImageSearchScreenState extends State<GPTImageSearchScreen> {
  final ChatController apiService = Get.put(ChatController());
  File? _selectedImage;
  String userMessage = '';
  bool detecting = false;
  List<Map<String, dynamic>> messages = [];
  final TextEditingController _messageController = TextEditingController();

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile =
        await ImagePicker().pickImage(source: source, imageQuality: 50);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
    Navigator.pop(context); // Close the modal after selecting the image
  }

  void _showImageSourceSelection() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Select from Gallery'),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () => _pickImage(ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );
  }

  detectContent() async {
    if (_selectedImage == null && userMessage.isEmpty) return;

    setState(() {
      messages.add({
        'message': userMessage,
        'sender': 'user',
      });
      detecting = true;
    });

    _messageController.clear();
    userMessage = '';

    try {
      String responseText = await apiService.sendImageToGPT4Vision(
        image: _selectedImage!,
        message: userMessage,
      );

      setState(() {
        messages.add({
          'message': responseText,
          'sender': 'gpt',
        });
        detecting = false;
      });
    } catch (error) {
      _showErrorSnackBar(error);
    }
  }

  void _showErrorSnackBar(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error.toString()),
      backgroundColor: Colors.red,
    ));
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Copied to clipboard!'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat with GPT'),
        automaticallyImplyLeading: true,
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10.0, vertical: 10.0),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  final isUserMessage = message['sender'] == 'user';
                  return Align(
                    alignment: isUserMessage
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isUserMessage ? themeColor : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.7),
                      child: Stack(
                        children: [
                          Text(
                            message['message'],
                            style: TextStyle(
                              color: isUserMessage ? textColor : Colors.black,
                              fontSize: 16,
                            ),
                          ),
                          if (!isUserMessage)
                            Positioned(
                              top: 0,
                              right: 0,
                              child: IconButton(
                                icon: const Icon(Icons.copy,
                                    size: 16, color: Colors.blue),
                                onPressed: () =>
                                    _copyToClipboard(message['message']),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (detecting)
              SpinKitWave(
                color: themeColor,
                size: 30,
              ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_selectedImage != null)
                        Stack(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: FileImage(_selectedImage!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: -5,
                              right: -5,
                              child: GestureDetector(
                                onTap: _removeImage,
                                child: const Icon(Icons.close,
                                    size: 16, color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      IconButton(
                        icon: Icon(Icons.attach_file, color: themeColor),
                        onPressed: _showImageSourceSelection,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          onChanged: (value) {
                            userMessage = value;
                          },
                          decoration: InputDecoration(
                            hintText: 'Type your message...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: themeColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: themeColor),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.send, color: themeColor),
                        onPressed: detectContent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
