import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/auditorium/model/intro_video_model.dart';

class VideoPlayerScreen extends StatefulWidget {
  final IntroVideoModel? videoToPlay;
  final bool autoPlay;

  const VideoPlayerScreen({
    super.key,
    this.videoToPlay,
    this.autoPlay = false,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  List<IntroVideoModel> _videos = [];
  bool _isLoadingVideos = true;
  bool _hasVideoError = false;
  String _errorMessage = '';

  // Video player state
  VideoPlayerController? _controller;
  bool _isVideoPlayerInitialized = false;
  bool _hasVideoPlayerError = false;
  IntroVideoModel? _currentVideo;

  @override
  void initState() {
    super.initState();
    if (widget.videoToPlay != null) {
      // If a specific video is provided, play it immediately
      _playVideo(widget.videoToPlay!);
    } else {
      // Otherwise fetch videos and auto-play first one if autoPlay is true
      _fetchVideosFromFirebase();
    }
  }

  Future<void> _fetchVideosFromFirebase() async {
    try {
      setState(() {
        _isLoadingVideos = true;
        _hasVideoError = false;
      });

      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('intro')
          .orderBy('createdAt', descending: true)
          .get();

      List<IntroVideoModel> videos = querySnapshot.docs
          .map((doc) => IntroVideoModel.fromFirestore(doc))
          .where((video) => video.videoUrl.isNotEmpty)
          .toList();

      setState(() {
        _videos = videos;
        _isLoadingVideos = false;
      });

      // Auto-play first video if autoPlay is enabled and videos are available
      if (widget.autoPlay && videos.isNotEmpty) {
        _playVideo(videos.first);
      }
    } catch (e) {
      setState(() {
        _isLoadingVideos = false;
        _hasVideoError = true;
        _errorMessage = 'Failed to load videos: $e';
      });
    }
  }

  Future<void> _playVideo(IntroVideoModel video) async {
    try {
      // Dispose previous controller if exists
      if (_controller != null) {
        await _controller!.dispose();
      }

      setState(() {
        _currentVideo = video;
        _isVideoPlayerInitialized = false;
        _hasVideoPlayerError = false;
      });

      _controller = VideoPlayerController.networkUrl(Uri.parse(video.videoUrl));

      await _controller!.initialize();

      setState(() {
        _isVideoPlayerInitialized = true;
      });

      _controller!.play();
    } catch (e) {
      setState(() {
        _hasVideoPlayerError = true;
      });
      print('Video player error: $e');
    }
  }

  void _goBackToVideoList() {
    setState(() {
      _currentVideo = null;
      _isVideoPlayerInitialized = false;
      _hasVideoPlayerError = false;
    });

    if (_controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _currentVideo != null ? Colors.black : Colors.white,
      appBar: AppBar(
        backgroundColor: _currentVideo != null ? Colors.black : Colors.white,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: _currentVideo != null ? Colors.white : Colors.black,
            size: 24.sp,
          ),
          onPressed: () {
            if (_currentVideo != null && !widget.autoPlay) {
              // Only go back to video list if not auto-playing
              _goBackToVideoList();
            } else {
              // Always go back to previous screen if auto-playing or no video
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          _currentVideo != null ? 'Video Player' : 'Intro Videos',
          style: TextStyle(
            color: _currentVideo != null ? Colors.white : Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _currentVideo != null ? _buildVideoPlayer() : _buildVideoList(),
    );
  }

  Widget _buildVideoList() {
    if (_isLoadingVideos) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: AppColors.primaryButtonColor,
              strokeWidth: 3.w,
            ),
            SizedBox(height: 16.h),
            Text(
              'Loading videos...',
              style: TextStyle(
                color: Colors.black,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      );
    }

    if (_hasVideoError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 64.sp,
            ),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                _errorMessage,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16.sp,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _fetchVideosFromFirebase,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButtonColor,
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.video_library_outlined,
              color: Colors.grey,
              size: 64.sp,
            ),
            SizedBox(height: 16.h),
            Text(
              'No videos available',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(16.w),
      child: ListView.builder(
        itemCount: _videos.length,
        itemBuilder: (context, index) {
          final video = _videos[index];
          return Card(
            margin: EdgeInsets.only(bottom: 12.h),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryButtonColor,
                child: Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
              title: Text(
                'Video ${index + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Uploaded by: ${video.uploadedBy}',
                    style: TextStyle(fontSize: 12.sp),
                  ),
                  Text(
                    'Date: ${video.createdAt.day}/${video.createdAt.month}/${video.createdAt.year}',
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  ),
                ],
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: AppColors.primaryButtonColor,
              ),
              onTap: () => _playVideo(video),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return Center(
      child: _hasVideoPlayerError
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 64.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Failed to load video',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => _playVideo(_currentVideo!),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButtonColor,
                  ),
                  child: Text(
                    'Retry',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
              ],
            )
          : _isVideoPlayerInitialized && _controller != null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Container(
                        width: double.infinity,
                        margin: EdgeInsets.symmetric(horizontal: 16.w),
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.7,
                          maxWidth: MediaQuery.of(context).size.width,
                        ),
                        child: AspectRatio(
                          aspectRatio: _controller!.value.aspectRatio,
                          child: VideoPlayer(_controller!),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    VideoPlayerControls(controller: _controller!),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: AppColors.primaryButtonColor,
                      strokeWidth: 3.w,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Loading video...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                      ),
                    ),
                  ],
                ),
    );
  }
}

class VideoPlayerControls extends StatefulWidget {
  final VideoPlayerController controller;

  const VideoPlayerControls({super.key, required this.controller});

  @override
  State<VideoPlayerControls> createState() => _VideoPlayerControlsState();
}

class _VideoPlayerControlsState extends State<VideoPlayerControls> {
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_videoListener);
    _isPlaying = widget.controller.value.isPlaying;
    _position = widget.controller.value.position;
    _duration = widget.controller.value.duration;
  }

  void _videoListener() {
    if (mounted) {
      setState(() {
        _isPlaying = widget.controller.value.isPlaying;
        _position = widget.controller.value.position;
        _duration = widget.controller.value.duration;
      });
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_videoListener);
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                _formatDuration(_position),
                style: TextStyle(color: Colors.white, fontSize: 12.sp),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Slider(
                  activeColor: AppColors.primaryButtonColor,
                  inactiveColor: Colors.grey,
                  value: _position.inMilliseconds.toDouble(),
                  min: 0.0,
                  max: _duration.inMilliseconds.toDouble(),
                  onChanged: (value) {
                    widget.controller
                        .seekTo(Duration(milliseconds: value.toInt()));
                  },
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                _formatDuration(_duration),
                style: TextStyle(color: Colors.white, fontSize: 12.sp),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {
                  final position = _position - const Duration(seconds: 10);
                  widget.controller.seekTo(position);
                },
                icon: Icon(
                  Icons.replay_10,
                  color: Colors.white,
                  size: 32.sp,
                ),
              ),
              SizedBox(width: 20.w),
              IconButton(
                onPressed: () {
                  if (_isPlaying) {
                    widget.controller.pause();
                  } else {
                    widget.controller.play();
                  }
                },
                icon: Icon(
                  _isPlaying
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_filled,
                  color: AppColors.primaryButtonColor,
                  size: 48.sp,
                ),
              ),
              SizedBox(width: 20.w),
              IconButton(
                onPressed: () {
                  final position = _position + const Duration(seconds: 10);
                  widget.controller.seekTo(position);
                },
                icon: Icon(
                  Icons.forward_10,
                  color: Colors.white,
                  size: 32.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
