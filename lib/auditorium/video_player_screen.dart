import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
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
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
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
      // Dispose previous controllers if they exist
      await _disposeControllers();

      setState(() {
        _currentVideo = video;
        _isVideoPlayerInitialized = false;
        _hasVideoPlayerError = false;
      });

      // Enable wakelock to prevent screen from sleeping during video playback
      WakelockPlus.enable();

      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(video.videoUrl));
      await _videoPlayerController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
        allowPlaybackSpeedChanging: true,
        showControlsOnInitialize: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primaryButtonColor,
          handleColor: AppColors.primaryButtonColor,
          backgroundColor: Colors.grey,
          bufferedColor: Colors.grey.shade300,
        ),
        placeholder: Container(
          color: Colors.black,
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.primaryButtonColor,
            ),
          ),
        ),
        autoInitialize: true,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error loading video',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );

      setState(() {
        _isVideoPlayerInitialized = true;
      });
    } catch (e) {
      setState(() {
        _hasVideoPlayerError = true;
      });
      print('Video player error: $e');
    }
  }

  Future<void> _disposeControllers() async {
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    _chewieController = null;
    _videoPlayerController = null;
    WakelockPlus.disable();
  }

  void _goBackToVideoList() {
    setState(() {
      _currentVideo = null;
      _isVideoPlayerInitialized = false;
      _hasVideoPlayerError = false;
    });

    _disposeControllers();
  }

  @override
  void dispose() {
    _disposeControllers();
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
          : _isVideoPlayerInitialized && _chewieController != null
              ? Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.7,
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Chewie(
                    controller: _chewieController!,
                  ),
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


