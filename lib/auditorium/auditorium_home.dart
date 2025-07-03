import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auditorium/book_detail_screen.dart';
import 'package:swappin_numbers/auditorium/controller/auditorium_controller.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/auditorium/my_cart_screen.dart';
import 'package:swappin_numbers/profile/controller/profile_controller.dart';
import 'package:swappin_numbers/profile/view/profile_screen.dart';
import 'package:swappin_numbers/stripe/view/subscription_screen.dart';
import 'package:swappin_numbers/auditorium/video_player_screen.dart';

import '../frat_houuse/controller/frat_house_controller.dart';
import 'course_material_screen.dart';
import 'model/book_model.dart';
import 'model/course_model.dart';

const String _defaultImageUrl =
    'https://cdn3.iconfinder.com/data/icons/it-and-ui-mixed-filled-outlines/48/default_image-1024.png';

class Auditorium extends StatefulWidget {
  const Auditorium({super.key});

  @override
  State<Auditorium> createState() => _AuditoriumState();
}

class _AuditoriumState extends State<Auditorium> {
  final AuditoriumController auditoriumController =
      Get.find<AuditoriumController>();
  final PostsContoller postsContoller = Get.find<PostsContoller>();
  final ProfileController profileController = Get.find<ProfileController>();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  var currentUser;
  var userId = '';
  String status = "";
  String searchQuery = '';
  List<Book> filteredBooks = [];
  List<CourseModel> filteredCourses = [];

  @override
  void initState() {
    super.initState();

    try {
      _auth.authStateChanges().listen((user) {
        if (user != null) {
          profileController.getSubscriptionStatus();

          if (profileController.userModel.value == null) {
            profileController.fetchUser();
          }

          currentUser = postsContoller.fetchCurrentUser(user.uid);
          userId = user.uid;
        } else {
          postsContoller.currentUser.value = null;
        }
      });

      auditoriumController.getBooksStream().listen((books) {
        if (mounted) {
          setState(() {
            filteredBooks = books;
          });
        }
      });

      auditoriumController.getCourses().listen((courses) {
        if (mounted) {
          setState(() {
            filteredCourses = courses;
          });
        }
      });
    } catch (e) {
      log('Error initializing Auditorium: $e');
      // Continue with app initialization even if there are errors
    }
  }

