import 'package:flutter/material.dart';
import 'package:insta_tok/models/chatroom.dart';
import 'package:insta_tok/screens/main/chat_screen.dart';
import 'package:insta_tok/services/chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:insta_tok/screens/main/search_users_screen.dart';

class MessageScreen extends StatefulWidget {
  const MessageScreen({Key? key}) : super(key: key);

  @override
  _MessageScreenState createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  final ChatService _chatService = ChatService();
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const SearchUsersScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: _chatService.getChatRooms(currentUserId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final chatRooms = (snapshot.data as QuerySnapshot).docs;
          return ListView.builder(
            itemCount: chatRooms.length,
            itemBuilder: (context, index) {
              final chatRoomData = chatRooms[index].data() as Map<String, dynamic>;
              final List<String> userIds = List<String>.from(chatRoomData['users']);
              final otherUserId = userIds.firstWhere((id) => id != currentUserId);
              return FutureBuilder(
                future: FirebaseFirestore.instance.collection('users').doc(otherUserId).get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) {
                    return const SizedBox.shrink();
                  }
                  final otherUser = (userSnapshot.data as DocumentSnapshot).data() as Map<String, dynamic>;
                  final chatRoom = ChatRoom(
                    id: chatRooms[index].id,
                    users: userIds,
                    lastMessage: chatRoomData['lastMessage'],
                    lastMessageTime: (chatRoomData['lastMessageTime'] as Timestamp).toDate().toString(),
                  );
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(otherUser['profileImageUrl'] ?? 'https://i.pravatar.cc/150'),
                    ),
                    title: Text(otherUser['username']),
                    subtitle: Text(chatRoom.lastMessage),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(chatRoom: chatRoom),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
