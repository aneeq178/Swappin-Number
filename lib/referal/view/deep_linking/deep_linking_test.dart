import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'deep_link_handler.dart';

class DeepLinkTestScreen extends StatefulWidget {
  const DeepLinkTestScreen({Key? key}) : super(key: key);

  @override
  State<DeepLinkTestScreen> createState() => _DeepLinkTestScreenState();
}

class _DeepLinkTestScreenState extends State<DeepLinkTestScreen> {
  final TextEditingController _urlController = TextEditingController();

  final List<String> _testUrls = [
    'https://swappingnumbersacademy.com/referral/ms426',
    'https://swappingnumbersacademy.com/referral/test123',
    'https://www.swappingnumbersacademy.com/referral/abc123',
    'swappinnumbers://referral/ms426',
    'https://swappingnumbersacademy.com/user/123', // This should be ignored
    'https://example.com/referral/invalid', // This should be ignored
  ];

  @override
  void initState() {
    super.initState();
    // Set the example URL
    _urlController.text = _testUrls[0];
  }

  void _testDeepLink(String url) async {
    try {
      Uri uri = Uri.parse(url);
      await deepLinkHandler(uri);

      Get.snackbar(
        'Test Complete',
        'Deep link processed: $url',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Test Error',
        'Error processing deep link: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deep Link Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Deep Link Testing',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Enter a URL to test deep linking functionality:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'Deep Link URL',
                border: OutlineInputBorder(),
                hintText: 'https://swappingnumbersacademy.com/referral/code',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _testDeepLink(_urlController.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Test Deep Link'),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Quick Test URLs:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(_testUrls.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _testDeepLink(_testUrls[index]),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade600,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      _testUrls[index],
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                border: Border.all(color: Colors.blue.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Valid Referral Link Format:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'https://swappingnumbersacademy.com/referral/{code}',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Where {code} is the referral code (e.g., ms426)',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }
}
