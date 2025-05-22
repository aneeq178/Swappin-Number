import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'model/course_model.dart';

class CourseMaterialScreen extends StatefulWidget {
  final String courseId;

  const CourseMaterialScreen({required this.courseId, super.key});

  @override
  State<CourseMaterialScreen> createState() => _CourseMaterialScreenState();
}

class _CourseMaterialScreenState extends State<CourseMaterialScreen> {
  late Future<CourseModel?> _courseDetails;
  String? _selectedFileUrl;
  String? _selectedFileTitle;
  CachedVideoPlayerPlusController? _videoController;
  final PdfViewerController _pdfViewerController = PdfViewerController();

  @override
  void initState() {
    super.initState();
    _courseDetails = getCourseDetails(widget.courseId);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<CourseModel?> getCourseDetails(String courseId) async {
    final firestore = FirebaseFirestore.instance;
    try {
      final doc = await firestore.collection('courses').doc(courseId).get();
      if (doc.exists) {
        return CourseModel.fromFirestore(doc.data()!, doc.id);
      }
    } catch (error) {
      print("Error fetching course details: $error");
    }
    return null;
  }

  Future<void> _initializeVideoPlayer(String fileUrl) async {
    try {
      _videoController =
          CachedVideoPlayerPlusController.networkUrl(Uri.parse(fileUrl));
      await _videoController!.initialize();
      setState(() {});
    } catch (e) {
      print("Error initializing video player: $e");
    }
  }

  String checkFileType(String fileUrl) {
    final isPdf = fileUrl.contains('.pdf') || fileUrl.contains('.PDF');
    final isVideo = fileUrl.contains('.mp4') ||
        fileUrl.contains('.MP4') ||
        fileUrl.contains('.mov') ||
        fileUrl.contains('.MOV') ||
        fileUrl.contains('.mkv') ||
        fileUrl.contains('.MKV') ||
        fileUrl.contains('.avi') ||
        fileUrl.contains('.AVI') ||
        fileUrl.contains('.wmv') ||
        fileUrl.contains('.WMV') ||
        fileUrl.contains('.flv') ||
        fileUrl.contains('.FLV') ||
        fileUrl.contains('.webm') ||
        fileUrl.contains('.WEBM') ||
        fileUrl.contains('.m4v') ||
        fileUrl.contains('.M4V') ||
        fileUrl.contains('.3gp') ||
        fileUrl.contains('.3GP') ||
        fileUrl.contains('.ogg') ||
        fileUrl.contains('.OGG');
    final isImage = fileUrl.contains('.jpg') ||
        fileUrl.contains('.JPG') ||
        fileUrl.contains('.jpeg') ||
        fileUrl.contains('.JPEG') ||
        fileUrl.contains('.png') ||
        fileUrl.contains('.PNG') ||
        fileUrl.contains('.gif') ||
        fileUrl.contains('.GIF') ||
        fileUrl.contains('.bmp') ||
        fileUrl.contains('.BMP') ||
        fileUrl.contains('.tiff') ||
        fileUrl.contains('.TIFF') ||
        fileUrl.contains('.svg') ||
        fileUrl.contains('.SVG');

    return isPdf
        ? "isPdf"
        : isVideo
            ? "isVideo"
            : isImage
                ? "isImage"
                : "";
  }

  void _onFileSelected(String fileUrl) {
    setState(() {
      _selectedFileUrl = fileUrl;
    });

    log(fileUrl);

    // Check for PDF file
    if (checkFileType(fileUrl) == "isPdf") {
      print("Detected a PDF file.");
    }
    // Check for video files
    else if (checkFileType(fileUrl) == "isVideo") {
      print("Detected a video file.");
      _initializeVideoPlayer(fileUrl);
    }
    // Check for image files
    else if (checkFileType(fileUrl) == "isImage") {
      print("Detected an image file.");
    }
    // If the file type is unsupported
    else {
      print("Unsupported file type: $fileUrl");
    }
  }

  void _toggleFullScreen() {
    if (_videoController != null && _videoController!.value.isInitialized) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (_videoController!.value.isPlaying) {
                          _videoController!.pause();
                        } else {
                          _videoController!.play();
                        }
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AspectRatio(
                            aspectRatio: _videoController!.value.aspectRatio,
                            child: CachedVideoPlayerPlus(_videoController!),
                          ),
                          // Play/Pause button overlay for fullscreen
                          StatefulBuilder(
                            builder: (context, setFullscreenState) {
                              _videoController!.addListener(() {
                                setFullscreenState(() {});
                              });
                              return Visibility(
                                visible: !_videoController!.value.isPlaying,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.4),
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    iconSize: 70.w,
                                    icon: Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 70.w,
                                    ),
                                    onPressed: () {
                                      _videoController!.play();
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Controls at the bottom
                  Container(
                    padding: EdgeInsets.all(16.w),
                    color: Colors.black.withOpacity(0.5),
                    child: Column(
                      children: [
                        // Add video progress indicator
                        VideoProgressIndicator(
                          _videoController!,
                          allowScrubbing: true,
                        ),
                        SizedBox(height: 8.h),
                        // Add video controls
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Display current position and total duration
                            StatefulBuilder(
                              builder: (context, setPositionState) {
                                _videoController!.addListener(() {
                                  setPositionState(() {});
                                });
                                
                                final position = _videoController!.value.position;
                                final duration = _videoController!.value.duration;
                                
                                return Text(
                                  '${position.inMinutes}:${(position.inSeconds % 60).toString().padLeft(2, '0')} / ${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}',
                                  style: const TextStyle(color: Colors.white),
                                );
                              },
                            ),
                            // Control buttons
                            Row(
                              children: [
                                // Playback speed
                                StatefulBuilder(
                                  builder: (context, setSpeedState) {
                                    return PopupMenuButton<double>(
                                      initialValue: _videoController!.value.playbackSpeed,
                                      tooltip: 'Playback speed',
                                      onSelected: (speed) {
                                        _videoController!.setPlaybackSpeed(speed);
                                        setSpeedState(() {});
                                      },
                                      itemBuilder: (context) {
                                        return [
                                          const PopupMenuItem(
                                            value: 0.5,
                                            child: Text('0.5x'),
                                          ),
                                          const PopupMenuItem(
                                            value: 1.0,
                                            child: Text('1.0x'),
                                          ),
                                          const PopupMenuItem(
                                            value: 1.5,
                                            child: Text('1.5x'),
                                          ),
                                          const PopupMenuItem(
                                            value: 2.0,
                                            child: Text('2.0x'),
                                          ),
                                        ];
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(8.w),
                                        child: Text(
                                          '${_videoController!.value.playbackSpeed}x',
                                          style: const TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                // Stop button
                                IconButton(
                                  icon: const Icon(Icons.stop, color: Colors.white),
                                  onPressed: () {
                                    _videoController!.seekTo(Duration.zero);
                                    _videoController!.pause();
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }

  double _getAspectRatio() {
    return MediaQuery.of(context).orientation == Orientation.portrait
        ? 9 / 9
        : 4 / 4;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => {Navigator.of(context).pop()},
        ),
        title: const Text('Course Material'),
      ),
      body: FutureBuilder<CourseModel?>(
        future: _courseDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Course not found"));
          }

          final course = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              children: [
                if (_selectedFileUrl == null)
                  Padding(
                    padding: EdgeInsets.all(10.w),
                    child: Column(
                      children: course.files.map((file) {
                        final fileUrl = file.url;
                        final fileTitle = file.title;
                        final isPdf = checkFileType(fileUrl) == "isPdf";
                        final isVideo = checkFileType(fileUrl) == "isVideo";
                        final isImage = checkFileType(fileUrl) == "isImage";

                        return ListTile(
                          leading: Icon(
                            isPdf
                                ? Icons.picture_as_pdf
                                : isVideo
                                    ? Icons.play_circle_fill
                                    : isImage
                                        ? Icons.image
                                        : Icons.file_present,
                          ),
                          subtitle: Text(isPdf
                              ? 'PDF '
                              : isVideo
                                  ? 'Video '
                                  : isImage
                                      ? 'Image '
                                      : 'Other '),
                          title: Text(fileTitle.toUpperCase()),
                          onTap: () => _onFileSelected(fileUrl),
                        );
                      }).toList(),
                    ),
                  )
                else
                  Container(
                    width: 1.sw,
                    padding: EdgeInsets.all(10.w),
                    child: checkFileType(_selectedFileUrl!) == "isPdf"
                        ? SfPdfViewer.network(
                            _selectedFileUrl!,
                            controller: _pdfViewerController,
                          )
                        : checkFileType(_selectedFileUrl!) == "isVideo"
                            ? _videoController != null
                                ? Padding(
                                    padding: EdgeInsets.only(top: 0.sh),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                if (_videoController!
                                                    .value.isPlaying) {
                                                  _videoController!.pause();
                                                } else {
                                                  _videoController!.play();
                                                }
                                              });
                                            },
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                AspectRatio(
                                                  aspectRatio: _videoController!
                                                      .value.aspectRatio,
                                                  child: CachedVideoPlayerPlus(
                                                      _videoController!),
                                                ),
                                                // Play/Pause button overlay
                                                if (!_videoController!.value.isPlaying)
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.black.withOpacity(0.4),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: IconButton(
                                                      iconSize: 50.w,
                                                      icon: Icon(
                                                        Icons.play_arrow,
                                                        color: Colors.white,
                                                        size: 50.w,
                                                      ),
                                                      onPressed: () {
                                                        setState(() {
                                                          _videoController!.play();
                                                        });
                                                      },
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          VideoProgressIndicator(
                                            _videoController!,
                                            allowScrubbing: true,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              IconButton(
                                                icon: const Icon(
                                                    Icons.fullscreen),
                                                onPressed: _toggleFullScreen,
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.stop),
                                                onPressed: () {
                                                  _videoController!
                                                      .seekTo(Duration.zero);
                                                  _videoController!.pause();
                                                },
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : const Center(child: CircularProgressIndicator())
                            : checkFileType(_selectedFileUrl!) == "isImage"
                                ? Image.network(
                                    _selectedFileUrl!,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const Center(
                                          child: CircularProgressIndicator());
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Text("Failed to load image");
                                    },
                                  )
                                : const Center(
                                    child: Text("Unsupported file type"),
                                  ),
                  ),
                if (_selectedFileUrl != null)
                  Padding(
                    padding: EdgeInsets.all(10.w),
                    child: ElevatedButton.icon(
                      style: const ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll(
                              AppColors.primaryButtonColor)),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                      ),
                      label: const Text(
                        "Back to File List",
                        style: TextStyle(color: Colors.white),
                      ),
                      onPressed: () {
                        _videoController?.pause();
                        setState(() {
                          _selectedFileUrl = null;
                          _videoController = null;
                        });
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
