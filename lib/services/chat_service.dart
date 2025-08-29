import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getChatRooms(String userId) {
    return _firestore
        .collection('chatrooms')
        .where('users', arrayContains: userId)
        .snapshots();
  }

  Future<String> getOrCreateChatRoom(String userId1, String userId2) async {
    QuerySnapshot query = await _firestore
        .collection('chatrooms')
        .where('users', whereIn: [
      [userId1, userId2],
      [userId2, userId1]
    ]).limit(1).get();

    if (query.docs.isNotEmpty) {
      return query.docs.first.id;
    } else {
      DocumentReference docRef = await _firestore.collection('chatrooms').add({
        'users': [userId1, userId2],
        'lastMessage': '',
        'lastMessageTime': Timestamp.now(),
      });
      return docRef.id;
    }
  }

  Future<void> sendMessage(String chatRoomId, String senderId, String text) async {
    await _firestore
        .collection('chatrooms')
        .doc(chatRoomId)
        .collection('messages')
        .add({
      'senderId': senderId,
      'text': text,
      'timestamp': Timestamp.now(),
    });

    await _firestore.collection('chatrooms').doc(chatRoomId).update({
      'lastMessage': text,
      'lastMessageTime': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getMessages(String chatRoomId) {
    return _firestore
        .collection('chatrooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
