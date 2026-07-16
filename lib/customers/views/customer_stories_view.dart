import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:story_view/story_view.dart';
import 'package:video_player/video_player.dart';
import 'package:samhori_account_app/customers/models/attachment.dart';

class CustomerStoriesView extends StatefulWidget {
  final List<Attachment> attachments;
  final int initialIndex;

  const CustomerStoriesView({
    super.key,
    required this.attachments,
    this.initialIndex = 0,
  });

  @override
  State<CustomerStoriesView> createState() => _CustomerStoriesViewState();
}

class _CustomerStoriesViewState extends State<CustomerStoriesView> {
  final StoryController _controller = StoryController();
  late final List<StoryItem> _storyItems;

  @override
  void initState() {
    super.initState();
    final items = <StoryItem>[];
    for (final a in widget.attachments) {
      if (a.fileType == AttachmentType.video) {
        items.add(_buildVideoItem(a));
      } else {
        items.add(_buildImageItem(a));
      }
    }
    for (var i = 0; i < widget.initialIndex && i < items.length; i++) {
      items[i].shown = true;
    }
    _storyItems = items;
  }

  StoryItem _buildImageItem(Attachment attachment) {
    final caption = attachment.caption;
    return StoryItem(
      Container(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 5.0,
                child: Center(
                  child: Image.file(
                    File(attachment.filePath),
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.broken_image,
                      size: 64,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
            if (caption != null && caption.isNotEmpty)
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    color: Colors.black54,
                    child: Text(
                      caption,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      duration: const Duration(seconds: 5),
    );
  }

  StoryItem _buildVideoItem(Attachment attachment) {
    final videoController = VideoPlayerController.file(File(attachment.filePath));
    final caption = attachment.caption;

    return StoryItem(
      Container(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 5.0,
                child: Center(
                  child: _VideoPlayerView(
                    controller: videoController,
                    storyController: _controller,
                  ),
                ),
              ),
            ),
            if (caption != null && caption.isNotEmpty)
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    color: Colors.black54,
                    child: Text(
                      caption,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      duration: const Duration(seconds: 10),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: StoryView(
        storyItems: _storyItems,
        controller: _controller,
        repeat: false,
        onComplete: () => Navigator.pop(context),
        onVerticalSwipeComplete: (direction) {
          if (direction == Direction.down) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }
}

class _VideoPlayerView extends StatefulWidget {
  final VideoPlayerController controller;
  final StoryController storyController;

  const _VideoPlayerView({
    required this.controller,
    required this.storyController,
  });

  @override
  State<_VideoPlayerView> createState() => _VideoPlayerViewState();
}

class _VideoPlayerViewState extends State<_VideoPlayerView> {
  StreamSubscription? _subscription;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    widget.storyController.pause();
    widget.controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _initialized = true);
      widget.storyController.play();
      widget.controller.play();
    });
    _subscription = widget.storyController.playbackNotifier.listen((state) {
      if (state == PlaybackState.pause) {
        widget.controller.pause();
      } else {
        widget.controller.play();
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _initialized
        ? AspectRatio(
            aspectRatio: widget.controller.value.aspectRatio,
            child: VideoPlayer(widget.controller),
          )
        : const SizedBox(
            width: 70,
            height: 70,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 3,
            ),
          );
  }
}
