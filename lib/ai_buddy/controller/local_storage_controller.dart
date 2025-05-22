import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import '../../features/cotu/model/message_model.dart';
import '../model/message_model.dart';

class LocalStorageController {
  SharedPreferences? prefs;
  RxBool isPrefsNull = true.obs;

  Future<void> initPrefs() async {
    prefs = await SharedPreferences.getInstance();
    isPrefsNull.value = (prefs == null);
  }

  LocalStorageController() {
    initPrefs();
  }

  Future<void> saveLoading(String key, bool loading) async {
    try {
      if (prefs == null) {
        await initPrefs();
      }
      await prefs?.setBool(key, loading);
      // Also save the timestamp to help detect stale loading states
      await prefs?.setInt('${key}_timestamp', DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('Error saving loading state: $e');
    }
  }

  Future<bool> getLoading(String key) async {
    try {
      if (prefs == null) {
        await initPrefs();
      }
      
      // Get the loading state
      final isLoading = prefs?.getBool(key) ?? false;
      
      // If loading is true, check if it's stale (more than 2 minutes old)
      if (isLoading) {
        final timestamp = prefs?.getInt('${key}_timestamp') ?? 0;
        final now = DateTime.now().millisecondsSinceEpoch;
        final twoMinutesInMillis = 2 * 60 * 1000;
        
        // If loading state is more than 2 minutes old, consider it stale
        if (now - timestamp > twoMinutesInMillis) {
          // Reset the stale loading state
          await prefs?.setBool(key, false);
          return false;
        }
      }
      
      return isLoading;
    } catch (e) {
      print('Error getting loading state: $e');
      return false;
    }
  }

  Future<void> saveChat(String key, Message? message) async {
    if (message != null) {
      List<Message> previousChat = await getChat(key);
      previousChat.add(message);

      List<Map<String, dynamic>> chatMapList =
          previousChat.map((object) => object.toMap()).toList();

      var chatJson =
          jsonEncode(chatMapList); // Convert chatMapList to a JSON string

      await prefs?.setString(key, chatJson);
    } else {
      await prefs?.setString(key, '');
    }
  }

  Future<List<Message>> getChat(String key) async {
    String? storedChatJson = prefs?.getString(key);
    if (storedChatJson == null) {
      return [];
    }
    if (storedChatJson.isNotEmpty) {
      List<dynamic> storedChatList = jsonDecode(storedChatJson);
      List<Message> chatList = storedChatList.map((item) {
        Map<String, dynamic> itemMap = Map<String, dynamic>.from(item);
        return Message.fromMap(itemMap);
      }).toList();
      return chatList;
    }
    return [];
  }

  void removeChat(String key) {
    prefs?.remove(key);
  }

  List<String> getChatKeys() {
    return prefs
            ?.getKeys()
            .where((key) => key.toString().startsWith('chat'))
            .toList() ??
        [];
  }

  Future<void> setDarkMode(bool value) async {
    await prefs?.setBool('darkMode', value);
  }

  bool getDarkMode() {
    return prefs?.getBool('darkMode') ?? false;
  }

  int getMessageCount() {
    int count = prefs?.getInt('messageCount') ?? 0;
    return count;
  }

  void incrementMessageCount() {
    int count = getMessageCount();
    count++;
    prefs?.setInt('messageCount', count);
  }

  void setPassword(String newPassword) {
    prefs?.setString('password', newPassword);
  }

  Future<String> getPassword() async {
    return prefs?.getString('password') ?? 'admin123';
  }

  void setApiKey(String newApiKey) {
    prefs?.setString('ApiKey', newApiKey);
  }

  Future<String> getApiKey() async {
    return prefs?.getString(
            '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') ??
        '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';
  }

  Future<void> setModel(String modelName) async {
    await prefs?.setString('model', modelName);
  }

  String getModel() {
    return prefs?.getString('model') ?? '';
  }

  // Future<void> saveGiottoChat(GiottoMessage? giottoMessage) async {
  //   String key = 'Giotto_Messages';
  //   if (giottoMessage != null) {
  //     List<GiottoMessage> previousChat = await getGiottoChat();
  //     previousChat.add(giottoMessage);

  //     List<Map<String, dynamic>> chatMapList =
  //     previousChat.map((object) => object.toMap()).toList();

  //     String chatJson = jsonEncode(chatMapList); // Convert chatMapList to a JSON string
  //     print(await prefs?.setString(key, chatJson));
  //   } else {
  //     await prefs?.setString(key, '');
  //   }
  // }

  // Future<List<GiottoMessage>> getGiottoChat() async {
  //   String key = 'Giotto_Messages';
  //   String? storedChatJson = prefs?.getString(key);
  //   if (storedChatJson != null && storedChatJson.isNotEmpty) {
  //     List<dynamic> storedChatList = jsonDecode(storedChatJson);
  //     List<GiottoMessage> chatList = storedChatList.map((item) {
  //       Map<String, dynamic> itemMap = Map<String, dynamic>.from(item);
  //       return GiottoMessage.fromMap(itemMap);
  //     }).toList();
  //     return chatList;
  //   }
  //   return [];
  // }

  // Future<void> saveRhodChat(String key, RhodMessage? rhodMessage) async {
  //   if (rhodMessage != null) {
  //     List<RhodMessage> previousChat = await getRhodChat(key);
  //     previousChat.add(rhodMessage);

  //     List<Map<String, dynamic>> chatMapList =
  //     previousChat.map((object) => object.toMap()).toList();

  //     String chatJson = jsonEncode(chatMapList); // Convert chatMapList to a JSON string

  //     await prefs?.setString(key, chatJson);
  //   } else {
  //     await prefs?.setString(key, '');
  //   }
  // }

  // Future<List<RhodMessage>> getRhodChat(String key) async {
  //   String? storedChatJson = prefs?.getString(key);
  //   if (storedChatJson != null && storedChatJson.isNotEmpty) {
  //     List<dynamic> storedChatList = jsonDecode(storedChatJson);
  //     List<RhodMessage> chatList = storedChatList.map((item) {
  //       Map<String, dynamic> itemMap = Map<String, dynamic>.from(item);
  //       return RhodMessage.fromMap(itemMap);
  //     }).toList();
  //     return chatList;
  //   }
  //   return [];
  // }

  void removeRhodChat(String key) {
    prefs?.remove(key);
  }

  List<String> getChatRhodKeys() {
    return prefs
            ?.getKeys()
            .where((key) => key.toString().startsWith('rhodchat'))
            .toList() ??
        [];
  }

  Future<void> setVoiceId(String voiceId) async {
    final result = await prefs?.setString("voiceId", voiceId);
  }

  String getVoiceId() {
    return prefs?.getString("voiceId") ?? "21m00Tcm4TlvDq8ikWAM";
  }
}
