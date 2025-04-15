import 'package:flutter/material.dart';

class TermsOfService extends StatefulWidget {
  const TermsOfService({super.key});

  @override
  State<TermsOfService> createState() => _TermsAndServiceState();
}

class _TermsAndServiceState extends State<TermsOfService> {
  bool isHumanFriendly = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Terms of Service',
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

                      Text(
                        'Acceptance of Terms',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),

                      SizedBox(height: 10),
                      Text(
                        'By downloading, installing, and using the "Swappin Number Academy" mobile application ("App"), you ("User") agree to be bound by these Terms of Service ("Terms"). If you do not agree to these Terms, you must not use the App.',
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
                        'Swappin Number Academy" provides Users with tools to generate and view credit reports from Equifax, Experian, and TransUnion, and to create dispute letters with the assistance of ChatGPT. The App also offers educational content related to credit management. The Services provided by the App are for informational purposes only and do not constitute legal, financial, or professional advice.\n\n'
                        '- Use the App for any unlawful purpose.\n'
                        '- Reproduce, duplicate, copy, sell, or resell any part of the App without our express written permission.\n'
                        '- Attempt to gain unauthorized access to any part of the App, its related systems, or networks.\n'
                        '- Interfere with or disrupt the integrity or performance of the App or its related services.',
                        style: TextStyle(height: 1.4, fontSize: 14),
                      ),
                      SizedBox(height: 15),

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
