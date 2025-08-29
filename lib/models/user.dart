import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String username;
  final String email;
  final String profileImageUrl;
  final List followers;
  final List following;

  User({
    required this.username,
    required this.email,
    required this.profileImageUrl,
    required this.followers,
    required this.following,
  });

  Map<String, dynamic> toJson() => {
        "username": username,
        "email": email,
        "profileImageUrl": profileImageUrl,
        "followers": followers,
        "following": following,
      };

  static User fromSnap(DocumentSnapshot snap) {
    var snapshot = snap.data() as Map<String, dynamic>;
    return User(
      username: snapshot['username'],
      email: snapshot['email'],
      profileImageUrl: snapshot['profileImageUrl'],
      followers: snapshot['followers'],
      following: snapshot['following'],
    );
  }
}
