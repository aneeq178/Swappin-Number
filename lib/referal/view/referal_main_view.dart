import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pdf/pdf.dart';

import '../../main.dart';
import '../../auth/controller/refral_services.dart';
import '../controller/referral_controller.dart';
import '../model/referral_models.dart';
import 'referral_user_detail_screen.dart';

class ReferralOverviewScreen extends StatefulWidget {
  const ReferralOverviewScreen({Key? key}) : super(key: key);

  @override
  _ReferralOverviewScreenState createState() => _ReferralOverviewScreenState();
}

class _ReferralOverviewScreenState extends State<ReferralOverviewScreen> {
  final TextEditingController _emailController = TextEditingController();
  final ReferralController _referralController = Get.put(ReferralController());
  bool _isLoadingEmailSend = false;

  // You can customize these values based on your app's data
  String _referrerName = "";
  String _referralCode = "";
  String _referralLink = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not logged in');
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (!userDoc.exists) {
        throw Exception('User document not found');
      }

      final userData = userDoc.data() as Map<String, dynamic>;

      setState(() {
        _referrerName = userData['name'] ?? "";
        _referralCode = userData['referralCode'] ?? "";
        _referralLink =
            'https://swappinnumbers.com/?ref=${userData['referralCode'] ?? ""}';
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// Get count of qualified referrals (users with 3+ on-time payments)
  int _getQualifiedReferralsCount() {
    return _referralController.referralUsers
        .where((user) => user.onTimePayments >= 3)
        .length;
  }

  /// Calculate total earnings based on qualified referrals
  int _getTotalEarnings() {
    return _getQualifiedReferralsCount() *
        ReferralController.payoutAmount.toInt();
  }

  Future<void> _sendReferralEmail() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      Get.snackbar('Error', 'Please enter an email address',
          snackPosition: SnackPosition.TOP);
      return;
    }

    // Basic email validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      Get.snackbar('Error', 'Please enter a valid email address',
          snackPosition: SnackPosition.TOP);
      return;
    }

    setState(() {
      _isLoadingEmailSend = true;
    });

    try {
      final result = await ReferralEmailService.sendReferralEmail(
        recipientEmail: email,
        referrerName: _referrerName,
        referralCode: _referralCode,
      );

      if (result['success']) {
        _emailController.clear();
        Get.snackbar('Success', 'Referral email sent successfully!',
            snackPosition: SnackPosition.TOP);
      } else {
        ReferralEmailService.showResultDialog(context, result);
      }
    } catch (e) {
      Get.snackbar('Error', 'Error: ${e.toString()}',
          snackPosition: SnackPosition.TOP);
    } finally {
      setState(() {
        _isLoadingEmailSend = false;
      });
    }
  }

  Widget _buildPayoutManagementSection(BuildContext context) {
    return Obx(() {
      if (_referralController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final payouts = _referralController.userPayouts;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Payout Management',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              ElevatedButton(
                onPressed: () async {
                  final pdf = pw.Document();
                  pdf.addPage(
                    pw.Page(
                      build: (pw.Context context) {
                        return pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('Payouts',
                                style: pw.TextStyle(
                                    fontSize: 18,
                                    fontWeight: pw.FontWeight.bold)),
                            pw.SizedBox(height: 12),
                            pw.Table.fromTextArray(
                              headers: ['Name', 'Email', 'Amount', 'Status'],
                              data: payouts
                                  .map((e) => [
                                        e['name'],
                                        e['email'],
                                        '\$${e['amount']}',
                                        e['status']
                                      ])
                                  .toList(),
                            ),
                          ],
                        );
                      },
                    ),
                  );

                  await Printing.layoutPdf(
                    onLayout: (PdfPageFormat format) async => pdf.save(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                child: const Text('Export CSV / PDF'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: const Row(
              children: [
                SizedBox(width: 60, child: Text('Select')),
                SizedBox(width: 80, child: Text('Name')),
                SizedBox(width: 100, child: Text('Email')),
                SizedBox(width: 70, child: Text('Amount')),
                SizedBox(width: 50, child: Text('Status')),
                SizedBox(width: 40, child: Text('')),
              ],
            ),
          ),

          if (payouts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Center(
                child: Text(
                  'No payouts available',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...payouts.asMap().entries.map((entry) {
              final index = entry.key;
              final payout = entry.value;

              print('payout: ${payout['status']}');

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: const Color(0xFFF5F5F5),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: Checkbox(
                        value: payout['selected'] ?? false,
                        onChanged: (_) =>
                            _referralController.togglePayoutSelection(index),
                      ),
                    ),
                    const SizedBox(width: 20),
                    SizedBox(width: 70, child: Text(payout['name'])),
                    const SizedBox(width: 10),
                    SizedBox(width: 100, child: Text(payout['email'])),
                    const SizedBox(width: 20),
                    SizedBox(width: 40, child: Text('\$${payout['amount']}')),
                    const SizedBox(width: 20),
                    SizedBox(width: 60, child: Text('${payout['status']}')),

                    // SizedBox(
                    //   width: 40,
                    //   child: IconButton(
                    //     icon: const Icon(Icons.download),
                    //     onPressed: () async {
                    //       // Create and download individual payout PDF
                    //       final pdf = pw.Document();
                    //       pdf.addPage(
                    //         pw.Page(
                    //           build: (pw.Context context) {
                    //             return pw.Column(
                    //               crossAxisAlignment:
                    //                   pw.CrossAxisAlignment.start,
                    //               children: [
                    //                 pw.Text('Payout Details',
                    //                     style: pw.TextStyle(
                    //                         fontSize: 18,
                    //                         fontWeight: pw.FontWeight.bold)),
                    //                 pw.SizedBox(height: 12),
                    //                 pw.Table.fromTextArray(
                    //                   headers: [
                    //                     'Name',
                    //                     'Email',
                    //                     'Amount',
                    //                     // 'Status'
                    //                   ],
                    //                   data: [
                    //                     [
                    //                       payout['name'],
                    //                       payout['email'],
                    //                       '\$${payout['amount']}',
                    //                       // payout['status']
                    //                     ]
                    //                   ],
                    //                 ),
                    //               ],
                    //             );
                    //           },
                    //         ),
                    //       );

                    //       await Printing.layoutPdf(
                    //         onLayout: (PdfPageFormat format) async =>
                    //             pdf.save(),
                    //       );
                    //     },
                    //   ),
                    // ),
                  ],
                ),
              );
            }).toList(),
        ],
      );
    });
  }

  Widget _buildCard({
    required String title,
    required String value,
    required String subtitle,
    required Color bgColor,
    LinearGradient? gradientColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gradientColor != null ? null : bgColor,
        gradient: gradientColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  color: textColor, fontSize: 18, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: textColor, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: textColor, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildUserDetailsSection() {
    return Obx(() {
      if (_referralController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final users = _referralController.referralUsers;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'User Details:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      // View all logic
                    },
                    child: const Text('View All'),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: 'Latest',
                    items: const [
                      DropdownMenuItem(
                        value: 'Latest',
                        child: Text('Latest'),
                      ),
                      DropdownMenuItem(
                        value: 'Oldest',
                        child: Text('Oldest'),
                      ),
                    ],
                    onChanged: (value) {},
                  )
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Table headers
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: const Row(
              children: [
                Expanded(
                    child: Text('#ID',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 10),
                Expanded(
                    child: Text('Name',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 10),
                Expanded(
                    flex: 3,
                    child: Text('           Referral',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 10),
                Expanded(
                    flex: 2,
                    child: Text('   Status',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(
                    flex: 2,
                    child: Text('  Action',
                        style: TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
          ),
          const Divider(),
          // User rows
          if (users.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Center(
                child: Text(
                  'No referrals yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...users.map((user) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ReferralUserDetailScreen(user: user),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                          width: 40,
                          child: Text('#${user.id.substring(0, 6)}')),
                      SizedBox(width: 100, child: Text(user.name)),
                      SizedBox(width: 100, child: Text(user.email)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: user.onTimePayments >= 3
                              ? Colors.greenAccent.shade100
                              : Colors.orangeAccent.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          user.onTimePayments >= 3 ? 'Qualified' : 'Pending',
                          style: const TextStyle(color: Colors.black),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 80,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.black12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ReferralUserDetailScreen(user: user),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                child: const Text(
                                  'Detail',
                                  style: TextStyle(color: Colors.black),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Referral Program',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildCard(
                          title: 'Total Referrals',
                          value: '${_referralController.referralUsers.length}',
                          subtitle:
                              'Number of users who signed\nup using the affiliate’s link/code',
                          bgColor: const Color(0xFF2C3E50),
                          textColor: Colors.white,
                        ),
                        _buildCard(
                          title: 'Qualified Referrals',
                          value: '7',
                          subtitle:
                              'Referrals who have completed\nthree on-time payments.',
                          bgColor: const Color(0xFFE5E5EA),
                          textColor: Colors.black,
                        ),
                        _buildCard(
                          title: 'Total Earnings',
                          value: '\$300',
                          subtitle: 'Cumulative commissions\nearned.',
                          bgColor: Colors.black,
                          textColor: Colors.white,
                        ),
                        _buildCard(
                          title: 'Payout Status',
                          value: 'Paid',
                          subtitle:
                              'Indicates whether earnings\nare "Pending" or "Paid".',
                          bgColor: Colors.transparent,
                          gradientColor: const LinearGradient(
                            colors: [
                              Color.fromRGBO(68, 75, 140, 1),
                              Color(0xFFFC466B),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Invite a Friend You Get \$20',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'When someone signs up using that code and stays active with 3 on-time payments, the affiliate becomes eligible to earn.',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    const ReferralProgressBar(currentStep: 3),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Eligibility Rules',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text('Here are some Eligibility Rules',
                              style: TextStyle(color: Colors.black54)),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: Colors.orange,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.lightbulb_outline,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        '• Only active subscribers can become affiliates'),
                                    SizedBox(height: 6),
                                    Text(
                                        '• Payouts happen after 60 days (3 billing cycles), to reduce chargeback risk'),
                                    SizedBox(height: 6),
                                    Text(
                                        '• They’ll earn \$27/month per active referral who qualifies (after 3 payments)'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    /// Refer & Earn
                    const Center(
                      child: Text(
                        'Refer & Earn',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Center(
                      child: Text(
                        'Share a code with friend and be eligible to earn\ncredit with referral program',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// Referral Link Row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 50,
                            child: TextField(
                              readOnly: true,
                              controller:
                                  TextEditingController(text: _referralLink),
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(Icons.copy),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.share, color: Colors.white),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    /// Invite Email Row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 50,
                            child: TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText: 'Enter Email Address',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap:
                              _isLoadingEmailSend ? null : _sendReferralEmail,
                          child: Container(
                            width: 100,
                            height: 50,
                            decoration: BoxDecoration(
                              color: _isLoadingEmailSend
                                  ? AppColors.primary.withOpacity(0.6)
                                  : AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: _isLoadingEmailSend
                                  ? const CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                      strokeWidth: 2,
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text('Send',
                                            style:
                                                TextStyle(color: Colors.white)),
                                        SizedBox(width: 8),
                                        Icon(Icons.send, color: Colors.white),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    _buildUserDetailsSection(),

                    const SizedBox(height: 24),
                    _buildPayoutManagementSection(context),
                  ],
                ),
              ),
            ),
    );
  }
}

class ReferralProgressBar extends StatelessWidget {
  final int currentStep; // 0, 1, or 2

  const ReferralProgressBar({Key? key, required this.currentStep})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final steps = ['Referral Share', 'Referral Used', 'Successful'];
    final colors = [
      [const Color(0xFF8E2DE2), const Color(0xFF4A00E0)], // Purple gradient
      [Colors.grey, Colors.grey], // Inactive
      [const Color(0xFFFF416C), const Color(0xFFFF4B2B)], // Red gradient
    ];

    return Column(
      children: [
        Row(
          children: List.generate(steps.length * 2 - 1, (index) {
            if (index % 2 == 0) {
              int stepIndex = index ~/ 2;
              bool isCompleted = stepIndex <= currentStep;
              return Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isCompleted
                      ? LinearGradient(colors: colors[stepIndex])
                      : const LinearGradient(
                          colors: [Colors.grey, Colors.grey]),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              );
            } else {
              int prev = (index - 1) ~/ 2;
              bool isLineCompleted = prev < currentStep;
              return Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: isLineCompleted
                        ? LinearGradient(colors: colors[prev])
                        : const LinearGradient(
                            colors: [Colors.grey, Colors.grey]),
                  ),
                ),
              );
            }
          }),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: steps
              .map((label) => Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ))
              .toList(),
        )
      ],
    );
  }
}
