import 'package:flutter/material.dart';
import 'package:insta_tok/models/post.dart';
import 'package:insta_tok/widgets/video_player_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:insta_tok/services/post_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final PostService _postService = PostService();
    final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('InstaTok'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search functionality
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('posts').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No posts found.'));
          }
          final posts = (snapshot.data as QuerySnapshot).docs;
          return PageView.builder(
            itemCount: posts.length,
            scrollDirection: Axis.vertical,
            itemBuilder: (context, index) {
              final post = Post.fromSnap(posts[index]);
              // For now, we are assuming all posts are videos.
              // We will need to differentiate between image and video posts later.
              return Stack(
                children: [
                  post.postType == PostType.video
                      ? VideoPlayerItem(videoUrl: post.imageUrl)
                      : Image.network(
                          post.imageUrl,
                          fit: BoxFit.cover,
                          height: double.infinity,
                          width: double.infinity,
                          alignment: Alignment.center,
                        ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FutureBuilder(
                              future: FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(post.userId)
                                  .get(),
                              builder: (context, userSnapshot) {
                                if (!userSnapshot.hasData) {
                                  return const Text('');
                                }
                                final user = (userSnapshot.data as DocumentSnapshot)
                                    .data() as Map<String, dynamic>;
                                return Text(
                                  '@${user['username']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            Text(
                              post.caption,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.favorite,
                                color: post.likes.contains(currentUserId)
                                    ? Colors.red
                                    : Colors.white,
                              ),
                              onPressed: () {
                                _postService.likePost(post.id, currentUserId, post.userId);
                              },
                            ),
                            Text(
                              post.likes.length.toString(),
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 20),
                            IconButton(
                              icon: const Icon(Icons.comment, color: Colors.white),
                              onPressed: () {},
                            ),
                            const Text('0', style: TextStyle(color: Colors.white)),
                            const SizedBox(height: 20),
                            IconButton(
                              icon: const Icon(Icons.share, color: Colors.white),
                              onPressed: () {},
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
