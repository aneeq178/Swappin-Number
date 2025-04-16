import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/constants/colors.dart';
import '../controller/local_storage_controller.dart';
import '../model/message_model.dart';
import '../controller/chat_controller.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/modal_bottom_sheet.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _containerKey = GlobalKey();
  final ChatController chatController = Get.put(ChatController());
  final LocalStorageController localStorageController =
      Get.put(LocalStorageController());

  final TextEditingController textFieldController = TextEditingController();

  double _containerHeight = 0.0;
  RxBool darkMode = false.obs;

  RxBool loading = false.obs;
  File? _image;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Function to pick an image from the gallery
  Future<void> _chooseImageFromGallery() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      setState(() {
        _image = File(pickedImage.path);
      });
      Navigator.of(context).pop();
    }
  }

  // Function to pick an image from the camera
  Future<void> _chooseImageFromCamera() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedImage != null) {
      setState(() {
        _image = File(pickedImage.path);
      });
      Navigator.of(context).pop();
    }
  }

  @override
  void initState() {
    _scrollController.addListener(_scrollListener);
    darkMode.value = localStorageController.getDarkMode();
    super.initState();
  }

  @override
  void dispose() {
    // Dispose the ScrollController when the widget is disposed
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (FocusScope.of(context).hasFocus) {
      // Unfocus the current focus when scrolling starts
      FocusScope.of(context).unfocus();
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pick from Gallery'),
                onTap: _chooseImageFromGallery,
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: _chooseImageFromCamera,
              ),
            ],
          ),
        );
      },
    );
  }

  void updateContainerHeight() {
    final RenderBox? containerBox =
        _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (containerBox != null) {
      print(_containerHeight);
      _containerHeight = containerBox.size.height;
    }
  }

  List<String> prompts = [
    'What is the current price of Bitcoin?',
    'What is the current price of Ethereum?',
    'What is the current price of other cryptocurrencies?',
  ];

  @override
  Widget build(BuildContext context) {
    String? selectedPrompt = '';
    final windowSizeController = MediaQuery.of(context).size;
    // final themeChange = Provider.of<DarkThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: Get.isDarkMode ? Colors.white : Colors.black,
        ),
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: const Icon(Icons.arrow_back)),
        // title:  Text('Discover', style: Theme.of(context).textTheme.headlineMedium),
      ),
      // drawer: const CustomDrawer(),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SizedBox(
          height: 1.sh,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // SizedBox(height: MediaQuery.of(context).size.height * 0.01),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
                  decoration:
                      BoxDecoration(borderRadius: BorderRadius.circular(10)),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Image.asset('assets/images/rebort.png', width: 48.w),

                          // SizedBox(
                          //     width: MediaQuery.of(context).size.width * 0.5),
                          IconButton(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                builder: (context) => const CustomModalSheet(),
                              );
                            },
                            icon: const Icon(
                              Icons.watch_later_outlined,
                            ),
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                          ),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      SizedBox(
                        height: 0.75.sh,
                        width: MediaQuery.of(context).size.width,
                        child: LayoutBuilder(builder:
                            (BuildContext context, BoxConstraints constraints) {
                          return Obx(
                              () => chatController.selectedChat.value == ''
                                  ? const Center(
                                      child: Text(
                                          'Select a chat to start from recent'),
                                    )
                                  : SizedBox(
                                      width: 1.sw,
                                      height: 1.sh,
                                      child: Column(
                                        children: [
                                          Obx(
                                            () => Expanded(
                                                child: ListView.builder(
                                                    shrinkWrap: true,
                                                    reverse: true,
                                                    controller:
                                                        _scrollController,
                                                    itemCount: chatController
                                                        .messages.length,
                                                    itemBuilder:
                                                        (BuildContext context,
                                                            int index) {
                                                      if (chatController
                                                              .messages[chatController
                                                                      .messages
                                                                      .length -
                                                                  1 -
                                                                  index]
                                                              .role ==
                                                          'user') {
                                                        return GestureDetector(
                                                          onLongPress: () {
                                                            _showReportBottomSheet(
                                                                context, index);
                                                          },
                                                          child: Align(
                                                            alignment: Alignment
                                                                .bottomRight,
                                                            child: Container(
                                                              margin: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          5.w,
                                                                      vertical:
                                                                          5.h),
                                                              decoration: BoxDecoration(
                                                                  color: const Color(
                                                                      0xFFB6CBFF),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10)),
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(15
                                                                          .sp),
                                                              constraints:
                                                                  BoxConstraints(
                                                                      maxWidth:
                                                                          windowSizeController.width *
                                                                              0.7),
                                                              child:
                                                                  SelectableText(
                                                                chatController
                                                                    .messages[chatController
                                                                            .messages
                                                                            .length -
                                                                        1 -
                                                                        index]
                                                                    .content,
                                                                style: const TextStyle(
                                                                    color: AppColors
                                                                        .neutralText),
                                                                onTap: () {
                                                                  // Clear any text selection
                                                                  const selection =
                                                                      TextSelection.collapsed(
                                                                          offset:
                                                                              0);
                                                                  final renderEditable =
                                                                      context.findRenderObject()
                                                                          as RenderEditable?;
                                                                  renderEditable
                                                                          ?.selection =
                                                                      selection;
                                                                },
                                                                contextMenuBuilder:
                                                                    (context,
                                                                        editableTextState) {
                                                                  return AdaptiveTextSelectionToolbar(
                                                                    anchors:
                                                                        editableTextState
                                                                            .contextMenuAnchors,
                                                                    children: [
                                                                      // Add Report option to context menu
                                                                      MaterialButton(
                                                                        child: const Text(
                                                                            'Report'),
                                                                        onPressed:
                                                                            () {
                                                                          _showReportBottomSheet(
                                                                              context,
                                                                              index);
                                                                        },
                                                                      ),
                                                                      // Add Copy option
                                                                      MaterialButton(
                                                                        child: const Text(
                                                                            'Copy'),
                                                                        onPressed:
                                                                            () {
                                                                          final text = editableTextState
                                                                              .textEditingValue
                                                                              .selection
                                                                              .textInside(
                                                                            editableTextState.textEditingValue.text,
                                                                          );
                                                                          Clipboard.setData(
                                                                              ClipboardData(text: text));
                                                                          // Fluttertoast.showToast(
                                                                          //     msg: "Copied to clipboard");
                                                                        },
                                                                      ),
                                                                    ],
                                                                  );
                                                                },
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      } else {
                                                        return GestureDetector(
                                                          onLongPress: () {
                                                            _showReportBottomSheet(
                                                                context, index);
                                                          },
                                                          child: Align(
                                                            alignment: Alignment
                                                                .bottomLeft,
                                                            child: Container(
                                                              margin: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          5.w,
                                                                      vertical:
                                                                          5.h),
                                                              decoration:
                                                                  BoxDecoration(
                                                                      color: Theme.of(context).brightness ==
                                                                              Brightness
                                                                                  .dark
                                                                          ? Colors
                                                                              .white
                                                                          : Colors
                                                                              .white,
                                                                      border:
                                                                          Border
                                                                              .all(
                                                                        color: Colors
                                                                            .grey
                                                                            .shade300,
                                                                        width:
                                                                            1.0,
                                                                      ),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              10)),
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(15
                                                                          .sp),
                                                              constraints:
                                                                  BoxConstraints(
                                                                      maxWidth:
                                                                          windowSizeController.width *
                                                                              0.9),
                                                              child: Column(
                                                                children: [
                                                                  Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .centerRight,
                                                                    child:
                                                                        GestureDetector(
                                                                      onTap:
                                                                          () {
                                                                        Clipboard.setData(ClipboardData(text: chatController.messages[chatController.messages.length - 1 - index].content))
                                                                            .then((_) {
                                                                          // Fluttertoast.showToast(
                                                                          //     msg: "Copied to clipboard");
                                                                        });
                                                                      },
                                                                      child:
                                                                          const Icon(
                                                                        Icons
                                                                            .copy,
                                                                        size:
                                                                            15,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                    height: 10,
                                                                  ),
                                                                  SelectableText(
                                                                    chatController
                                                                        .messages[chatController.messages.length -
                                                                            1 -
                                                                            index]
                                                                        .content,
                                                                    style: const TextStyle(
                                                                        color: AppColors
                                                                            .neutralText),
                                                                    onTap: () {
                                                                      // Clear any text selection
                                                                      const selection =
                                                                          TextSelection.collapsed(
                                                                              offset: 0);
                                                                      final renderEditable =
                                                                          context.findRenderObject()
                                                                              as RenderEditable?;
                                                                      renderEditable
                                                                              ?.selection =
                                                                          selection;
                                                                    },
                                                                    contextMenuBuilder:
                                                                        (context,
                                                                            editableTextState) {
                                                                      return AdaptiveTextSelectionToolbar(
                                                                        anchors:
                                                                            editableTextState.contextMenuAnchors,
                                                                        children: [
                                                                          // Add Report option to context menu
                                                                          MaterialButton(
                                                                            child:
                                                                                const Text('Report'),
                                                                            onPressed:
                                                                                () {
                                                                              _showReportBottomSheet(context, index);
                                                                            },
                                                                          ),
                                                                          // Add Copy option
                                                                          MaterialButton(
                                                                            child:
                                                                                const Text('Copy'),
                                                                            onPressed:
                                                                                () {
                                                                              final text = editableTextState.textEditingValue.selection.textInside(
                                                                                editableTextState.textEditingValue.text,
                                                                              );
                                                                              Clipboard.setData(ClipboardData(text: text));
                                                                              // Fluttertoast.showToast(msg: "Copied to clipboard");
                                                                            },
                                                                          ),
                                                                        ],
                                                                      );
                                                                    },
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    })),
                                          ),
                                          SizedBox(height: 50.h),
                                          Container(
                                            width: 1.sw,
                                            height: 48.h,
                                            padding: EdgeInsets.all(5.r),
                                            decoration: BoxDecoration(
                                                color: const Color(0xFFF5F5F5),
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(20.r)),
                                                border: Border.all(
                                                    width: 1.w,
                                                    color: const Color(0xFFF5F5F5))),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                //  const  Icon(
                                                //     Icons.attach_file,
                                                //     color: Colors.black,
                                                //   ),
                                                // SizedBox(
                                                //   width: 1.w,
                                                // ),
                                                SizedBox(
                                                  width: 0.5.sw,
                                                  height: 48.h,
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: TextField(
                                                      maxLines: 1,
                                                      controller:
                                                          textFieldController,
                                                      decoration: const InputDecoration(
                                                          border:
                                                              InputBorder.none,
                                                          hintText:
                                                              'Write a Message',
                                                          hintStyle: TextStyle(
                                                              color: AppColors
                                                                  .neutralText)),
                                                    ),
                                                  ),
                                                ),
                                                Obx(
                                                  () => loading.value
                                                      ? const CustomLoadingIndicator(
                                                          size: 20)
                                                      : Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        15),
                                                          ),
                                                          child:
                                                              GestureDetector(
                                                                  onTap:
                                                                      () async {
                                                                    loading.value =
                                                                        true;
                                                                    String
                                                                        prompt =
                                                                        textFieldController
                                                                            .text;
                                                                    await chatController.addMessage(
                                                                        chatController
                                                                            .selectedChat
                                                                            .value,
                                                                        Message(
                                                                            content:
                                                                                prompt,
                                                                            role:
                                                                                'user',
                                                                            timestamp:
                                                                                DateTime.now().millisecondsSinceEpoch));
                                                                    textFieldController
                                                                        .clear();
                                                                    chatController
                                                                        .getChat(
                                                                      chatController
                                                                          .selectedChat
                                                                          .value,
                                                                    );
                                                                    await chatController
                                                                        .generateResponse(
                                                                            prompt);
                                                                    loading.value =
                                                                        false;
                                                                  },
                                                                  child: Image
                                                                      .asset(
                                                                          'assets/images/send_chat.png')),
                                                        ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ));
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showReportBottomSheet(BuildContext context, int index) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.report_problem),
                title: const Text('Report Message'),
                onTap: () {
                  Navigator.pop(context);
                  _showReportDialog(context, index);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _reportMessage(int index, String reason) async {
    try {
      final message =
          chatController.messages[chatController.messages.length - 1 - index];

      await _firestore.collection('reportedMessages').add({
        'messageContent': message.content,
        'messageRole': message.role,
        'messageTimestamp': message.timestamp,
        'reportReason': reason,
        'reportedAt': DateTime.now().millisecondsSinceEpoch,
        'chatId': chatController.selectedChat.value,
        'reportStatus': 'pending', // Can be 'pending', 'reviewed', 'resolved'
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message reported successfully'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to report message: ${e.toString()}'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showReportDialog(BuildContext context, int index) {
    final List<String> reportReasons = [
      'Inappropriate content',
      'Harassment',
      'Spam',
      'False information',
      'Hate speech',
      'Other'
    ];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Report Message'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: reportReasons.length,
              itemBuilder: (context, reasonIndex) {
                return ListTile(
                  title: Text(reportReasons[reasonIndex]),
                  onTap: () async {
                    Navigator.pop(context);
                    await _reportMessage(index, reportReasons[reasonIndex]);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}
