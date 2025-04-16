// import 'package:cotu/features/cotu/view_model/chat_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/chat_controller.dart';

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  final ChatController chatController = Get.put(ChatController());
  @override
  void initState() {
    // TODO: implement initState
    chatController.getPreviousChat();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Drawer(
        backgroundColor: const Color(0xFFB6CBFF),
        child: Column(
          children: [
            const SizedBox(
              height: 20,
            ),
            const Text(
              'CHAT HISTORY',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 20),
                children: [
                  ListTile(
                    textColor: Colors.black,
                    iconColor: Colors.black,
                    tileColor: const Color(0xFFB6CBFF),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    onTap: () {
                      if (chatController.previousChat.isEmpty) {
                        chatController.addMessage('chat1', null);
                        chatController.previousChat.add('chat1');
                      } else {
                        String lastKey = chatController.previousChat().last;
                        int intValue = int.parse(lastKey.substring(4)) + 1;
                        chatController.addMessage('chat$intValue', null);
                        chatController.previousChat.add('chat$intValue');
                      }
                    },
                    title: const Text('Add new Chat'),
                    trailing: const Icon(
                      Icons.add,
                    ),
                  ),
                  Obx(
                    () => ListView.builder(
                      shrinkWrap: true,
                      reverse: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: chatController.previousChat.length,
                      itemBuilder: (context, index) {
                        return Obx(() => ListTile(
                              textColor: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.white
                                  : Colors.black,
                              iconColor: Colors.black,
                              tileColor: chatController.selectedChat.value ==
                                      chatController.previousChat[index]
                                  ? Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color(0xFFB6CBFF)
                                      : Colors.white
                                  : const Color(0xFFB6CBFF),
                              onTap: () {
                                print(chatController.previousChat[index]);
                                chatController.selectedChat.value =
                                    chatController.previousChat[index];
                                if (chatController.selectedChat.value != '') {
                                  chatController.getChat(
                                      chatController.selectedChat.value);
                                }
                              },
                              title: Text(chatController.previousChat[index]),
                              trailing: IconButton(
                                onPressed: () {
                                  chatController.removeChat(
                                      chatController.previousChat[index]);
                                  chatController.selectedChat.value = '';
                                },
                                icon: Icon(
                                  Icons.delete,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ));
                      },
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
