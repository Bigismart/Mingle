import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:insta_tok/models/post.dart';
import 'package:uuid/uuid.dart';

class PostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<void> createPost(File file, String caption, String userId, PostType postType) async {
    try {
      String postId = const Uuid().v4();
      String fileUrl = await _uploadFile(file, postId);
      Post post = Post(
        id: postId,
        userId: userId,
        imageUrl: fileUrl,
        caption: caption,
        timestamp: Timestamp.now(),
        likes: [],
        postType: postType,
      );

      await _firestore.collection('posts').doc(postId).set(post.toJson());
    } catch (e) {
      print(e);
    }
  }

  Future<String> _uploadFile(File file, String postId) async {
    Reference ref = _storage.ref().child('posts').child(postId);
    UploadTask uploadTask = ref.putFile(file);
    TaskSnapshot snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> likePost(String postId, String userId, String postOwnerId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('posts').doc(postId).get();
      List likes = (doc.data() as Map<String, dynamic>)['likes'];

      if (likes.contains(userId)) {
        await _firestore.collection('posts').doc(postId).update({
          'likes': FieldValue.arrayRemove([userId])
        });
      } else {
        await _firestore.collection('posts').doc(postId).update({
          'likes': FieldValue.arrayUnion([userId])
        });

        // Add notification
        if (userId != postOwnerId) {
          await _firestore.collection('notifications').add({
            'type': 'like',
            'fromUser': userId,
            'toUser': postOwnerId,
            'postId': postId,
            'timestamp': Timestamp.now(),
          });
        }
      }
    } catch (e) {
      print(e);
    }
  }
}
