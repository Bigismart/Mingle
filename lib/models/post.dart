import 'package:cloud_firestore/cloud_firestore.dart';

enum PostType { image, video }

class Post {
  final String id;
  final String userId;
  final String imageUrl;
  final String caption;
  final Timestamp timestamp;
  final List likes;
  final PostType postType;

  Post({
    required this.id,
    required this.userId,
    required this.imageUrl,
    required this.caption,
    required this.timestamp,
    required this.likes,
    required this.postType,
  });

  Map<String, dynamic> toJson() => {
        "id": id,
        "userId": userId,
        "imageUrl": imageUrl,
        "caption": caption,
        "timestamp": timestamp,
        "likes": likes,
        "postType": postType.toString().split('.').last,
      };

  static Post fromSnap(DocumentSnapshot snap) {
    var snapshot = snap.data() as Map<String, dynamic>;

    return Post(
      id: snapshot['id'],
      userId: snapshot['userId'],
      imageUrl: snapshot['imageUrl'],
      caption: snapshot['caption'],
      timestamp: snapshot['timestamp'],
      likes: snapshot['likes'],
      postType: snapshot['postType'] == 'video' ? PostType.video : PostType.image,
    );
  }
}
