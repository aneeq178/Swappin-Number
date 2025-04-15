class Message {
  late String role;
  late String content;
  late dynamic timestamp;
  Message({required this.content, required this.role, required this.timestamp});

  Map<String, dynamic> toMap() {
    return {'role': role, 'content': content, 'timestamp': timestamp};
  }

  Message.fromMap(Map<String, dynamic> map) {
    role = map['role'];
    content = map['content'];
    timestamp = map['timestamp'];
  }
}