  void updateSearchQuery(String query) {
    setState(() {
      searchQuery = query;
    });
    // Update the filtered lists based on the search query.
    auditoriumController.getBooksStream().listen((books) {
      setState(() {
        filteredBooks = books
            .where(
                (book) => book.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    });

    auditoriumController.getCourses().listen((courses) {
      setState(() {
        filteredCourses = courses
            .where((course) =>
                course.title.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    });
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
                    "You have not purchased any Subscription for courses!!!",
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
                      side:
                          const BorderSide(color: AppColors.primaryButtonColor),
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 110.h, // Custom height for the toolbar
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Remove default back button
        flexibleSpace: Padding(
          padding: EdgeInsets.only(left: 10.w, right: 10.w, top: 40.h),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        // CircleAvatar(
                        //   radius: 19.w,
                        //   backgroundImage: CachedNetworkImageProvider(
                        //     postsContoller.currentUser.value!.userAvatar == ""
                        //         ? postsContoller.currentUser.value!.userAvatar
                        //         : "",
                        //   ),
                        // ),
                        SizedBox(
                          width: 10.w,
                          height: 10.h,
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 10.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Swappin Number',
                                style: TextStyle(
                                  color: AppColors.primaryButtonColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.sp,
                                ),
                              ),
                              SizedBox(width: 170.w),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const VideoPlayerScreen(
                                              autoPlay: true),
                                    ),
                                  );
                                },
                                child: Icon(
                                  Icons.play_circle_fill,
                                  color: AppColors.primaryButtonColor,
                                  size: 24.sp,
                                ),
                              ),

                              // Text(
                              //   postsContoller.currentUser.value!.name,
                              //   style: TextStyle(
                              //     color: Colors.black,
                              //     fontSize: 14.sp,
                              //     fontWeight: FontWeight.bold,
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                ],
              ),
              SizedBox(height: 10.h),
              SizedBox(
                height: 45.h,
                child: TextField(
                  onChanged: updateSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.w),
                      borderSide: BorderSide.none,
                    ),
                    hintStyle: TextStyle(
                      fontSize: 16.sp,
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Books',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp)),
              SizedBox(
                height: 310.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: filteredBooks.length,
                  itemBuilder: (context, index) {
                    Book book = filteredBooks[index];
                    return PopularSearchCard(
                      id: book.bookId,
                      image: book.image,
                      title: book.name,
                      author: book.author,
                      price: book.price,
                      description: book.description,
                      bookUrl: book.url,
                      userId: userId,
                    );
                  },
                ),
              ),
              SizedBox(height: 24.h),
              Text('Courses',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp)),
              const Text(
                  'How you can invest first time as a beginner in online Platform',
                  style: TextStyle(color: Colors.black54)),
              SizedBox(height: 24.h),
              SizedBox(
                width: 1.sw,
                height: 0.45.sh,
                child: ListView.builder(
                  itemCount: filteredCourses.length,
                  itemBuilder: (context, index) {
                    final course = filteredCourses[index];
                    return GestureDetector(
                      onTap: () {
                        if (postsContoller.currentUser.value!.isSubscribed &
                            postsContoller
                                .currentUser.value!.isSubscribedWithCourses) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CourseMaterialScreen(
                                courseId: course.id,
                              ),
                            ),
                          );
                          log(postsContoller.currentUser.value!.isSubscribed
                              .toString());
                        } else {
                          _showConfirmationDialog();
                          log("false");
                        }
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 10.0.w),
                        child: Container(
                          height: 0.42.sh,
                          width: 990.w,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.all(Radius.circular(20.r)),
                          ),
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.all(Radius.circular(20.r)),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: CachedNetworkImage(
                                    imageUrl: course.thumbnailURL,
                                    height: 0.34.sh,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      height: 0.34.sh,
                                      width: double.infinity,
                                      color: Colors.grey[200],
                                      child: Center(
                                        child: CupertinoActivityIndicator(
                                          color: AppColors.primaryButtonColor,
                                        ),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        CachedNetworkImage(
                                      imageUrl: _defaultImageUrl,
                                      height: 150.h,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(
                                        height: 150.h,
                                        width: double.infinity,
                                        color: Colors.grey[200],
                                        child: Center(
                                          child: CupertinoActivityIndicator(
                                            color: AppColors.primaryButtonColor,
                                          ),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Container(
                                        height: 150.h,
                                        width: double.infinity,
                                        color: Colors.grey[300],
                                        child: Icon(
                                          Icons.image_not_supported_outlined,
                                          color: Colors.grey[500],
                                          size: 50.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10.0.w, vertical: 10.0.h),
                                  child: Text(
                                    "Title: ${course.title}",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Popular Search Card
class PopularSearchCard extends StatelessWidget {
  final String id;
  final String title;
  final String author;
  final String price;
  final String image;
  final String description;
  final String bookUrl;
  final String userId;

  const PopularSearchCard(
      {super.key,
      required this.id,
      required this.image,
      required this.title,
      required this.author,
      required this.description,
      required this.bookUrl,
      required this.userId,
      required this.price});

  @override
  Widget build(BuildContext context) {
    Future<void> buyBook(String bookId) async {
      final userDoc =
          FirebaseFirestore.instance.collection('users').doc(userId);

      try {
        await userDoc.set({
          'booksPurchased': FieldValue.arrayUnion([bookId]),
        }, SetOptions(merge: true));

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book purchased successfully!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error purchasing book: $e')),
        );
      }
    }

    void showBottomSheetWithOptions(BuildContext context, String bookId) {
      showModalBottomSheet(
        context: context,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (BuildContext context) {
          return Container(
            padding: EdgeInsets.all(20.w),
            height: 0.3.sh,
            width: 0.5.sw,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What would you like to do?',
                  style:
                      TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20.h),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    AuditoriumController.addToCart(bookId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                    ),
                  ),
                  child: Text(
                    "Add to Cart",
                    style: TextStyle(fontSize: 14.sp, color: Colors.white),
                  ),
                ),
                SizedBox(height: 10.h),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    buyBook(bookId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                    ),
                  ),
                  child: Text(
                    "Buy Now",
                    style: TextStyle(fontSize: 14.sp, color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return Card(
      color: Colors.white,
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) {
                  return BookDetailScreen(
                    id: id,
                    title: title,
                    author: author,
                    price: price,
                    image: image,
                    description: description,
                    bookUrl: bookUrl,
                    userId: userId,
                  );
                },
              ));
            },
            child: SizedBox(
              width: 100.w,
              height: 140.h,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: CachedNetworkImage(
                  imageUrl: image,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 150.h,
                    width: double.infinity,
                    color: Colors.grey[200],
                    child: Center(
                      child: CupertinoActivityIndicator(
                        color: AppColors.primaryButtonColor,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => CachedNetworkImage(
                    imageUrl: _defaultImageUrl,
                    height: 150.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 150.h,
                      width: double.infinity,
                      color: Colors.grey[200],
                      child: Center(
                        child: CupertinoActivityIndicator(
                          color: AppColors.primaryButtonColor,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 150.h,
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.grey[500],
                        size: 50.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120.w,
                  height: 40.h,
                  child: ElevatedButton(
                    onPressed: () {
                      // showBottomSheetWithOptions(context, id);
                      Get.to(BookDetailScreen(
                        id: id,
                        title: title,
                        author: author,
                        price: price,
                        image: image,
                        description: description,
                        bookUrl: bookUrl,
                        userId: userId,
                      ));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.pieChartOrange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0.r),
                      ),
                    ),
                    child: Text(
                      "Continue",
                      style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
                    ),
                  ),
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                  child: SizedBox(
                    width: 100.w,
                    child: Text(
                      "Title: $title",
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0.w),
                  child: Text("Author: $author"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
