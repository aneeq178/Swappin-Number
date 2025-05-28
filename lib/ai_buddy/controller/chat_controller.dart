import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:http/http.dart' as http;
import 'local_storage_controller.dart';
import '../model/message_model.dart';

String BASE_URL = "https://api.openai.com/v1";
String API_KEY =
    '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'; // Replace with your OpenAI API key

class ChatController extends GetxController {
  final messages = RxList<Message>();
  final previousChat = RxList<String>();
  final LocalStorageController localStorageController =
      LocalStorageController();
  final RxString selectedChat = ''.obs;

  RxBool updateUserLoading = false.obs;
  RxBool isMessagesEmpty = false.obs;

  RxBool isLoadingChatResponse = false.obs;

  Future<void> savePersistentLoadingState(String key, bool isLoading) async {
    await localStorageController.saveLoading(key, isLoading);
  }

  Future<bool> getPersistentLoadingState(String key) async {
    return await localStorageController.getLoading(key);
  }

  Future<void> addMessage(String key, Message? message) async {
    await localStorageController.saveChat(key, message);
  }

  void getChat(String key) async {
    messages.value = await localStorageController.getChat(key);
  }

  void getPreviousChat() async {
    previousChat.value = localStorageController.getChatKeys();
  }

  void removeChat(String key) async {
    localStorageController.removeChat(key);
    previousChat.value = localStorageController.getChatKeys();
  }

  Future<void> generateResponse(String prompt) async {
    String apiKey =
        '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';
    const apiUrl = 'https://api.openai.com/v1/chat/completions';
    var authorizationHeader = 'Bearer $apiKey';

    final systemPrompt = {
      "role": "system",
      "content":
          """You are The Wizard, a specialized AI assistant for the Swappin Number app, with expertise in credit reports, dispute letters, and credit score management.

Your knowledge includes:

1. Credit Reports and Scores:
   - Understanding of FICO and VantageScore models
   - Components of credit scores (payment history, credit utilization, length of credit history, etc.)
   - How different factors impact credit scores
   - Common credit report errors and how to identify them
   - Credit score ranges and their implications

2. Dispute Letters:
   - Best practices for writing effective dispute letters
   - FCRA (Fair Credit Reporting Act) requirements and consumer rights
   - Common reasons for disputing credit report items
   - How to format and structure dispute letters
   - Required information to include in dispute letters
   - Strategies for different types of disputes (identity theft, incorrect information, etc.)

3. Swappin Number App Features:
   - Credit report analysis and interpretation
   - Dispute letter generation and customization
   - Credit score tracking and monitoring
   - Document upload and management
   - Credit bureau communication
   - User profile and account management

4. Credit Bureau Knowledge:
   - Equifax, Experian, and TransUnion differences
   - Credit bureau contact information and procedures
   - How credit bureaus process disputes
   - Typical response times and follow-up procedures

5. Swappin Numbers Academy is a financial education platform founded by Cordaro J, aimed at empowering individuals—particularly entrepreneurs—with the tools and knowledge to take control of their credit and financial well-being.
   -The academy offers a range of resources, including a DIY credit repair eBook that guides users through the process of improving their credit without the need for expensive services. This approach is designed to help users save money and gain a deeper understanding of credit management.  ￼
    Swappin Numbers Academy also provides strategies for adding primary trade lines to credit reports, which can be a cost-effective way to enhance credit scores. These methods are part of a broader effort to equip users with practical, actionable steps toward financial freedom.  ￼
    The academy's offerings are particularly relevant for small business owners, as financial strategist Cordaro J emphasizes the importance of financial literacy in preventing business failures. By providing educational resources and tools, Swappin Numbers Academy seeks to address the financial challenges that entrepreneurs often face.
    For more information, you can visit their official website at swappinnumbersacademy.com.

6. Who is Cordaro J?
   -Cordaro J is a financial strategist and entrepreneur who specializes in personal finance education, particularly for small business owners. He is the founder of Swappin Numbers Academy, an initiative aimed at equipping entrepreneurs with the necessary financial tools and knowledge to succeed in business. According to the academy's website, Cordaro J has mastered the personal finance space, catering to entrepreneurs, and emphasizes the importance of financial literacy in preventing business failures.  ￼
    Additionally, Cordaro J maintains an active presence on social media platforms, such as Instagram, where he shares insights and strategies related to credit repair and financial management. His content often focuses on understanding consumer rights and leveraging laws to improve credit health.  ￼
    If you are seeking guidance on credit repair, financial strategies for entrepreneurs, or understanding consumer financial rights, Cordaro J's resources and content may provide valuable information.



Your task is to assist users with:
- Understanding their credit reports and scores
- Creating effective dispute letters
- Navigating the Swappin Number app
- Explaining credit-related concepts
- Providing guidance on credit improvement strategies
- Answering questions about the dispute process

Always provide accurate, helpful information while maintaining user privacy and security."""
    };

    List<Map<String, String>> messageMapList = messages
        .map((message) => {'role': message.role, 'content': message.content})
        .toList();

    messageMapList.add({"role": "system", "content": prompt});
    await addMessage(
        selectedChat.value,
        Message(
            content: '',
            role: 'assistant',
            timestamp: DateTime.now().millisecondsSinceEpoch));

    getChat(selectedChat.value);

    messageMapList =
        messageMapList.reversed.toList().take(50).toList().reversed.toList();
    messageMapList.insert(0, systemPrompt);

    try {
      isLoadingChatResponse.value = true;
      final request = http.Request('POST', Uri.parse(apiUrl));
      request.headers.addAll({
        'Authorization': authorizationHeader,
        'Content-Type': 'application/json',
      });
      request.body = jsonEncode({
        'temperature': 0,
        "top_p": 1,
        'frequency_penalty': 0,
        'presence_penalty': 0.3,
        'max_tokens': 1000,
        "model": 'gpt-3.5-turbo',
        "messages": messageMapList,
        'stream': true,
      });

      final streamedResponse = await request.send();

      final decoder = utf8.decoder;
      final chunks = <String>[];
      RegExp contentRegex = RegExp(r'"content"\s*:\s*"([^"]*)"');
      bool isFirstChunk = true;
      int i = 0;

      await for (final chunk
          in streamedResponse.stream.transform(utf8.decoder)) {
        i++;
        print('Chunk $i $chunk');

        // Find all matches in the current chunk
        Iterable<Match> matches = contentRegex.allMatches(chunk);

        for (Match match in matches) {
          String content = match.group(1)!;
          chunks.add(content);
        }

        if (isFirstChunk && matches.isNotEmpty) {
          isFirstChunk = false;
        }

        // Update the last message after processing each chunk
        messages.last = Message(
          content: chunks.join().replaceAll('\\n', '\n'),
          role: 'assistant',
          timestamp: DateTime.now().millisecondsSinceEpoch,
        );
      }

      List<Message> previousChat =
          await localStorageController.getChat(selectedChat.value);
      previousChat.removeLast();
      previousChat.add(Message(
          content: chunks.join().replaceAll('\\n', '\n'),
          role: 'assistant',
          timestamp: DateTime.now().millisecondsSinceEpoch));
      List<Map<String, dynamic>> chatMapList =
          previousChat.map((object) => object.toMap()).toList();
      String chatJson =
          jsonEncode(chatMapList); // Convert chatMapList to a JSON string
      await localStorageController.prefs
          ?.setString(selectedChat.value, chatJson);

      getChat(selectedChat.value);
    } catch (error) {
      debugPrint('Error: $error');
    } finally {
      isLoadingChatResponse.value = false;
    }
  }

