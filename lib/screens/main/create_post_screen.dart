import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:insta_tok/services/post_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({Key? key}) : super(key: key);

  @override
  _CreatePostScreenState createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  File? _file;
  final _captionController = TextEditingController();
  final _postService = PostService();
  bool _isLoading = false;
  bool _isVideo = false;
  VideoPlayerController? _videoController;

  _selectMedia(BuildContext parentContext) async {
    return showDialog(
      context: parentContext,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Create a Post'),
          children: <Widget>[
            SimpleDialogOption(
                padding: const EdgeInsets.all(20),
                child: const Text('Take a photo'),
                onPressed: () async {
                  Navigator.pop(context);
                  XFile? file = await ImagePicker().pickImage(
                      source: ImageSource.camera, maxHeight: 675, maxWidth: 960);
                  setState(() {
                    _file = File(file!.path);
                    _isVideo = false;
                  });
                }),
            SimpleDialogOption(
                padding: const EdgeInsets.all(20),
                child: const Text('Choose from Gallery (Photo)'),
                onPressed: () async {
                  Navigator.of(context).pop();
                  XFile? file = await ImagePicker().pickImage(source: ImageSource.gallery);
                  setState(() {
                    _file = File(file!.path);
                    _isVideo = false;
                  });
                }),
            SimpleDialogOption(
                padding: const EdgeInsets.all(20),
                child: const Text('Choose from Gallery (Video)'),
                onPressed: () async {
                  Navigator.of(context).pop();
                  XFile? file = await ImagePicker().pickVideo(source: ImageSource.gallery);
                  setState(() {
                    _file = File(file!.path);
                    _isVideo = true;
                    _videoController = VideoPlayerController.file(_file!)
                      ..initialize().then((_) {
                        setState(() {});
                        _videoController!.play();
                        _videoController!.setLooping(true);
                      });
                  });
                }),
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text("Cancel"),
              onPressed: () {
                Navigator.pop(context);
              },
            )
          ],
        );
      },
    );
  }

  void _post() async {
    setState(() {
      _isLoading = true;
    });
    await _postService.createPost(
      _file!,
      _captionController.text,
      FirebaseAuth.instance.currentUser!.uid,
      _isVideo ? PostType.video : PostType.image,
    );
    setState(() {
      _isLoading = false;
      _file = null;
      _videoController?.dispose();
      _videoController = null;
    });
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _file == null
        ? Center(
            child: IconButton(
              icon: const Icon(Icons.upload),
              onPressed: () => _selectMedia(context),
            ),
          )
        : Scaffold(
            appBar: AppBar(
              title: const Text('Create Post'),
              actions: [
                TextButton(
                  onPressed: _post,
                  child: const Text(
                    'Post',
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 20.0,
                    ),
                  ),
                )
              ],
            ),
            body: Column(
              children: [
                _isLoading ? const LinearProgressIndicator() : const SizedBox.shrink(),
                SizedBox(
                  height: 220.0,
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: AspectRatio(
                    aspectRatio: 487 / 451,
                    child: _isVideo
                        ? _videoController!.value.isInitialized
                            ? VideoPlayer(_videoController!)
                            : const Center(child: CircularProgressIndicator())
                        : Container(
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                fit: BoxFit.fill,
                                alignment: FractionalOffset.topCenter,
                                image: FileImage(_file!),
                              ),
                            ),
                          ),
                  ),
                ),
                const Divider(),
                TextField(
                  controller: _captionController,
                  decoration: const InputDecoration(
                    hintText: "Write a caption...",
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          );
  }
}
