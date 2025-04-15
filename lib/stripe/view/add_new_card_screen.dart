import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../auditorium/controller/auditorium_controller.dart';
import '../../frat_houuse/controller/frat_house_controller.dart';

class AddNewCardPage extends StatefulWidget {
  final double amount;
  final bool annualWithCourses;
  final bool annual;
  final int occurrences;
  final bool Ebook;

  const AddNewCardPage(
      {required this.amount,
      required this.annualWithCourses,
      required this.annual,
      required this.occurrences,
      required this.Ebook});

  @override
  _AddNewCardPageState createState() => _AddNewCardPageState();
}

class _AddNewCardPageState extends State<AddNewCardPage> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  bool isAgreed = false;
  bool isLoading = false;
  String message = "";
  final AuditoriumController auditoriumController =
      Get.find<AuditoriumController>();
  final PostsContoller postsContoller = Get.find<PostsContoller>();

  final String paymentUrl =
      "https://simplecheckout.authorize.net/payment/CatalogPayment.aspx";
  final String linkId = "37f36d44-0876-4f74-9704-95b9efcba360";

  Future<void> _launchPayment() async {
    final Uri uri =
        Uri.parse(paymentUrl).replace(queryParameters: {'LinkId': linkId});

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint("Cannot launch URL: $uri");
        throw 'Could not launch URL';
      }
    } catch (e) {
      debugPrint("Error launching URL: $e");
    }
  }

  Future<void> handleBuyNow() async {
    try {
      final userId = await FirebaseAuth.instance.currentUser!.uid;

      final String result = await auditoriumController.buyNow(userId);

      log(result);
    } catch (e) {
      log(e.toString());
    }
  }

  String getStartDate() {
    final DateTime now = DateTime.now();

    // Calculate the start date
    final DateTime startDate = widget.annual
        ? DateTime(
            now.year + 1, // Increment the year
            now.month,
            now.day > 28 ? 28 : now.day) // Handle February and invalid dates
        : DateTime(
            now.year + (now.month == 12 ? 1 : 0), // Increment year if December
            (now.month % 12) + 1, // Ensure month wraps around correctly
            now.day > 28 ? 28 : now.day); // Handle February and invalid dates

    // Format the date as a string
    return startDate.toIso8601String().split('T')[0];
  }

  Future<void> purchaseItem() async {
    try {
      // Extract expiry month and year
      final parts = expiryDateController.text.split('/');
      if (parts.length < 2) {
        throw Exception('Invalid expiry date format');
      }

// Ensure the month is always two digits
      final expMonth = parts[0].padLeft(2, '0');

// Convert the year to four digits if necessary
      final expYear = parts[1].length == 2 ? '20${parts[1]}' : parts[1];

      // Prepare payload for the API
      final payload = {
        "createTransactionRequest": {
          "merchantAuthentication": {
            "name": "4mNjzz97BQu",
            "transactionKey": "697Y5TvmaT9m3JTK"
          },
          "refId": "201100135772",
          "transactionRequest": {
            "transactionType": "authCaptureTransaction",
            "amount": widget.amount.toString(),
            "currencyCode": "USD",
            "payment": {
              "creditCard": {
                "cardNumber": cardNumberController.text,
                "expirationDate": "$expYear-$expMonth",
                "cardCode": cvvController.text,
              }
            },
            "billTo": {
              "firstName": firstNameController.text,
              "lastName": lastNameController.text
            }
          }
        }
      };

      final response = await http.post(
        Uri.parse('https://api.authorize.net/xml/v1/request.api'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        final transactionResponse = result['transactionResponse'];

        if (transactionResponse != null) {
          final responseCode = transactionResponse['responseCode'];
          switch (responseCode) {
            case '1':
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Payment successful! Transaction ID: ${transactionResponse['transId']}'),
                ),
              );
              handleBuyNow();

              break;
            case '2':
              log('Transaction Error: ${transactionResponse.toString()}');
              final errorText = transactionResponse['errors']?[0]
                      ?['errorText'] ??
                  'Unknown error';

              throw Exception('Transaction Error: $errorText');
            case '3':
              log('Transaction Error: ${transactionResponse.toString()}');
              final errorText = transactionResponse['errors']?[0]
                      ?['errorText'] ??
                  'Unknown error';
              throw Exception('Transaction Error: $errorText');
            case '4':
              log('Transaction Error: ${transactionResponse.toString()}');
              final errorText = transactionResponse['errors']?[0]
                      ?['errorText'] ??
                  'Unknown error';
              throw Exception('Transaction Error: $errorText');
            default:
              log('Transaction Error: ${transactionResponse.toString()}' +
                  " response code: " +
                  responseCode.toString());
              throw Exception('Something Went Wrong');
          }
        } else {
          // Handle transaction errors
          final errors = transactionResponse ?? [];
          final errorMessage = errors;

          throw Exception(errorMessage);
        }
      } else {
        // Handle HTTP errors
        throw Exception('Payment failed: ${response.body}');
      }
    } catch (e) {
      log(e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment Failed! $e'),
        ),
      );
    }
  }

  Future<void> createSubscription() async {
    final DateTime now = DateTime.now();
    final String startDate = now.toIso8601String().split('T')[0];

    setState(() {
      isLoading = true;
      message = "";
    });

    log("Start date: $startDate");

    final url = Uri.parse('https://api.authorize.net/xml/v1/request.api');
    final headers = {'Content-Type': 'application/json'};
    final body = {
      "ARBCreateSubscriptionRequest": {
        "merchantAuthentication": {
          "name": "4mNjzz97BQu",
          "transactionKey": "697Y5TvmaT9m3JTK",
        },
        "refId": "201100135772",
        "subscription": {
          "name": "Sample subscription",
          "paymentSchedule": {
            "interval": {"length": "1", "unit": "months"},
            "startDate": startDate,
            "totalOccurrences": "12",
          },
          "amount": "992.29",
          "payment": {
            "creditCard": {
              "cardNumber": "4214618241194300",
              "expirationDate": "2029-09",
              "cardCode": "946"
            }
          },
          "billTo": {"firstName": "MUHAMMAD", "lastName": "ABU ZAR"}
        }
      }
    };

    try {
      final response =
          await http.post(url, headers: headers, body: json.encode(body));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData.toString().contains("E00001")) {
          setState(() {
            message =
                "Subscription created successfully: ${responseData.toString()}";
          });
        } else {
          message = "Something Went Wrong: ${responseData.toString()}";
        }

        log("Response Data: $responseData");
      } else {
        setState(() {
          message = "Error: ${response.body}";
        });
      }
    } catch (error) {
      setState(() {
        message = "Error: $error";
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> cancelSubscription() async {
    final url = Uri.parse('https://api.authorize.net/xml/v1/request.api');
    final headers = {'Content-Type': 'application/json'};
    final body = {
      "ARBCancelSubscriptionRequest": {
        "merchantAuthentication": {
          "name": "4mNjzz97BQu",
          "transactionKey":
              "697Y5TvmaT9m3JTK", // Replace with your Transaction Key
        },
        "refId":
            "201100135772", // Optional, you can generate a unique reference ID
        "subscriptionId": "67051678", // The subscription ID to cancel
      }
    };

    try {
      final response =
          await http.post(url, headers: headers, body: json.encode(body));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['messages']['resultCode'] == 'Ok') {
          print(
              "Subscription canceled successfully." + responseData.toString());
        } else {
          print(
              "Error canceling subscription: ${responseData['messages']['message'][0]['text']}");
        }
      } else {
        print("HTTP error: ${response.statusCode}, ${response.body}");
      }
    } catch (error) {
      print("Error: $error");
    }
  }

  Future<void> updateUserFields(String subscriptionId) async {
    try {
      final userId = postsContoller.currentUser.value!.id;

      // Reference to the Firestore collection
      final usersCollection = FirebaseFirestore.instance.collection('users');

      // Create the data to update based on the amount
      Map<String, dynamic> updatedFields = {
        'isSubscribed': true,
        'subscriptionId': subscriptionId,
      };

      if (widget.amount > 900 && widget.annualWithCourses == true) {
        updatedFields['isSubscribedWithCourses'] = true;
      }

      // Update the user's document
      await usersCollection.doc(userId).update(updatedFields);

      print('User fields updated successfully.');
    } catch (e) {
      print('Failed to update user fields: $e');
      throw Exception('Failed to update user fields');
    }
  }

  Future<void> chargeCardAndCreateSubscription() async {
    setState(() {
      isLoading = true;
      message = "";
    });

    try {
      // Extract expiry month and year
      final parts = expiryDateController.text.split('/');
      if (parts.length < 2) {
        throw Exception('Invalid expiry date format');
      }

// Ensure the month is always two digits
      final expMonth = parts[0].padLeft(2, '0');

// Convert the year to four digits if necessary
      final expYear = parts[1].length == 2 ? '20${parts[1]}' : parts[1];

      // Charge the card
      final chargeResponse = await _chargeCard(
        firstNameOnCard: firstNameController.text,
        lastNameOnCard: lastNameController.text,
        cardNumber: cardNumberController.text,
        expiryDate: "$expYear-$expMonth",
        cvv: cvvController.text,
        amount: widget.amount,
      );

      if (chargeResponse != null && chargeResponse['responseCode'] == "1") {
        // Card charged successfully, create subscription
        final subscriptionResponse = await _createSubscription(
          firstNameOnCard: firstNameController.text,
          lastNameOnCard: lastNameController.text,
          cardNumber: cardNumberController.text,
          expiryDate: "$expYear-$expMonth",
          cvv: cvvController.text,
          amount: widget.amount,
        );
        final subscriptionId = subscriptionResponse['subscriptionId'];

        setState(() {
          // Parse the subscription response to extract the subscriptionId

          // Update the message with the subscription ID
          message =
              "Subscription created successfully. Subscription ID: $subscriptionId";
          log("Subscription ID: $subscriptionId");
        });

// Log the subscription ID separately for clarity
        log("Full Response: ${subscriptionResponse.toString()}");

        await updateUserFields(subscriptionId);
      } else {
        log(message);

        throw Exception('Card charge failed: ${chargeResponse.toString()}');
      }
    } catch (error) {
      setState(() {
        message = "Error: $error";
      });
      log(message);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<Map<String, dynamic>?> _chargeCard({
    required String firstNameOnCard,
    required String lastNameOnCard,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    required double amount,
  }) async {
    final payload = {
      "createTransactionRequest": {
        "merchantAuthentication": {
          "name": "4mNjzz97BQu",
          "transactionKey": "697Y5TvmaT9m3JTK"
        },
        "transactionRequest": {
          "transactionType": "authCaptureTransaction",
          "amount": amount.toString(),
          "payment": {
            "creditCard": {
              "cardNumber": cardNumber,
              "expirationDate": expiryDate,
              "cardCode": cvv,
            }
          },
          "billTo": {"firstName": firstNameOnCard, "lastName": lastNameOnCard}
        }
      }
    };

    final response = await http.post(
      Uri.parse('https://api.authorize.net/xml/v1/request.api'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(payload),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body)['transactionResponse'];
    } else {
      throw Exception('Payment failed: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> _createSubscription({
    required String firstNameOnCard,
    required String lastNameOnCard,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    required double amount,
  }) async {
    final String startDate = getStartDate();

    log('Start Date: $startDate');

    final payload = {
      "ARBCreateSubscriptionRequest": {
        "merchantAuthentication": {
          "name": "4mNjzz97BQu",
          "transactionKey": "697Y5TvmaT9m3JTK",
        },
        "subscription": {
          "name": "Monthly Subscription",
          "paymentSchedule": {
            "interval": {
              "length": widget.annual || widget.annualWithCourses ? "12" : "1",
              "unit": "months"
            },
            "startDate": startDate,
            "totalOccurrences": "11",
          },
          "amount": amount.toString(),
          "payment": {
            "creditCard": {
              "cardNumber": cardNumber,
              "expirationDate": expiryDate,
              "cardCode": cvv,
            }
          },
          "billTo": {"firstName": firstNameOnCard, "lastName": lastNameOnCard}
        }
      }
    };

    final response = await http.post(
      Uri.parse('https://api.authorize.net/xml/v1/request.api'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(payload),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData.toString().contains("I00001")) {
        setState(() {
          message =
              "Subscription created successfully: ${responseData.toString()}";
        });
      } else {
        throw Exception('Subscription creation failed: ${response.body}');
      }
      return responseData;
    } else {
      throw Exception('Subscription creation failed: ${response.body}');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    log("amount: " + widget.amount.toString());
    log("Ebook: " + widget.Ebook.toString());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Payment',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Card Information',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16.h),
              buildCustomInputField(
                label: 'First Name on card',
                inputType: TextInputType.text,
                controller: firstNameController,
              ),
              SizedBox(height: 16.h),
              buildCustomInputField(
                label: 'Last Name on card',
                inputType: TextInputType.text,
                controller: lastNameController,
              ),
              SizedBox(height: 16.h),
              buildCustomInputField(
                label: 'Card number',
                inputType: TextInputType.number,
                controller: cardNumberController,
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Image.asset('assets/images/visa.png',
                      height: 18.h, width: 40.w),
                  SizedBox(width: 10.w),
                  Image.asset('assets/images/mastercard.png',
                      height: 18.h, width: 40.w),
                  SizedBox(width: 10.w),
                  Image.asset('assets/images/ecobank.png',
                      height: 18.h, width: 40.w),
                  SizedBox(width: 10.w),
                  Image.asset('assets/images/othervisa.png',
                      height: 18.h, width: 40.w),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Expiry Date (MM/YY)',
                            style: TextStyle(fontSize: 14.sp)),
                        SizedBox(height: 8.h),
                        buildCustomDateField(context,
                            label: '', controller: expiryDateController),
                      ],
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CVV Code', style: TextStyle(fontSize: 14.sp)),
                        SizedBox(height: 8.h),
                        buildCustomInputField(
                          label: 'CVV code',
                          inputType: TextInputType.number,
                          controller: cvvController,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              buildCustomInputField(
                label: 'Phone Number',
                inputType: TextInputType.phone,
                controller: phoneNumberController,
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Checkbox(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.r)),
                    value: isAgreed,
                    onChanged: (bool? newValue) {
                      setState(() {
                        isAgreed = newValue ?? false;
                      });
                    },
                  ),
                  Text('I agree with the '),
                  GestureDetector(
                    onTap: () {
                      // Open Terms & Conditions
                    },
                    child: Text(
                      'Terms & Conditions',
                      style: TextStyle(color: AppColors.primaryButtonColor),
                    ),
                  ),
                  Text(' and '),
                  GestureDetector(
                    onTap: () {
                      // Open Policy
                    },
                    child: Text(
                      'Policy',
                      style: TextStyle(color: AppColors.primaryButtonColor),
                    ),
                  ),
                ],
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
                    // Check if all fields are filled and agreed to terms
                    if (firstNameController.text.trim().isEmpty ||
                        lastNameController.text.trim().isEmpty ||
                        cardNumberController.text.trim().isEmpty ||
                        expiryDateController.text.trim().isEmpty ||
                        cvvController.text.trim().isEmpty ||
                        phoneNumberController.text.trim().isEmpty) {
                      Get.snackbar(
                        'Error',
                        'Please fill out all fields.',
                      );
                      return;
                    }

                    if (!isAgreed) {
                      Get.snackbar(
                        'Error',
                        'Please agree to the terms.',
                      );
                      return;
                    }

                    log('message');
                    widget.Ebook
                        ? purchaseItem()
                        : chargeCardAndCreateSubscription();
                  },
                  child: Text(
                    "Save",
                    style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),
              ),
              // Center(
              //   child: ElevatedButton(
              //     onPressed: _launchPayment,
              //     child: Text('Launch Payment'),
              //   ),
              // ),
              // ElevatedButton(
              //   onPressed: cancelSubscription,
              //   child: Text("cancel Subscription"),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  // Custom Input Field
  Widget buildCustomInputField({
    required String label,
    required TextInputType inputType,
    required TextEditingController controller,
  }) {
    return Container(
      width: 1.sw,
      height: 44.h,
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: Colors.grey),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: 14.sp, color: Colors.grey),
          border: InputBorder.none,
        ),
        keyboardType: inputType,
      ),
    );
  }

  // Custom Date Field
  Widget buildCustomDateField(BuildContext context,
      {required String label, required TextEditingController controller}) {
    return GestureDetector(
      onTap: () async {
        DateTime? selectedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(Duration(days: 365 * 10)),
        );

        if (selectedDate != null) {
          setState(() {
            controller.text = DateFormat('MM/yy').format(selectedDate);
          });
        }
      },
      child: Container(
        width: 1.sw,
        height: 44.h,
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          border: Border.all(width: 1, color: Colors.grey),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Text(
              controller.text.isNotEmpty ? controller.text : 'MM/YY',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey),
            ),
            Spacer(),
            Icon(Icons.calendar_today, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
