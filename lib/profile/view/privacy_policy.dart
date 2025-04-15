import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  _PrivacyPolicyScreenState createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  bool isHumanFriendly = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
              color: Colors.black, fontSize: 25, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toggle buttons
            Align(
              alignment: Alignment.center,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: ToggleButtons(
                  borderRadius: BorderRadius.circular(30),
                  selectedBorderColor: Colors.transparent,
                  fillColor: Colors.blue,
                  splashColor: Colors.white,
                  selectedColor: Colors.white,
                  isSelected: [isHumanFriendly, !isHumanFriendly],
                  onPressed: (int index) {
                    setState(() {
                      isHumanFriendly = index == 0;
                    });
                  },
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'HUMAN-FRIENDLY',
                        style: TextStyle(
                          color: isHumanFriendly ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'LEGAL-MUMBO-JUMBO',
                        style: TextStyle(
                          color: isHumanFriendly ? Colors.black : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Privacy Policy Text
            const SingleChildScrollView(
              child: Card(
                color: Colors.white,
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Effective Date: [Insert Date]',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Welcome to Swappin Number Academy. We are committed to protecting your privacy and ensuring that your personal information is handled in a safe and responsible manner. This Privacy Policy explains how we collect, use, and share your personal data when you use our mobile app.',
                        style: TextStyle(height: 1.4, fontSize: 14),
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Personal Information',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'We may collect the following personal information when you use our app:\n\n'
                        '- Identification Information: Name, email address, phone number, and other contact details.\n'
                        '- Credit Information: Credit reports and scores retrieved from Equifax, Experian, and TransUnion.\n'
                        '- Account Information: Login credentials, user preferences, and profile settings.\n'
                        '- Financial Information: Credit card or payment information for any in-app purchases.',
                        style: TextStyle(height: 1.4, fontSize: 14),
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Data Security',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'We implement appropriate security measures to protect your personal information from unauthorized access, alteration, disclosure, or destruction. These measures include:',
                        style: TextStyle(height: 1.4, fontSize: 14),
                      ),

                      // Additional content can be added here
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 6,
            ),
            const Text(
              ' Last Updated on June 24, 2024',
              style: TextStyle(height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}
