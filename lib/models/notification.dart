import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType { like, comment, follow, share }

class Notification {
  final String id;
  final NotificationType type;
  final String fromUserId;
  final String toUserId;
  final String postId;
  final Timestamp timestamp;

  Notification({
    required this.id,
    required this.type,
    required this.fromUserId,
    required this.toUserId,
    required this.postId,
    required this.timestamp,
  });

  static NotificationType _typeFromString(String type) {
    switch (type) {
      case 'like':
        return NotificationType.like;
      case 'comment':
        return NotificationType.comment;
      case 'follow':
        return NotificationType.follow;
      case 'share':
        return NotificationType.share;
      default:
        throw ArgumentError('Invalid notification type');
    }
  }

  factory Notification.fromSnap(DocumentSnapshot snap) {
    var snapshot = snap.data() as Map<String, dynamic>;
    return Notification(
      id: snap.id,
      type: _typeFromString(snapshot['type']),
      fromUserId: snapshot['fromUser'],
      toUserId: snapshot['toUser'],
      postId: snapshot['postId'],
      timestamp: snapshot['timestamp'],
    );
  }
}
