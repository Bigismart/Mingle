import 'package:flutter/material.dart';
import 'package:insta_tok/models/notification.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('toUser', isEqualTo: currentUserId)
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final notifications = (snapshot.data as QuerySnapshot).docs;
          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = Notification.fromSnap(notifications[index]);
              return FutureBuilder(
                future: _getNotificationData(notification),
                builder: (context, dataSnapshot) {
                  if (!dataSnapshot.hasData) {
                    return const ListTile(); // Or a loading indicator
                  }
                  final data = dataSnapshot.data as Map<String, dynamic>;
                  final fromUser = data['fromUser'];
                  final postImage = data['postImage'];

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(fromUser['profileImageUrl'] ?? 'https://i.pravatar.cc/150'),
                    ),
                    title: _buildNotificationTitle(notification, fromUser['username']),
                    subtitle: Text(
                      '${DateTime.now().difference(notification.timestamp.toDate()).inHours}h ago',
                    ),
                    trailing: postImage != null
                        ? Image.network(
                            postImage,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          )
                        : null,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<Map<String, dynamic>> _getNotificationData(Notification notification) async {
    final fromUserDoc = await FirebaseFirestore.instance.collection('users').doc(notification.fromUserId).get();
    final fromUser = fromUserDoc.data();

    String? postImage;
    if (notification.postId.isNotEmpty) {
      final postDoc = await FirebaseFirestore.instance.collection('posts').doc(notification.postId).get();
      if (postDoc.exists) {
        postImage = postDoc.data()!['imageUrl'];
      }
    }

    return {
      'fromUser': fromUser,
      'postImage': postImage,
    };
  }

  Widget _buildNotificationTitle(Notification notification, String fromUsername) {
    switch (notification.type) {
      case NotificationType.like:
        return RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black),
            children: [
              TextSpan(
                text: fromUsername,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ' liked your post.'),
            ],
          ),
        );
      case NotificationType.comment:
        // Placeholder for comment notification
        return Text('$fromUsername commented on your post.');
      case NotificationType.follow:
        // Placeholder for follow notification
        return Text('$fromUsername started following you.');
      case NotificationType.share:
        // Placeholder for share notification
        return Text('$fromUsername shared your post.');
    }
  }
}
