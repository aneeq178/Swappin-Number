import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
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
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  final PdfViewerController _pdfViewerController = PdfViewerController();

  @override
  void initState() {
    super.initState();
    _courseDetails = getCourseDetails(widget.courseId);
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    WakelockPlus.disable();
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
      log("Error fetching course details: $error");
    }
    return null;
  }

  Future<void> _initializeVideoPlayer(String fileUrl) async {
    try {
      // Enable wakelock to prevent screen from sleeping during video playback
      WakelockPlus.enable();
      
      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(fileUrl));
      await _videoPlayerController!.initialize();
      
      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: false,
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
          child: const Center(
            child: CircularProgressIndicator(),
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
      
      setState(() {});
    } catch (e) {
      log("Error initializing video player: $e");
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
      log("Detected a PDF file.");
    }
    // Check for video files
    else if (checkFileType(fileUrl) == "isVideo") {
      log("Detected a video file.");
      _initializeVideoPlayer(fileUrl);
    }
    // Check for image files
    else if (checkFileType(fileUrl) == "isImage") {
      log("Detected an image file.");
    }
    // If the file type is unsupported
    else {
      log("Unsupported file type: $fileUrl");
    }
  }

  void _handleVideoBack() {
    setState(() {
      _selectedFileUrl = null;
      _chewieController?.dispose();
      _videoPlayerController?.dispose();
      _chewieController = null;
      _videoPlayerController = null;
    });
    WakelockPlus.disable();
  }

  Widget _buildVideoPlayer() {
    if (_chewieController == null) {
      return SizedBox(
        width: double.infinity,
        height: 250.h,
        child: Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: AppColors.primaryButtonColor,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Loading video...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    return SizedBox(
      width: double.infinity,
      height: 250.h, // Fixed height for portrait mode
      child: Chewie(
        controller: _chewieController!,
      ),
    );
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
                            ? _buildVideoPlayer()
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
                      onPressed: _handleVideoBack,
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
