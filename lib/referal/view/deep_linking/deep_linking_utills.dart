import 'package:flutter/services.dart';

Future<String?> getUidFromClipboard() async {
  final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
  String? clipboardText = clipboardData?.text;
  return clipboardText;
}
