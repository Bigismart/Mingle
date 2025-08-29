import 'package:flutter/material.dart';
import 'package:insta_tok/models/post.dart';
import 'package:insta_tok/screens/main/settings_screen.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:insta_tok/services/user_service.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId;
  const ProfileScreen({Key? key, this.userId}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _postCount = 0;
  bool _isFollowing = false;
  final UserService _userService = UserService();
  final String currentUserId = auth.FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _checkIfFollowing();
  }

  void _checkIfFollowing() async {
    if (widget.userId != null && widget.userId != currentUserId) {
      bool isFollowing = await _userService.isFollowing(currentUserId, widget.userId!);
      setState(() {
        _isFollowing = isFollowing;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final String profileId = widget.userId ?? currentUserId;
    final bool isCurrentUser = profileId == currentUserId;

    return FutureBuilder(
      future:
          FirebaseFirestore.instance.collection('users').doc(profileId).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData) {
          return const Center(child: Text('User not found.'));
        }
        final user =
            (snapshot.data as DocumentSnapshot).data() as Map<String, dynamic>;

        return Scaffold(
          appBar: AppBar(
            title: Text(user['username']),
            actions: [
              if (isCurrentUser)
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(
                          user['profileImageUrl'] ?? 'https://i.pravatar.cc/150'),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatColumn('Posts', _postCount.toString()),
                          _buildStatColumn('Followers', user['followers'].length.toString()),
                          _buildStatColumn('Following', user['following'].length.toString()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!isCurrentUser)
                ElevatedButton(
                  onPressed: () async {
                    if (_isFollowing) {
                      await _userService.unfollowUser(currentUserId, profileId);
                    } else {
                      await _userService.followUser(currentUserId, profileId);
                    }
                    setState(() {
                      _isFollowing = !_isFollowing;
                    });
                  },
                  child: Text(_isFollowing ? 'Unfollow' : 'Follow'),
                ),
              Expanded(
                child: FutureBuilder(
                  future: FirebaseFirestore.instance
                      .collection('posts')
                      .where('userId', isEqualTo: profileId)
                      .get(),
                  builder: (context, postSnapshot) {
                    if (postSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!postSnapshot.hasData) {
                      return const Center(child: Text('No posts found.'));
                    }
                    final posts = (postSnapshot.data as QuerySnapshot).docs;
                    if (_postCount != posts.length) {
                      Future.microtask(() => setState(() {
                            _postCount = posts.length;
                          }));
                    }
                    return GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 2,
                        mainAxisSpacing: 2,
                      ),
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = Post.fromSnap(posts[index]);
                        return Image.network(
                          post.imageUrl,
                          fit: BoxFit.cover,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Column _buildStatColumn(String label, String count) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
