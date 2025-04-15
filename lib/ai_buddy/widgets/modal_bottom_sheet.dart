import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controller/chat_controller.dart';

class CustomModalSheet extends StatefulWidget {
  const CustomModalSheet({super.key});

  @override
  State<CustomModalSheet> createState() => _CustomModalSheetState();
}

class _CustomModalSheetState extends State<CustomModalSheet> {
  final ChatController chatController = Get.put(ChatController());

  @override
  void initState() {
    super.initState();
    chatController.getPreviousChat();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30.sp),
              topRight: Radius.circular(30.sp)),
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.black
              : Colors.white,
        ),
        child: Padding(
          padding: EdgeInsets.all(8.0.sp),
          child: Column(
            children: [
              SizedBox(height: 20.h),
              Text(
                'CHAT HISTORY',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(5.0.sp),
                  child: ListView(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    children: [
                      ListTile(
                        tileColor:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                        contentPadding:
                            EdgeInsets.only(left: 15.w, right: 33.w),
                        onTap: () {
                          if (chatController.previousChat.isEmpty) {
                            chatController.addMessage('chat0', null);
                            chatController.previousChat.add('chat0');
                          } else {
                            String lastKey = chatController.previousChat().last;
                            int intValue = int.parse(lastKey.substring(4)) + 1;
                            chatController.addMessage('chat$intValue', null);
                            chatController.previousChat.add('chat$intValue');
                          }
                        },
                        title: const Text('Add new Chat'),
                        trailing: const Icon(Icons.add),
                      ),
                      Obx(() => ListView.builder(
                            shrinkWrap: true,
                            reverse: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: chatController.previousChat.length,
                            itemBuilder: (context, index) {
                              return Obx(() => ListTile(
                                    tileColor: chatController
                                                .selectedChat.value ==
                                            chatController.previousChat[index]
                                        ? Colors.blue.withOpacity(0.3)
                                        : Colors.transparent,
                                    onTap: () {
                                      print(chatController.previousChat[index]);
                                      chatController.selectedChat.value =
                                          chatController.previousChat[index];
                                      if (chatController.selectedChat.value !=
                                          '') {
                                        chatController.getChat(
                                            chatController.selectedChat.value);
                                      }
                                      Navigator.pop(
                                          context); // Close the bottom sheet
                                    },
                                    title: Text(
                                        chatController.previousChat[index]),
                                    trailing: IconButton(
                                      onPressed: () {
                                        chatController.removeChat(
                                            chatController.previousChat[index]);
                                        chatController.selectedChat.value = '';
                                      },
                                      icon: const Icon(Icons.delete),
                                    ),
                                  ));
                            },
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
