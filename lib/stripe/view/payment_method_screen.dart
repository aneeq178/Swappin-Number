import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swappin_numbers/ai_buddy/view/welcome_chat.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/stripe/view/add_new_card_screen.dart';

class PaymentMethodScreen extends StatelessWidget {
  const PaymentMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Purchase Subscription Now',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Payment Method',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8.h),
            Text(
              'Active payment method now',
              style: TextStyle(fontSize: 14.sp, color: AppColors.neutralText),
            ),
            SizedBox(height: 8.h),
            PaymentCard(
              imagePath:
                  'assets/images/mastercard.png', // Path to MasterCard image
              title: 'Master Card',
              balance: '\$290.00',
              isSelected: true,
            ),
            PaymentCard(
              imagePath: 'assets/images/visa.png', // Path to Visa image
              title: 'Visa Card',
              balance: '\$290.00',
              isSelected: false,
            ),
            PaymentCard(
              imagePath: 'assets/images/wise.png', // Path to Wise image
              title: 'Wise',
              balance: '\$290.00',
              isSelected: false,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () {
                // Add New Payment Method action
              },
              child: SizedBox(
                width: 1.sw,
                height: 64.h,
                child: Card(
                  color: Colors.white,
                  elevation: 2.r,
                  child: Padding(
                    padding: EdgeInsets.all(8.0.r),
                    child: Row(
                      children: [
                        const Icon(Icons.add),
                        SizedBox(width: 8.w),
                        const Text('Add New'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              'Select Amount',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8.h),
            Text(
              'Enter Amount To Pay',
              style: TextStyle(fontSize: 14.sp, color: AppColors.neutralText),
            ),
            SizedBox(height: 12.h),
            Text(
              'Enter Amount',
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(height: 8.h),
            Container(
              width: 1.sw,
              height: 44.h,
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                  border: Border.all(width: 1, color: AppColors.neutralText),
                  borderRadius: BorderRadius.circular(8.r)),
              child: TextField(
                decoration: InputDecoration(
                    labelText: 'Enter Amount',
                    labelStyle: TextStyle(
                        fontSize: 14.sp, color: AppColors.neutralText),
                    border: InputBorder.none),
                keyboardType: TextInputType.number,
              ),
            ),
            SizedBox(height: 8.h),
            SizedBox(
              // width: 0.7.sw,
              child: Row(
                children: [
                  Checkbox(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.r)),
                    value: false,
                    onChanged: (bool? newValue) {
                      // Handle checkbox change
                    },
                  ),
                  const Text('I agree with the '),
                  GestureDetector(
                    onTap: () {
                      // Open Terms & Conditions
                    },
                    child: const Text(
                      'Terms & Conditions',
                      style: TextStyle(color: AppColors.primaryButtonColor),
                    ),
                  ),
                  // Text(' and '),
                  // GestureDetector(
                  //   onTap: () {
                  //     // Open Policy
                  //   },
                  //   child: Text(
                  //     'Policy',
                  //     style: TextStyle(color: AppColors.primaryButtonColor),
                  //   ),
                  // ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              height: 48.h,
              width: 1.sw,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButtonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                onPressed: () {
                  // Navigator.of(context).push(MaterialPageRoute(
                  //   builder: (context) => AddNewCardPage(),
                  // ));
                },
                child: Text(
                  "Purchase Now",
                  style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final String balance;
  final bool isSelected;

  const PaymentCard({super.key, 
    required this.imagePath,
    required this.title,
    required this.balance,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      child: ListTile(
        leading: Image.asset(imagePath, width: 40),
        title: Text(title),
        subtitle: Text('Balance: $balance'),
        trailing: Radio(
          activeColor: AppColors.primaryButtonColor,
          value: isSelected,
          groupValue: true,
          onChanged: (bool? value) {
            // Handle radio button change
          },
        ),
      ),
    );
  }
}
