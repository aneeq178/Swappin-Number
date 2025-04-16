import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  _SubscriptionScreenState createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool isLoading = false;
  String message = "";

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
            "startDate": "2024-12-07",
            "totalOccurrences": "12",
            "trialOccurrences": "1"
          },
          "amount": "992.29",
          "trialAmount": "992.29",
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
        "subscriptionId": "67054150", // The subscription ID to cancel
      }
    };

    try {
      final response =
          await http.post(url, headers: headers, body: json.encode(body));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['messages']['resultCode'] == 'Ok') {
          print(
              "Subscription canceled successfully.$responseData");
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

  Future<void> getSubscriptionStatus() async {
    final url = Uri.parse('https://api.authorize.net/xml/v1/request.api');
    final headers = {'Content-Type': 'application/json'};
    final body = {
      "ARBGetSubscriptionStatusRequest": {
        "merchantAuthentication": {
          "name": "4mNjzz97BQu",
          "transactionKey":
              "697Y5TvmaT9m3JTK", // Replace with your Transaction Key
        },
        "refId": "201100135772", // Optional, can be a unique reference ID
        "subscriptionId": "67051795", // The subscription ID to check status
      }
    };

    try {
      final response =
          await http.post(url, headers: headers, body: json.encode(body));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['messages']['resultCode'] == 'Ok') {
          final status = responseData['status'];
          log("Subscription Status: $responseData");
        } else {
          print(
              "Error fetching subscription status: ${responseData['messages']['message'][0]['text']}");
        }
      } else {
        print("HTTP error: ${response.statusCode}, ${response.body}");
      }
    } catch (error) {
      print("Error: $error");
    }
  }

  Future<void> getSubscriptionDetails() async {
    final url = Uri.parse('https://api.authorize.net/xml/v1/request.api');
    final headers = {'Content-Type': 'application/json'};
    final body = {
      "ARBGetSubscriptionRequest": {
        "merchantAuthentication": {
          "name": "4mNjzz97BQu",
          "transactionKey":
              "697Y5TvmaT9m3JTK", // Replace with your Transaction Key
        },
        "refId": "201100135772", // Optional, a unique reference ID
        "subscriptionId": "67051803", // Subscription ID to fetch details
        "includeTransactions": true, // Include transaction details
      }
    };

    try {
      final response =
          await http.post(url, headers: headers, body: json.encode(body));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['messages']['resultCode'] == 'Ok') {
          final subscriptionDetails = responseData['subscription'];
          final transactions = responseData['subscription']['ARBTransactions'];
          log("Subscription Details: $subscriptionDetails");
          log("Transactions: $transactions");
        } else {
          print(
              "Error fetching subscription details: ${responseData['messages']['message'][0]['text']}");
        }
      } else {
        print("HTTP error: ${response.statusCode}, ${response.body}");
      }
    } catch (error) {
      print("Error: $error");
    }
  }

  Future<void> getUnsettledTransactionList() async {
    final url = Uri.parse('https://api.authorize.net/xml/v1/request.api');
    final headers = {'Content-Type': 'application/json'};
    final body = {
      "getUnsettledTransactionListRequest": {
        "merchantAuthentication": {
          "name": "4mNjzz97BQu",
          "transactionKey": "697Y5TvmaT9m3JTK",
        },
        "refId": "201100135772",
        "status": "pendingApproval",
        "sorting": {"orderBy": "submitTimeUTC", "orderDescending": false},
        "paging": {"limit": "100", "offset": "1"}
      }
    };

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        log("Response Data: $responseData");
        // Process the data as needed
      } else {
        print("Error: ${response.body}");
      }
    } catch (error) {
      print("Error: $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Recurring Payment"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isLoading) const Center(child: CircularProgressIndicator()),
            if (!isLoading)
              ElevatedButton(
                onPressed: createSubscription,
                child: const Text("Create Subscription"),
              ),
            const SizedBox(height: 20),
            if (message.isNotEmpty)
              Text(
                message,
                style: const TextStyle(color: Colors.black, fontSize: 16),
              ),
            ElevatedButton(
              onPressed: cancelSubscription,
              child: const Text("cancel Subscription"),
            ),
            ElevatedButton(
              onPressed: getSubscriptionStatus,
              child: const Text("get status Subscription"),
            ),
            ElevatedButton(
              onPressed: getSubscriptionDetails,
              child: const Text("get detail Subscription"),
            ),
            ElevatedButton(
              onPressed: getUnsettledTransactionList,
              child: const Text("get Unsettled Subscription"),
            ),
          ],
        ),
      ),
    );
  }
}
