class ChatRoom {
  final String id;
  final List<String> users;
  final String lastMessage;
  final String lastMessageTime;

  ChatRoom({
    required this.id,
    required this.users,
    required this.lastMessage,
    required this.lastMessageTime,
  });
}