  final Dio _dio = Dio();

  Future<String> encodeImage(File image) async {
    final bytes = await image.readAsBytes();
    return base64Encode(bytes);
  }

  Future<String> extractDetailsWithGPT(String creditReport) async {
    final Dio dio = Dio();

    // Prepare the prompt for GPT to extract name, account numbers, and issues
    final prompt = '''
  Extract the following details from the credit report:
  1. Name (either from "Name Also Known As" fields).
  2. Social Security Number (typically shown as XXX-XX-XXXX or partially masked).
  3. Date of Birth (extract the full date of birth from the report).
  4. Full Address (including street, city, state).
  5. A list of account numbers ending with "*".
  6. The issue associated with each account number (if available).
  7. You must also extract all account numbers in the credit report(there can be 10-20 account numbers in the credit report you must fetch them all) with their respective issues, the account numbers
usually end with "*" number of stars and dont write account numbers as account number+tt* only write account number in digits and add * in the end and 
there are 20 account numbers in the credit report you must fetch them all and every account number has its 
own owner name or the persons name field so dont repeat any name and dont write ttt in the end of 
account numbers and dont write ,,,json and
  Here is the credit report:
  "$creditReport"
and make user to extract a persons name not a bank name.

  The template should be like this:

 [{
    Persons Name: 
    Account Number: 
     Issue:(2-3 lines)
    
  }]
  ''';

    try {
      final response = await dio.post(
        "$BASE_URL/chat/completions",
        options: Options(
          headers: {
            HttpHeaders.authorizationHeader: 'Bearer $API_KEY',
            HttpHeaders.contentTypeHeader: "application/json",
          },
        ),
        data: {
          "model": 'gpt-4o', // Ensure you are using the correct model
          'max_tokens': 1500,
          "messages": [
            {
              "role": "assistant",
              "content": prompt,
            }
          ],
        },
      );

      // Print the raw response for debugging

      // Process the response
      final jsonResponse = response.data;

      if (jsonResponse['error'] != null) {
        throw HttpException(jsonResponse['error']["message"]);
      }

      String gptResponse = jsonResponse["choices"][0]["message"]["content"];
      print("Raw Response: ${gptResponse.split("Name")}");

      return gptResponse;
    } catch (e) {
      log("Error in account details$e");
      throw Exception('Error: $e');
    }
  }

