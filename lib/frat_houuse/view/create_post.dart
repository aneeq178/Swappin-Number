// lib/screens/create_post.dart
import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/stripe/view/subscription_screen.dart';

import '../../auth/model/User_model.dart';
import '../../constants/colors.dart';
import '../controller/frat_house_controller.dart';

class CreatePost extends StatefulWidget {
  const CreatePost({super.key});

  @override
  State<CreatePost> createState() => _CreatePostState();
}

class _CreatePostState extends State<CreatePost> {
  final PostsContoller firebaseController = Get.find<PostsContoller>();
  final TextEditingController _postController = TextEditingController();
  String dropdownValue = 'Anyone';
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String avatar = '';
  String name = '';
  bool _isTextEmpty = true;
  List<PlatformFile> _selectedMediaFiles = [];
  bool _isUploading = false;

  void getUserById() async {
    log('in get user');
    try {
      UserModel? user =
          await firebaseController.getUserById(_auth.currentUser!.uid);
      // log(user!.email);
      // log(user.userAvatar);
      if (user!.userAvatar.isNotEmpty) {
        setState(() {
          avatar = user.userAvatar;
          name = user.name;
        });
        // log('avatar ' + avatar);
      } else {
        setState(() {
          avatar = firebaseController.currentUser.value!.userAvatar;
          name = firebaseController.currentUser.value!.email;
        });
      }
    } catch (e) {
      log(e.toString());
    }
  }

