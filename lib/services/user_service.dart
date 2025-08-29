import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> followUser(String currentUserId, String userIdToFollow) async {
    try {
      await _firestore.collection('users').doc(currentUserId).update({
        'following': FieldValue.arrayUnion([userIdToFollow])
      });
      await _firestore.collection('users').doc(userIdToFollow).update({
        'followers': FieldValue.arrayUnion([currentUserId])
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> unfollowUser(String currentUserId, String userIdToUnfollow) async {
    try {
      await _firestore.collection('users').doc(currentUserId).update({
        'following': FieldValue.arrayRemove([userIdToUnfollow])
      });
      await _firestore.collection('users').doc(userIdToUnfollow).update({
        'followers': FieldValue.arrayRemove([currentUserId])
      });
    } catch (e) {
      print(e);
    }
  }

  Future<bool> isFollowing(String currentUserId, String userId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(currentUserId).get();
      return (doc.data() as Map<String, dynamic>)['following'].contains(userId);
    } catch (e) {
      print(e);
      return false;
    }
  }
}