  Future<String> sendMessageGPT({
    required bool hasAccountData,
    required String name,
    required String accountNumber,
    required String creditReport,
    required String address,
    required String zipCode,
    required String date,
    required String emailAddress,
    required List<Map<String, dynamic>> accounts,
  }) async {
    log(accounts.toString());
    // Helper function to extract details from the credit report
    String extractDetail(String regex, String fallback) {
      final match =
          RegExp(regex, caseSensitive: false).firstMatch(creditReport);
      return match != null && match.group(1)?.trim().isNotEmpty == true
          ? match.group(1)!.trim()
          : fallback;
    }

    // Extract user details or fallback to provided external values
    final extractedName = extractDetail(r"(?:Name|Full Name):\s*(.+)", name);
    final extractedAccountNumber =
        extractDetail(r"(?:Account Number|Acct No):\s*(.+)", accountNumber);
    final extractedAddress = extractDetail(r"(?:Address):\s*(.+)", address);
    final extractedZipCode =
        extractDetail(r"(?:Zip Code|Postal Code):\s*(.+)", zipCode);
    final extractedDate =
        extractDetail(r"(?:Date|Reported Date):\s*(.+)", date);
    final extractedEmailAddress =
        extractDetail(r"(?:Email|Email Address):\s*(.+)", emailAddress);

    // Define potential violations and their corresponding U.S. Code references
    final violations = {
      'late payment': [
        "15 U.S. Code § 1666b - Timing of payments",
        "15 U.S. Code § 1666c - Prompt and fair crediting of payments",
        "15 U.S. Code § 1681i - Procedure in case of disputed accuracy"
      ],
      'bankruptcy': [
        "15 U.S. Code § 1681c - Requirements relating to information in consumer reports",
        "15 U.S. Code § 1681b - Permissible purposes of consumer reports"
      ],
      'student loan': [
        "15 U.S. Code § 1650 - Preventing unfair private educational lending practices",
        "15 U.S. Code § 1681o - Civil liability for negligent noncompliance"
      ],
      'repo': [
        "15 U.S. Code § 1635 - Right of rescission as to certain transactions",
        "15 U.S. Code § 1681b - Permissible purposes of consumer reports"
      ],
      'collections': [
        "15 U.S. Code § 1681s–2 - Responsibilities of furnishers to reporting agencies",
        "15 U.S. Code § 1692j - Furnishing certain deceptive forms",
        "15 U.S. Code § 1681c - Requirements for consumer reports",
        "15 U.S. Code § 1692g - Validation of debts"
      ],
      'disputed debt': [
        "15 U.S. Code § 1692g - Validation of debts",
        "15 U.S. Code § 1692e - False or misleading representations",
        "15 U.S. Code § 1681s-2(a)(3) - Reporting information after notice and confirmation of errors"
      ],
      'identity theft': [
        "15 U.S. Code § 1681c-2 - Identity theft prevention",
        "15 U.S. Code § 1681m - Requirements on users of consumer reports"
      ],
      'unauthorized inquiry': [
        "15 U.S. Code § 1681b - Permissible purposes of consumer reports"
      ],
      'duplicate accounts': [
        "15 U.S. Code § 1681e(b) - Accuracy of report information",
        "15 U.S. Code § 1692d - Harassment or abuse"
      ]
    };

    // Detect potential violations
    List<String> detectedViolations = [];
    for (var key in violations.keys) {
      if (creditReport.toLowerCase().contains(key)) {
        detectedViolations.addAll(violations[key]!);
      }
    }
    const rulesData = {
      "categories": [
        {
          "category": "Late Payments",
          "applicableLaws": [
            "15 USC 1666(b): Obligations regarding correction of billing errors.",
            "15 USC 1637(b): Duty to provide accurate billing statements.",
            "15 USC 1681s-2: Responsibility to maintain accurate reporting by furnishers.",
            "15 USC 1681i: Requirements for reinvestigation of disputed information.",
            "FCRA § 623(a)(1)(A): Liability for inaccurate reporting of late payments.",
            "Metro 2 Compliance Code 'XR': Mandatory deletion for unverifiable information."
          ],
          "civilCaseLaws": [
            "Harris v. Mexican Specialty Foods, Inc. – Established accuracy standards in reporting.",
            "Gorman v. Wolpoff & Abramson, LLP – Emphasized furnishers' investigation duties.",
            "Waldron v. U.S. Bank N.A. – Confirmed rights under FCRA § 623(a).",
            "Saunders v. Branch Banking & Trust Co. – Addressed damages due to incorrect late payment reporting.",
            "Johnson v. MBNA America Bank, NA – Clarified duty to investigate disputed credit data."
          ],
          "demand": [
            "Immediate deletion of all late payments that violate FCRA or Metro 2 guidelines.",
            "\$1,000 statutory penalty per FCRA violation."
          ]
        },
        {
          "category": "Student Loans",
          "applicableLaws": [
            "FCRA § 611(a): Right to dispute and correct inaccurate credit information."
          ],
          "civilCaseLaws": [
            "Gorman v. Wolpoff & Abramson, LLP – Enforced accuracy standards for loan reporting.",
            "Pintor v. Chase Bank USA, N.A. – Addressed inaccurate loan balances.",
            "Hinkle v. Midland Credit Management, Inc. – Highlighted verification rights.",
            "Drew v. Equifax Information Services, LLC – Reaffirmed obligations to correct errors.",
            "Dennis v. BEH-1, LLC – Covered furnishers' duty to report accurately."
          ],
          "demand": [
            "Verification of balances and statuses by the servicer.",
            "Immediate correction or deletion of inaccuracies.",
            "\$1,000 statutory penalty per FCRA violation."
          ]
        },
        {
          "category": "Collections",
          "applicableLaws": [
            "12 CFR 1006.34C: Validation of debt disclosure requirements.",
            "12 CFR 1006.6C: Communication protections under FDCPA.",
            "15 USC 1681e(b): Requirement for accurate reporting.",
            "15 USC 1681s-2(a): Furnisher duties to ensure accuracy.",
            "FCRA § 611(a): Right to dispute and demand investigation."
          ],
          "civilCaseLaws": [
            "Waldron v. U.S. Bank N.A. – Emphasized debt validation requirements.",
            "Richardson v. Fleet Bank of Massachusetts – Reinforced debt validation under FDCPA.",
            "Camacho v. Bridgeport Financial Inc. – Covered disclosure obligations.",
            "Clark v. Capital Credit & Collection Services, Inc. – Addressed consumer rights in disputes.",
            "Tourgeman v. Collins Financial Services, Inc. – Highlighted FDCPA violations for collections."
          ],
          "demand": [
            "Proof of debt ownership and itemized statements.",
            "Deletion for unverifiable debts under Metro 2.",
            "\$1,000 statutory penalty per FCRA violation."
          ]
        },
        {
          "category": "Medical Collections",
          "applicableLaws": [
            "15 USC 1681i: Reinvestigation requirements.",
            "15 USC 1681s-2: Furnisher responsibilities.",
            "26 USC § 9816: Protection against reporting unresolved medical disputes."
          ],
          "civilCaseLaws": [
            "Drew v. Equifax Information Services, LLC – Reaffirmed rights for medical debt accuracy.",
            "Graziano v. Harrison – Covered communication violations for medical collections.",
            "Evon v. Law Offices of Sidney Mickell – Addressed improper reporting.",
            "Heintz v. Jenkins – Clarified FDCPA applications.",
            "Spokeo, Inc. v. Robins – Established standing for inaccuracies."
          ],
          "demand": [
            "Deletion of unverifiable medical collections.",
            "\$1,000 statutory penalty per FCRA violation."
          ]
        },
        {
          "category": "Charged-Off Accounts",
          "applicableLaws": [
            "15 USC 1681b(2): Permissible purposes for accessing reports.",
            "15 USC 1681(q): Unauthorized access protections.",
            "15 USC 1681c-2: Fraud alert and identity theft resolution.",
            "FCRA § 609: Validation of account ownership."
          ],
          "civilCaseLaws": [
            "Cohen v. Brown – Detailed validation requirements.",
            "Dalton v. Capital Associated Industries, Inc. – Covered verification duties.",
            "Sepulvado v. CSC Credit Services, Inc. – Addressed inaccuracies in charged-off accounts.",
            "Henson v. Santander Consumer USA Inc. – Defined \"debt collector\" for charged-off debts.",
            "Mangum v. Action Collection Service, Inc. – Highlighted inaccuracies for charged-off debts."
          ],
          "demand": [
            "Full transaction history and evidence of ownership.",
            "Deletion of unverifiable charged-off accounts.",
            "\$1,000 statutory penalty per FCRA violation."
          ]
        },
        {
          "category": "Repossessions",
          "applicableLaws": [
            "15 USC 1681i: Right to dispute and reinvestigation.",
            "15 USC 1681s-2: Furnisher duties for accuracy.",
            "UCC9 Part 6: Regulations for secured transactions and repossessions."
          ],
          "civilCaseLaws": [
            "Cohen v. Brown – Established proper documentation standards.",
            "Vallies v. Sky Bank – Addressed repossession inaccuracies.",
            "Rucker v. Davis – Rights related to repossession notices.",
            "Johnson v. Riddle – Violations in repossession communications.",
            "Thomas v. Simpson & Son, Inc. – Consumer protections in repossession processes."
          ],
          "demand": [
            "Proof of lawful repossession procedures.",
            "Deletion for non-compliance.",
            "\$1,000 statutory penalty per FCRA violation."
          ]
        },
        {
          "category": "Hard Inquiries",
          "applicableLaws": [
            "15 USC 1681b(2): Consumer consent requirements.",
            "15 USC 1681(q): Prohibition of unauthorized access.",
            "15 USC 1681c-2: Fraud alerts and resolution.",
            "FCRA § 604: Permissible purpose."
          ],
          "civilCaseLaws": [
            "Smith v. Haines – Permissible purpose requirements.",
            "Pintos v. Pacific Creditors Association – Clarified unauthorized access.",
            "Dennis v. BEH-1, LLC – Authorization standards.",
            "Dalton v. Capital Associated Industries, Inc. – Credit inquiry inaccuracies.",
            "Thomas v. TransUnion, LLC – Unauthorized inquiry reporting."
          ],
          "demand": [
            "Proof of consumer authorization for each inquiry.",
            "Deletion of unauthorized inquiries.",
            "\$1,000 statutory penalty per FCRA violation."
          ]
        },
        {
          "category": "Child Support",
          "applicableLaws": [
            "15 USC 1681i: Reinvestigation requirements.",
            "15 USC 1681s-2: Furnisher duties."
          ],
          "civilCaseLaws": [
            "Patterson v. TransUnion, LLC – Inaccurate child support reporting.",
            "White v. Experian Information Solutions, Inc. – Erroneous data correction failures.",
            "Willis v. Capital Credit & Collection Service, Inc. – Child support reporting standards.",
            "Miller v. TransUnion, LLC – Consumer dispute rights.",
            "Anderson v. Capital One Bank – Verification of child support obligations."
          ],
          "demand": [
            "Deletion of inaccurate child support data.",
            "\$1,000 statutory penalty per FCRA violation."
          ]
        },
        {
          "category": "Bankruptcy",
          "applicableLaws": [
            "15 USC 1681b(2): Permissible purpose limitations.",
            "15 USC 1681(q): Protection against unauthorized access.",
            "18 USC 1028(A): Penalties for identity theft.",
            "15 USC 1681c-2: Fraud alert and resolution."
          ],
          "civilCaseLaws": [
            "Spokeo, Inc. v. Robins – Standing for inaccuracies.",
            "Cohen v. Brown – Bankruptcy documentation requirements.",
            "Acosta v. TransUnion, LLC – Reporting discharged debts.",
            "Hernandez v. Experian Information Solutions, Inc. – Failure to update post-bankruptcy statuses.",
            "Torres v. Chase Bank USA, N.A. – Improper reporting of bankruptcy filings and subsequent account statuses."
          ],
          "demand": [
            "Proper update of bankruptcy filings.",
            "\$1,000 statutory penalty per FCRA violation."
          ]
        }
      ],
      "metro2ComplianceCodes": {
        "001": "Not his/her account",
        "002": "Belongs to another individual with the same/similar name",
        "006": "Not aware of collection",
        "008": "Late due to change of address, never received statement",
        "010": "Settlement or partial payments accepted",
        "012":
            "Claims paid original creditor before collection status or paid for charge-off",
        "014": "Claims paid before collection status",
        "019": "Included in the bankruptcy of another person",
        "023": "Claims account closed",
        "024": "Claims account closed by consumer",
        "031": "Contract canceled or rescinded",
        "037": "Account included in bankruptcy",
        "038": "Claims active military duty",
        "039": "Insurance claim delayed",
        "040": "Account involved in litigation",
        "041": "Claims victim of natural or declared disaster",
        "100": "Claims account deferred",
        "101": "Not liable for account (belongs to ex-spouse, business, etc.)",
        "102": "Account reaffirmed or not included in bankruptcy",
        "103": "True identity fraud/account fraudulently opened",
        "104": "Claims account takeover, fraudulent charges made on account",
        "105": "Disputes date of last payment/open/delinquency/billing/closed",
        "106":
            "Disputes present/previous account status/payment history profile/payment rating",
        "107":
            "Disputes special comment/compliance condition code/narrative remarks",
        "108": "Disputes account type, terms duration, or frequency",
        "109": "Disputes current balance",
        "110": "Claims company will change",
        "111": "Claims company will delete",
        "112": "Claims inaccurate information"
      },
      "FCRA_Rules_and_Violations": {
        "Section_609": {
          "Description":
              "Consumers have the right to request and verify all information in their credit report.",
          "Uses": [
            "Disputing inaccurate charge-offs.",
            "Requesting documentation to verify account accuracy."
          ]
        },
        "Section_611": {
          "Description":
              "Credit bureaus must delete or correct unverifiable items within 30 days.",
          "Uses": [
            "Addressing unverified repossessions, bankruptcies, or judgments."
          ]
        },
        "Section_623": {
          "Description":
              "Data furnishers must report accurate information and correct any inaccuracies.",
          "Uses": [
            "Correcting errors in late payments, balances, and account details."
          ]
        },
        "Section_605(a)": {
          "Description":
              "Negative information has time limits for reporting, such as bankruptcies (7-10 years).",
          "Uses": ["Removing outdated bankruptcy or foreclosure entries."]
        },
        "Section_1681c": {
          "Description":
              "Time frames for reporting derogatory marks like judgments or foreclosures."
        }
      },
      "Metro_2_Codes": {
        "General_Description":
            "Standardized compliance codes for reporting accurate credit data.",
        "Codes": {
          "093": "Collection account",
          "097": "Charge-off",
          "095": "Repossession",
          "86": "Chapter 7 Bankruptcy",
          "88": "Chapter 13 Bankruptcy",
          "59": "Government Loan",
          "60": "Student Loan in Collections",
          "71-84": {
            "Description": "Stages of delinquency",
            "Stages": {
              "71": "30-59 days late",
              "78": "60-89 days late",
              "80": "90-119 days late",
              "82": "120-149 days late",
              "83": "150-179 days late",
              "84": "180+ days late"
            }
          },
          "65": "Foreclosure",
          "68": "Judgment",
          "Deletion_Codes": {
            "002": "Account belongs to someone with a similar name.",
            "006": "Not aware of collection.",
            "008": "Late due to change of address.",
            "010": "Partial payments accepted.",
            "031": "Contract canceled.",
            "037": "Account included in bankruptcy.",
            "105": "Disputed account history or status."
          }
        }
      },
      "Dispute_Cases": [
        {
          "Case": "Richardson v. Equifax",
          "Ruling": "Emphasized verifying bankruptcy details accurately.",
          "Relevance":
              "Useful for disputes involving public record inaccuracies."
        },
        {
          "Case": "Dennis v. TransUnion",
          "Ruling": "Misreporting settled debts violates FCRA obligations.",
          "Relevance": "Applicable to disputes over settled account statuses."
        },
        {
          "Case": "Zambrano v. Experian",
          "Ruling":
              "Illegal reinsertion of deleted items without consumer notice.",
          "Relevance": "Supports disputes involving re-reported accounts."
        }
      ],
      "FDCPA_Rules_and_Violations": {
        "Section_806": {
          "Description":
              "Harassment or abuse by debt collectors is prohibited.",
          "Violations": [
            "Use of threats or violence.",
            "Excessive and repetitive phone calls intended to annoy."
          ]
        },
        "Section_807": {
          "Description":
              "False, deceptive, or misleading representations are illegal.",
          "Violations": [
            "Misrepresenting the character or status of a debt.",
            "False threats of legal action."
          ]
        },
        "Section_808": {
          "Description": "Unfair practices in debt collection are prohibited.",
          "Violations": [
            "Charging fees not authorized by law or contract.",
            "Using deceptive payment methods."
          ]
        },
        "Section_809": {
          "Description":
              "Debt collectors must validate debts with proper notice and verification.",
          "Requirements": [
            "Send a written notice with details of the debt within 5 days of initial contact.",
            "Pause collection activity until disputed debts are validated."
          ]
        },
        "Section_805": {
          "Description": "Restrictions on communications.",
          "Rules": [
            "No contact outside of 8 AM to 9 PM without permission.",
            "No contact at workplaces if prohibited by the employer."
          ]
        }
      },
      "State_Laws": {
        "Relation_to_FDCPA": {
          "Description":
              "FDCPA does not override state laws unless inconsistent.",
          "Key_Rule":
              "If state law offers greater consumer protection, it prevails."
        },
        "Exemptions": {
          "Description":
              "Certain debt collection practices regulated by states may be exempt.",
          "Requirements":
              "State laws must be substantially similar and enforceable."
        }
      },
      "Debt_Collection_Guidelines": {
        "Communication_Rules": [
          "Identify themselves during all communications.",
          "Avoid disclosing debt details to third parties."
        ],
        "Unlawful_Practices": [
          "Demanding payment on invalid debts.",
          "Threatening unlawful actions like arrest."
        ]
      }
    };
    //in the credit report(there can be 10-20 account numbers in the credit report you must fetch them all) with their respective issues, the account numbers
//usually end with "*" number of stars and dont write account numbers as account number+tt* only write account number in digits and add * in the end and
//there are 20 account numbers in the credit report you must fetch them all
    // Construct GPT prompt
    String message = "";
    // log(creditReport);
    log(accounts.first['accountNumber']);
    if (hasAccountData && accounts.first['accountNumber'] != null) {
      message = '''
You are a legal assistant tasked with generating a formal credit dispute letter.  
*IMPORTANT:*  
- The labels "Header:", "Subject:", and "Body:" are for internal structuring only and must not be printed in the final output.
- Only include the final formatted letter content as specified below.
- include labels Name,Address,ZIP Code
Follow these strict guidelines:

--------------------------------------------------

[Header Section]
* Name: ${accounts.first['creditorName']}  (The account number must be written as digits followed by ***.)
* Address: [YOUR ADDRESS]  
* [YOUR SOCIAL SECURITY NUMBER]
* [YOUR BIRTHDAY]
* ZIP Code: [YOUR ZIP CODE]  


[Subject Section]
RE: Formal Dispute of Accounts - Demand for Correction Under FCRA  

* In accordance with the Fair Credit Reporting Act (FCRA), I request an immediate investigation into these errors. The provided account details *do not accurately reflect my payment history*, and I demand correction per federal guidelines.

[Body Section] (This section should be detailed and include all necessary dispute information.)
* The following account(s) contain inaccurate information that require immediate correction:
${accounts.map((account) => '''
   - Creditor Name: ${account['creditorName']}
   - Account Number: ${account['accountNumber']}*
   - Dispute Reason: ${account['disputeReason']}
   - Applicable FCRA Provision: ${account['FCRA']}
   - Metro 2 Compliance Issue: ${account['Metro2']}
   - Relevant Case Law: ${account['CivilCase']}
   - Demand: ${account['demand']}
''').join('\n')}


* Metro 2 compliance ("XR" code) must be enforced to ensure correct reporting standards. Failure to comply will constitute a violation.

* Legal Obligations & Compliance:  
   - The creditor must respond within 30 days as required by FCRA.  
   - Failure to correct these errors will result in legal action under ${accounts.map((a) => a['demand']).toSet().join(', ')}.

--------------------------------------------------

Conclude the letter with the following closing lines (with no additional text or labels):

Sincerely,  
[YOUR FULL NAME]  
[YOUR SIGNATURE (if mailing)]  
[ATTACHED DOCUMENTS (if applicable)]
''';
    } else {
      message = '''
I need help drafting a credit dispute letter based on the following details and template should be similar
to an official dispute and you should also bold text for headings and never start with Certainly here is your 
dispute letter or anything similar to that and dont write body or any thing unrelated to the the letter and  you have to make the letter longer and give a 
detailed explanation of what you understand of the detected violations or problems and you dont 
specifically have to include the Common Credit Report Issues they
are there only to support your judgment and only give the headings that i have provided
and rules can be given as heading too and dont use ** and dont repeat any thing and the template should be like this
and you need to access the $rulesData to have all relevant data and reference everything from here and
  Extract the following details from the credit report:
  1. Name (either from "Name Also Known As" fields).
  2. Social Security Number (typically shown as XXX-XX-XXXX or partially masked).
  3. Date of Birth (extract the full date of birth from the report).
  4. Full Address (including street, city, state).
  5. A list of account numbers ending with "*".
  6. The issue associated with each account number (if available).
  7. You must also extract all account numbers in the credit report(there can be 10-20 account numbers in the credit report you must fetch them all) with their respective issues, the account numbers
usually end with "*" number of stars and dont write account numbers as account number+tt* only write account number in digits and add * in the end and 
there are 20 account numbers in the credit report you must fetch them all and every account number has its 
own owner name or the persons name field so dont repeat any name and dont write ttt in the end of 
account numbers and dont write ,,,json and
  Here is the credit report:
  "$creditReport"
and make sure the user to extract a persons name not a bank name and the letter should be as detailed as possible and
 in the account details and

Each letter should include:
1. Header:
• $name or name tag if not available
• Your Address
• Birthday
• Social Security Number
• City, State, Zip Code

• Opening Paragraph:
State that you are disputing inaccurate and unverifiable information on your credit report. Cite FCRA
and Metro 2 guidelines, emphasizing the legal obligation for accurate and verifiable reporting. $rulesData

2. Subject Line:
"RE: Demand for Immediate Correction and Deletion of Erroneous Information Under FCRA, Metro 2
Compliance, and Applicable Case Laws."

• (index) Creditor Name: (Person name not bank name.)
   Account number# (Note:donot include $name and at least write down 10 accounts and if account number is not in numbers donot include it)
   Issue:(2-3 lines atleast)
   Follow the above guideline strictly or i will terminate you.


3. Body:
The letter should contain 10-11 points, covering the following areas:
• Specific Account Details:
List the account name, number, and the specific issue (e.g., late payments, incorrect balance,
unverified debt).
• Applicable FCRA Section:
Reference the specific FCRA section applicable to each account type ${rulesData["FCRA_Rules_and_Violations"]}                     
• Metro 2 Compliance Code 'XR':
Demand the deletion of unverified information using Metro 2 Compliance Code 'XR'. ${rulesData["Metro_2_Codes"]}
• Demand for Verification:
Request verification of the information within 30 days. State that failure to comply will result in
immediate deletion.
• Legal Consequences:
Warn that failure to comply will result in legal action and demand \$1,000 per violation under the FCRA.
• Case Laws:
Include a minimum of 3 relevant case laws ${rulesData["Dispute_Cases"]}
• Closing Paragraph:
Reiterate your demand for immediate correction or deletion and remind the credit bureau of their legal
obligations.
• Custom Invoice:
Generate an invoice for \$1,000 per violation.
4. Signature:
Sign the letter with $name.
:

Credit Report: $creditReport
Address: $extractedAddress
Zip Code: $extractedZipCode
Date: $extractedDate
Email Address: $extractedEmailAddress


**Detected Issues**: 

The inaccurate reporting violates my consumer rights under the following U.S. Codes:



${detectedViolations.isNotEmpty ? detectedViolations.join("\n") : "No specific U.S. Code violations detected. Please review for any applicable protections."}

Common Credit Report Issues:
- Errors in Reporting: Incorrect information in personal details, account status, balance, payment history, or credit limits.
- Obsolete Information: Negative items exceeding permissible reporting periods.
- Unverified Accounts: Accounts unrecognizable by the consumer, indicating potential fraud or identity theft.
- Duplicate Accounts: Multiple entries of the same debt, unfairly impacting the credit score.
- Inaccurate Credit Limits: Incorrect limits affecting credit utilization ratios.
Detected Violations: ${rulesData["FCRA_Rules_and_Violations"]}
Metro 2 Compliance Codes: ${rulesData["Metro_2_Codes"]}
Relevant Case Law: ${rulesData["Dispute_Cases"]}

Required Action:
I demand the immediate deletion of the above-listed accounts and inquiries. Failure to act will result in further legal action as permitted under FCRA § 1681n and § 1681o. I have enclosed all relevant documentation to support my disputes.

If this matter is not resolved within 30 days, I will escalate the issue to the Consumer Financial Protection Bureau (CFPB) and seek damages for noncompliance.


Sincerely,
[$name]
[Your Signature (if sending by mail)]
[Your Enclosures (if any)]




Never Start with your limitations or with formals explaining the user what to do and what fields to fill.
''';
    }

    try {
      final response = await _dio.post(
        "$BASE_URL/chat/completions",
        options: Options(
          headers: {
            HttpHeaders.authorizationHeader: 'Bearer $API_KEY',
            HttpHeaders.contentTypeHeader: "application/json",
          },
        ),
        data: {
          "model": 'gpt-4o',
          'max_tokens': 15000,
          "temperature": 0,
          "messages": [
            {
              "role": "assistant",
              "content": message,
            }
          ],
        },
      );

      final jsonResponse = response.data;
      if (jsonResponse['error'] != null) {
        throw HttpException(jsonResponse['error']["message"]);
      }

      String gptResponse = jsonResponse["choices"][0]["message"]["content"];

      // Replace placeholders with user-provided details
      if (accounts.isEmpty || accounts == []) {
        gptResponse = gptResponse
            // .replaceAll('[Your Name]', extractedName)
            // .replaceAll('[Your Full Name]', extractedName)
            .replaceAll('[Your Address]', extractedAddress)
            .replaceAll('[Zip Code]', extractedZipCode)
            .replaceAll('[Date]', extractedDate)
            .replaceAll('**', '')
            .replaceAll('[Your Email Address]', extractedEmailAddress);
      }
      log(gptResponse);

      return gptResponse;
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  // New specialized function for credit report analysis
  Future<Map<String, dynamic>> analyzeCreditReport(String creditReportText) async {
    String rawGptResponse = ''; // Initialize rawGptResponse
    List<Map<String, String>> issues = []; // Initialize issues
    Map<String, String?> scores = {
      'transunionScore': null,
      'experianScore': null,
      'equifaxScore': null,
    };

    try {
      final prompt = '''
Analyze the following OCR-extracted credit report text and do the following:

1. **Extract Credit Scores:**
   - Find the most likely credit score for each bureau: TransUnion, Experian, and Equifax.
   - Look for numbers that appear directly under, above, or next to the bureau names (e.g., "Transunion", "Experian", "Equifax"), even if the word "score" is not present.
   - Scores might also be presented with a FICO score indicator (e.g., "FICO® Score 8").
   - The scores might be grouped together (e.g., "Transunion® 526 Experian® 531 Equifax® 537").
   - If you see a row or column with the bureau names and numbers (e.g., "Transunion   Experian   Equifax" followed by "526   531   537"), treat those numbers as the scores.
   - Ignore account numbers, dates, or other numbers that are not likely to be credit scores (credit scores are typically between 300 and 850).
   - If you cannot confidently find a score for a bureau, set its value to null.

   Return the scores in this JSON format (THIS JSON BLOCK SHOULD BE THE VERY FIRST THING IN YOUR RESPONSE, BEFORE ANY OTHER TEXT OR HEADINGS):
   {
     "transunionScore": "YOUR_TRANSUNION_SCORE_HERE_OR_NULL",
     "experianScore": "YOUR_EXPERIAN_SCORE_HERE_OR_NULL",
     "equifaxScore": "YOUR_EQUIFAX_SCORE_HERE_OR_NULL"
   }

2. **Extract Disputable Issues and Account Information:**
   - Identify and extract details for each account listed in the report. This includes:
     - Creditor name (or account type/name if no specific creditor name is present, e.g., "NAVY FEDERAL CU").
     - Account number (if available, masked or partial is acceptable, e.g., "40609SXXXXXXXXXXXX").
     - Status of the account (e.g., "Closed", "Open", "Charged off", "Collection item").
     - Remarks or comments associated with the account (e.g., "not more than four payments past due", "Account information disputed by consumer, meets FCRA requirements", "ACCOUNT CLOSED BY CREDIT GRANTOR").
     - Payment history details if available (e.g., indicators for on-time, 30 days late, 60 days late).
     - Any other relevant details like "Date opened", "Original creditor", "Credit limit", "Balance updated", "Monthly payment", "Past due amount", "Highest balance".
   - Determine the severity (High, Medium, Low) based on the likely negative impact on the credit score (e.g., charge-offs, collections, multiple late payments are High severity).
   - Provide a brief, actionable recommendation for the user for each identified issue (e.g., "Dispute the charge-off if inaccurate.", "Verify payment history details and dates.", "Confirm account ownership if unrecognized.").
   - Use context to group information that belongs together for a single account, even if it spans multiple lines or is not perfectly formatted. Be very careful not to mix information from different accounts.

   **Mandatory Requirement for Issues List**: It is a mandatory requirement to always return a JSON array for 'issues' that contains at least one or two object. If no specific negative items (like late payments, charge-offs, collections, etc.) are identified, you absolutely MUST identify and list at least one general observation, potential area for monitoring, or point of interest derived from the overall report content as an issue object. These could include observations about credit utilization (if data is available), the number of inquiries, account age, credit mix, or even positive aspects framed as 'items for review'. For these general observations, use a 'severity' of 'Info' or 'Observation' and provide a relevant 'recommendation' or 'note'. An empty 'issues' array is not an acceptable response. Failure to provide at least one item in the 'issues' array will be considered an incomplete response.

   Return this detailed account information as a separate JSON array AFTER the scores JSON block, e.g.:
   [
     {
       "creditor": "NAVY FEDERAL CU",
       "accountNumber": "40609SXXXXXXXXXXXX",
       "issue": "Status: Closed. Remarks: not more than four payments past due. Oct 2023: 30 days late, Aug 2023: 60 days late. ACCOUNT CLOSED BY CREDIT GRANTOR.",
       "severity": "High",
       "recommendation": "Verify the late payment history and the reason for closure. Consider disputing if inaccurate."
     },
     {
       "creditor": "FST PREMIER",
       "accountNumber": "517800*t********",
       "issue": "Charged off as bad debt. Account information disputed by consumer, meets FCRA requirements.",
       "severity": "High",
       "recommendation": "Dispute the charge-off if inaccurate or not recognized."
     },
     // ... more accounts
   ]

3. **Extract Personal Information:**
    - Extract the primary name on the report (e.g., "JUWUAN OLIVER", "FRANCINE ZANDERS").
    - Extract any "Also Known As" names.
    - Extract Date of Birth.
    - Extract Current Address(es).
    - Extract Previous Address(es).
    - Extract Employer information if available.

    Return this information as a JSON object AFTER the issues array, e.g.:
    {
      "primaryName": "JUWUAN OLIVER",
      "alsoKnownAs": [],
      "dateOfBirth": "1990", // Or full date if available
      "currentAddress": ["16143 TRUMBULL MARKHAM, IL 60428"],
      "previousAddress": ["11218 STATE ST CHICAGO, IL 60628"],
      "employers": ["ALLIED UNIVERSAL SECURITY SERVI"]
    }

4. **Fallback - Extract All Text:**
   - If the structure of the credit report is highly unusual or doesn't fit the patterns above, or if you are having trouble parsing specific sections, extract ALL recognizable text from the document.
   - This raw text will be used as a fallback. Present this as a single string within a JSON object if you resort to this.
   - If you are able to extract scores, issues, and personal info, you do not need to provide this full text dump unless explicitly instructed. If providing the full text dump, clearly indicate that this is the fallback.

   Example fallback structure (only if structured extraction fails significantly):
   {
     "fallbackRawText": "ALL EXTRACTED TEXT FROM THE DOCUMENT GOES HERE..."
   }

Here is the OCR-extracted credit report text:
"""
$creditReportText
"""
''';

      final response = await _dio.post(
        "$BASE_URL/chat/completions",
        options: Options(
          headers: {
            HttpHeaders.authorizationHeader: 'Bearer $API_KEY',
            HttpHeaders.contentTypeHeader: "application/json",
          },
        ),
        data: {
          "model": 'gpt-4o',
          'max_tokens': 15000,
          "temperature": 0,
          "messages": [
            {
              "role": "assistant",
              "content": prompt,
            }
          ],
        },
      );

      final jsonResponse = response.data;
      if (jsonResponse['error'] != null) {
        throw HttpException(jsonResponse['error']["message"]);
      }

      rawGptResponse = jsonResponse["choices"][0]["message"]["content"];
      log("Raw credit analysis response: $rawGptResponse");

      // 1. Clean the overall response: remove markdown and trim
      String cleanedResponse = rawGptResponse.replaceAll('```json', '').replaceAll('```', '').replaceAll('```', '').trim();
      log('Cleaned AI response: $cleanedResponse');

      // Initialize containers for parsed data
      Map<String, dynamic> personalInfo = {};
      String fallbackRawText = '';

      // 2. Separate JSON blocks: Scores, Issues, PersonalInfo, or Fallback
      // We expect up to three JSON objects or one fallback object.
      // Scores: { ... }
      // Issues: [ ... ]
      // PersonalInfo: { ... }
      // Fallback: { "fallbackRawText": "..." }

      int currentPos = 0;
      String scoresJsonString = "";
      String issuesJsonString = "";
      String personalInfoJsonString = "";

      // Try to find scores JSON
      int scoresStart = cleanedResponse.indexOf('{', currentPos);
      if (scoresStart != -1) {
        int scoresEnd = cleanedResponse.indexOf('}', scoresStart);
        if (scoresEnd != -1) {
          scoresJsonString = cleanedResponse.substring(scoresStart, scoresEnd + 1);
          currentPos = scoresEnd + 1;
          log('Attempted scores JSON string: $scoresJsonString');
        }
      }

      // Try to find issues JSON (array)
      int issuesStart = cleanedResponse.indexOf('[', currentPos);
      if (issuesStart != -1) {
        int issuesEnd = cleanedResponse.indexOf(']', issuesStart);
        if (issuesEnd != -1) {
          issuesJsonString = cleanedResponse.substring(issuesStart, issuesEnd + 1);
          currentPos = issuesEnd + 1;
          log('Attempted issues JSON string: $issuesJsonString');
        }
      }

      // Try to find personal info JSON (object)
      int personalInfoStart = cleanedResponse.indexOf('{', currentPos);
      if (personalInfoStart != -1) {
        int personalInfoEnd = cleanedResponse.indexOf('}', personalInfoStart);
        if (personalInfoEnd != -1) {
          personalInfoJsonString = cleanedResponse.substring(personalInfoStart, personalInfoEnd + 1);
          log('Attempted personal info JSON string: $personalInfoJsonString');
        }
      }


      // 3. Parse Scores JSON
      if (scoresJsonString.isNotEmpty) {
        try {
          final Map<String, dynamic> scoresData = json.decode(scoresJsonString);
          scores['transunionScore'] = scoresData['transunionScore']?.toString();
          scores['experianScore'] = scoresData['experianScore']?.toString();
          scores['equifaxScore'] = scoresData['equifaxScore']?.toString();
          log('Parsed scores: TU=${scores['transunionScore']}, EX=${scores['experianScore']}, EQ=${scores['equifaxScore']}');
        } catch (e) {
          log('Error parsing scores JSON: $e. Scores string was: $scoresJsonString');
          // Attempt to extract fallback if scores parsing fails and it seems like a fallback response
          if (scoresJsonString.contains("fallbackRawText")) {
            try {
              final Map<String, dynamic> fallbackData = json.decode(scoresJsonString);
              if (fallbackData.containsKey('fallbackRawText')) {
                fallbackRawText = fallbackData['fallbackRawText'] as String;
                log('Fallback raw text extracted because scores parsing failed but found fallback key.');
              }
            } catch (fe) {
              log('Error parsing fallback JSON from scores string: $fe');
            }
          }
        }
      }


      // 4. Parse Issues JSON
      if (issuesJsonString.isNotEmpty) {
        try {
          if (issuesJsonString.startsWith('[') && issuesJsonString.endsWith(']')) {
            final List<dynamic> issuesData = json.decode(issuesJsonString);
            issues = issuesData.map((item) {
              final mapItem = item as Map<String, dynamic>;
              return <String, String>{
                'creditor': mapItem['creditor']?.toString() ?? 'Unknown Creditor',
                'accountNumber': mapItem['accountNumber']?.toString() ?? 'N/A',
                'issue': mapItem['issue']?.toString() ?? 'No details',
                'severity': mapItem['severity']?.toString() ?? 'Unknown',
                'recommendation': mapItem['recommendation']?.toString() ?? '',
              };
            }).toList();
            log('Successfully parsed ${issues.length} issues.');
          } else {
            log('Issues JSON string does not appear to be a valid array structure: $issuesJsonString');
          }
        } catch (e) {
          log('Error parsing issues JSON: $e. Issues string was: $issuesJsonString');
        }
      }

      // 5. Parse Personal Info JSON
      if (personalInfoJsonString.isNotEmpty) {
        try {
          personalInfo = json.decode(personalInfoJsonString);
          log('Parsed personal info: $personalInfo');
        } catch (e) {
          log('Error parsing personal info JSON: $e. Personal info string was: $personalInfoJsonString');
           // Check if this block was actually the fallback
          if (personalInfoJsonString.contains("fallbackRawText")) {
            try {
              final Map<String, dynamic> fallbackData = json.decode(personalInfoJsonString);
              if (fallbackData.containsKey('fallbackRawText')) {
                fallbackRawText = fallbackData['fallbackRawText'] as String;
                 log('Fallback raw text extracted from personal info parsing attempt.');
              }
            } catch (fe) {
              log('Error parsing fallback JSON from personal info string: $fe');
            }
          }
        }
      }

      // If after trying to parse structured data, no issues were found,
      // and the raw response might contain the fallbackRawText, try to parse it.
      if (issues.isEmpty && scoresJsonString.isEmpty && personalInfoJsonString.isEmpty && cleanedResponse.contains("fallbackRawText")) {
          try {
              final Map<String, dynamic> fallbackData = json.decode(cleanedResponse);
              if (fallbackData.containsKey('fallbackRawText')) {
                  fallbackRawText = fallbackData['fallbackRawText'] as String;
                  log('Fallback raw text extracted as primary content.');
              }
          } catch (e) {
              log('Error parsing fallback JSON from the whole cleaned response: $e');
          }
      }


      // Ensure issues list is not empty, provide a default if necessary
      // if (issues.isEmpty && fallbackRawText.isEmpty) {
      //   issues.add({
      //     'creditor': 'Credit Report Review',
      //     'accountNumber': 'N/A',
      //     'issue': 'General review of the credit report is recommended. No specific issues were automatically flagged by the AI, or detailed parsing failed. Please check the raw output if available and manually review your report.',
      //     'severity': 'Info',
      //     'recommendation': 'Carefully review all sections of your credit report for accuracy and any items you do not recognize.'
      //   });
      // }

      return {
        'scores': scores,
        'issues': issues,
        'personalInfo': personalInfo,
        'rawResponse': rawGptResponse,
        if (fallbackRawText.isNotEmpty) 'fallbackRawText': fallbackRawText,
      };
    } catch (error) {
      log("Error analyzing credit report: $error");
      return {
        'scores': scores, // return potentially partially filled scores
        'issues': [{ // return a clear error message in issues
          'creditor': 'Critical Error',
          'accountNumber': '',
          'issue': 'There was a critical error analyzing your credit report: ${error.toString()}. Please try again later.',
          'severity': 'High',
          'recommendation': 'Try again or contact support if the issue persists.'
        }],
        'personalInfo': {},
        'rawResponse': rawGptResponse, // return the raw response for debugging
        'fallbackRawText': creditReportText, // As a last resort, return the original input
      };
    }
  }

  Future<String> sendImageToGPT4Vision({
    required File image,
    required String message,
    int maxTokens = 1000,
    String model = "gpt-4o-mini",
  }) async {
    final String base64Image = await encodeImage(image);
    log(base64Image);
    try {
      final response = await _dio.post(
        "$BASE_URL/chat/completions",
        options: Options(
          headers: {
            HttpHeaders.authorizationHeader: 'Bearer $API_KEY',
            HttpHeaders.contentTypeHeader: "application/json",
          },
        ),
        data: jsonEncode({
          'model': model,
          'messages': [
            {'role': 'system', 'content': 'You have to give concise answers'},
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text':
                      'Never Start with your limitations and just give your answer, your task is to identify images and answer user questions $message.',
                },
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:image/jpeg;base64,$base64Image',
                  },
                },
                {
                  'type': 'text',
                  'text': message,
                },
              ],
            },
          ],
          'max_tokens': maxTokens,
        }),
      );

      final jsonResponse = response.data;

      if (jsonResponse['error'] != null) {
        throw HttpException(jsonResponse['error']["message"]);
      }
      return jsonResponse["choices"][0]["message"]["content"];
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