  // Method to pick media files
  Future<void> _pickMediaFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: true,
        allowedExtensions: null,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedMediaFiles.addAll(result.files);
        });
        
        Get.snackbar(
          "Success",
          "Selected ${result.files.length} file(s). Total: ${_selectedMediaFiles.length}",
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to select files: $e",
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  // Method to capture photo from camera
  Future<void> _capturePhoto() async {
    try {
      final XFile? photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (photo != null) {
        // Convert XFile to PlatformFile
        File file = File(photo.path);
        PlatformFile platformFile = PlatformFile(
          name: photo.name,
          path: photo.path,
          size: await file.length(),
          bytes: await file.readAsBytes(),
        );

        setState(() {
          _selectedMediaFiles.add(platformFile);
        });

        Get.snackbar(
          "Success",
          "Photo captured successfully!",
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to capture photo: $e",
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  // Method to capture video from camera
  Future<void> _captureVideo() async {
    try {
      final XFile? video = await ImagePicker().pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 5), // 5 minute limit
      );

      if (video != null) {
        // Convert XFile to PlatformFile
        File file = File(video.path);
        PlatformFile platformFile = PlatformFile(
          name: video.name,
          path: video.path,
          size: await file.length(),
          bytes: await file.readAsBytes(),
        );

        setState(() {
          _selectedMediaFiles.add(platformFile);
        });

        Get.snackbar(
          "Success",
          "Video captured successfully!",
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to capture video: $e",
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  // Method to show photo source options (Camera vs Gallery)
  void _showPhotoSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Photo Source',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryButtonColor,
                ),
              ),
              SizedBox(height: 20.h),
              ListTile(
                leading: Icon(Icons.camera_alt, color: AppColors.primaryButtonColor),
                title: const Text('Take Photo'),
                subtitle: const Text('Capture a new photo'),
                onTap: () {
                  Navigator.pop(context);
                  _capturePhoto();
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: AppColors.primaryButtonColor),
                title: const Text('Choose from Gallery'),
                subtitle: const Text('Select from your photos'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhotosFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Method to show video source options (Camera vs Gallery)
  void _showVideoSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Video Source',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryButtonColor,
                ),
              ),
              SizedBox(height: 20.h),
              ListTile(
                leading: Icon(Icons.videocam, color: AppColors.primaryButtonColor),
                title: const Text('Record Video'),
                subtitle: const Text('Record a new video'),
                onTap: () {
                  Navigator.pop(context);
                  _captureVideo();
                },
              ),
              ListTile(
                leading: Icon(Icons.video_library, color: AppColors.primaryButtonColor),
                title: const Text('Choose from Gallery'),
                subtitle: const Text('Select from your videos'),
                onTap: () {
                  Navigator.pop(context);
                  _pickVideosFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Method to pick photos from gallery
  Future<void> _pickPhotosFromGallery() async {
    try {
      final List<XFile> photos = await ImagePicker().pickMultipleMedia();

      if (photos.isNotEmpty) {
        for (XFile photo in photos) {
          File file = File(photo.path);
          PlatformFile platformFile = PlatformFile(
            name: photo.name,
            path: photo.path,
            size: await file.length(),
            bytes: await file.readAsBytes(),
          );
          
          setState(() {
            _selectedMediaFiles.add(platformFile);
          });
        }

        Get.snackbar(
          "Success",
          "Selected ${photos.length} media file(s)",
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to select photos: $e",
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  // Method to pick videos from gallery
  Future<void> _pickVideosFromGallery() async {
    try {
      final XFile? video = await ImagePicker().pickVideo(
        source: ImageSource.gallery,
      );

      if (video != null) {
        File file = File(video.path);
        PlatformFile platformFile = PlatformFile(
          name: video.name,
          path: video.path,
          size: await file.length(),
          bytes: await file.readAsBytes(),
        );

        setState(() {
          _selectedMediaFiles.add(platformFile);
        });

        Get.snackbar(
          "Success",
          "Video selected successfully!",
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to select video: $e",
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  // Method to remove a selected media file
  void _removeMediaFile(int index) {
    setState(() {
      _selectedMediaFiles.removeAt(index);
    });
  }

  // Method to get media type icon
  IconData _getMediaTypeIcon(PlatformFile file) {
    String extension = file.extension?.toLowerCase() ?? '';
    
    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(extension)) {
      return Icons.image;
    } else if (['mp4', 'mov', 'avi', 'mkv', 'wmv'].contains(extension)) {
      return Icons.video_library;
    } else {
      return Icons.description;
    }
  }

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.all(20.0.r),
                  child: Text(
                    "You have not purchased any Subscription!!!",
                    style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.neutralText,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 32.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: CupertinoButton(
                    color: AppColors.primaryButtonColor,
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const MembershipScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Subscribe Now!',
                      style: TextStyle(fontSize: 16.sp, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close the dialog
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryButtonColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'Go Back',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.primaryButtonColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    getUserById();
    _postController.addListener(_updateButtonColor);
  }

  @override
  void dispose() {
    _postController.removeListener(_updateButtonColor);
    _postController.dispose();
    super.dispose();
  }

  void _updateButtonColor() {
    setState(() {
      _isTextEmpty = _postController.text.trim().isEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    log(avatar);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Create Post', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: _isUploading ? null : () async {
                if ((firebaseController.currentUser.value!.isSubscribed &
                    firebaseController.currentUser.value!.isSubscribedWithCourses)|| firebaseController.currentUser.value?.hasFreeTrial==true) {
                  String content = _postController.text.trim();
                  if (content.isNotEmpty || _selectedMediaFiles.isNotEmpty) {
                    setState(() {
                      _isUploading = true;
                    });
                    
                    try {
                      await firebaseController.createPost(
                        content,
                        avatar,
                        mediaFiles: _selectedMediaFiles.isNotEmpty ? _selectedMediaFiles : null,
                      );
                    } finally {
                      setState(() {
                        _isUploading = false;
                      });
                    }
                  } else {
                    Get.snackbar('Error', 'Post cannot be empty and must have content or media.');
                  }
                } else {
                  _showConfirmationDialog();
                }
              },
              child: Text(
                _isUploading ? 'Uploading...' : 'Post', 
                style: TextStyle(fontSize: 16.sp, color: Colors.white)
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: (_isTextEmpty && _selectedMediaFiles.isEmpty) || _isUploading 
                    ? Colors.grey 
                    : AppColors.primaryButtonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Profile Picture
                Obx(() {
                  if (firebaseController.currentUser.value == null) {
                    return CircleAvatar(
                      radius: 20.w,
                      backgroundImage: const NetworkImage(
                          'https://via.placeholder.com/150'), // Placeholder image
                    );
                  } else {
                    return CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(
                          firebaseController.currentUser.value!.userAvatar),
                    );
                  }
                }),
                SizedBox(width: 10.h),
                // Dropdown for "Anyone"
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16.sp,
                  ),
                )
              ],
            ),
            SizedBox(height: 20.h),
            
            // Media attachment buttons
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Camera button
                  Container(
                    margin: EdgeInsets.only(right: 8.w),
                    child: ElevatedButton.icon(
                      onPressed: _capturePhoto,
                      icon: Icon(Icons.camera_alt, size: 18.sp),
                      label: Text('Camera', style: TextStyle(fontSize: 12.sp)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButtonColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),
                    ),
                  ),
                  // Photos button
                  Container(
                    margin: EdgeInsets.only(right: 8.w),
                    child: ElevatedButton.icon(
                      onPressed: _showPhotoSourceOptions,
                      icon: Icon(Icons.photo_library, size: 18.sp),
                      label: Text('Photos', style: TextStyle(fontSize: 12.sp)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),
                    ),
                  ),
                  // Videos button
                  Container(
                    margin: EdgeInsets.only(right: 8.w),
                    child: ElevatedButton.icon(
                      onPressed: _showVideoSourceOptions,
                      icon: Icon(Icons.videocam, size: 18.sp),
                      label: Text('Videos', style: TextStyle(fontSize: 12.sp)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),
                    ),
                  ),
                  // Documents button
                  // Container(
                  //   margin: EdgeInsets.only(right: 8.w),
                  //   child: ElevatedButton.icon(
                  //     onPressed: _pickMediaFiles,
                  //     icon: Icon(Icons.attach_file, size: 18.sp),
                  //     label: Text('Files', style: TextStyle(fontSize: 12.sp)),
                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: Colors.purple,
                  //       foregroundColor: Colors.white,
                  //       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(20.r),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
            
            // Display selected media files
            if (_selectedMediaFiles.isNotEmpty) ...[
              SizedBox(height: 10.h),
              Container(
                height: 120.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedMediaFiles.length,
                  itemBuilder: (context, index) {
                    PlatformFile file = _selectedMediaFiles[index];
                    return Container(
                      width: 100.w,
                      margin: EdgeInsets.only(right: 10.w),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Stack(
                        children: [
                          // File preview
                          Container(
                            width: double.infinity,
                            height: double.infinity,
                            padding: EdgeInsets.all(8.w),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _getMediaTypeIcon(file),
                                  size: 40.sp,
                                  color: AppColors.primaryButtonColor,
                                ),
                                SizedBox(height: 5.h),
                                Text(
                                  file.name,
                                  style: TextStyle(fontSize: 10.sp),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          // Remove button
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () => _removeMediaFile(index),
                              child: Container(
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Icon(
                                  Icons.close,
                                  size: 12.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 10.h),
            ],
            
            // Text Field for "Share your thoughts"
            Expanded(
              child: TextField(
                controller: _postController,
                maxLines: null,
                decoration: InputDecoration(
                  hintText: 'Share your thoughts...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(fontSize: 18.sp),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
