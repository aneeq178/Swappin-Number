import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';

class EulaDialog extends StatefulWidget {
  final Function(bool) onAccepted;

  const EulaDialog({Key? key, required this.onAccepted}) : super(key: key);

  @override
  State<EulaDialog> createState() => _EulaDialogState();
}

class _EulaDialogState extends State<EulaDialog> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "End User License Agreement",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "PLEASE READ THIS END USER LICENSE AGREEMENT CAREFULLY BEFORE USING THE APPLICATION.",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "1. ACCEPTANCE OF TERMS",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "By using this application, you agree to be bound by the terms of this Agreement. If you do not agree to these terms, do not use this application.",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "2. CONTENT POLICY",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "We have a ZERO TOLERANCE policy for objectionable content. This includes but is not limited to:",
                    ),
                    SizedBox(height: 8),
                    Text("• Content that promotes hatred, violence, or discrimination"),
                    Text("• Sexually explicit or pornographic material"),
                    Text("• Content that harasses, intimidates, or bullies any individual"),
                    Text("• Content that is harmful to minors"),
                    Text("• Content that violates others' privacy or intellectual property rights"),
                    Text("• Content that is spam, misleading, or fraudulent"),
                    SizedBox(height: 16),
                    Text(
                      "3. USER CONDUCT",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "By using this application, you agree NOT to engage in any of the following behaviors:",
                    ),
                    SizedBox(height: 8),
                    Text("• Posting any content that violates our content policy"),
                    Text("• Harassing, threatening, or abusing other users"),
                    Text("• Impersonating any person or entity"),
                    Text("• Using the service to transmit any malware or viruses"),
                    Text("• Attempting to gain unauthorized access to our servers or systems"),
                    SizedBox(height: 16),
                    Text(
                      "4. ENFORCEMENT",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "We reserve the right to remove content, issue warnings, and permanently ban users who violate this Agreement. We will review reported content within 24 hours and take appropriate action. We may also disclose information to law enforcement if we believe a serious legal violation has occurred.",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "5. MODIFICATIONS",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "We reserve the right to modify this Agreement at any time. Your continued use of the application after such changes constitutes acceptance of the new terms.",
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: _agreed,
                  onChanged: (value) {
                    setState(() {
                      _agreed = value ?? false;
                    });
                  },
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(color: Colors.black),
                      children: [
                        TextSpan(
                          text: "I have read and agree to the End User License Agreement and understand that objectionable content and abusive behavior will not be tolerated",
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    widget.onAccepted(false);
                    Navigator.of(context).pop();
                  },
                  child: const Text("Decline"),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _agreed
                      ? () {
                          widget.onAccepted(true);
                          Navigator.of(context).pop();
                        }
                      : null,
                  child: const Text("Accept"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EulaHelper {
  // This is a helper method to show the EULA dialog
  static Future<bool> showEulaDialog(BuildContext context) async {
    bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return EulaDialog(
          onAccepted: (accepted) {
            Navigator.of(context).pop(accepted);
          },
        );
      },
    );
    return result ?? false;
  }
} 