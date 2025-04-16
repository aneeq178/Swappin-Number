import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OpenAIService {
  final String _apiKey =
      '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';
  final String _baseUrl = 'https://api.openai.com/v1';

  // Function to create a thread with the assistant
  Future<Map<String, dynamic>> createThread(String assistantId) async {
    final url = Uri.parse('$_baseUrl/threads');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
      'OpenAI': 'assistants=v1',
    };

    final body = jsonEncode({
      'assistant_id': assistantId, // Use the assistant ID you already have
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      log("failed thread");
      throw Exception('Failed to create thread');
    }
  }

  // Function to send a message to the thread
  Future<Map<String, dynamic>> sendMessageToThread(
      String threadId, String message) async {
    final url = Uri.parse('$_baseUrl/threads/$threadId/messages');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
      'OpenAI-Beta': 'assistants=v2',
    };

    final body = jsonEncode({
      'role': 'user',
      'content': message,
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to send message');
    }
  }
}

class AssistantScreen extends StatefulWidget {
  final String assistantId; // Pass your assistant ID here

  const AssistantScreen({super.key, required this.assistantId});

  @override
  _AssistantScreenState createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final OpenAIService _openAIService = OpenAIService();
  String _threadId = '';
  String _response = '';
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _createThread();
  }

  // Create thread for assistant
  _createThread() async {
    try {
      final thread = await _openAIService.createThread(widget.assistantId);
      setState(() {
        _threadId = thread['id'];
      });
    } catch (e) {
      log(e.toString());
    }
  }

  // Send message to assistant
  _sendMessage() async {
    log("message");
    if (_threadId.isNotEmpty && _controller.text.isNotEmpty) {
      try {
        final message = await _openAIService.sendMessageToThread(
            _threadId, _controller.text);
        setState(() {
          _response = message['content'];
        });
      } catch (e) {
        print(e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat with Assistant'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: 'Ask a question'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _sendMessage(),
              child: const Text('Send'),
            ),
            const SizedBox(height: 20),
            Text(
              'Response: $_response',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
