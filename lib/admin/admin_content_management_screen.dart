import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auditorium/model/book_model.dart';
import 'package:swappin_numbers/auditorium/model/course_model.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/constants/colors.dart'; // Assuming AppColors is here

class AdminContentManagementScreen extends StatefulWidget {
  const AdminContentManagementScreen({super.key});

  @override
  State<AdminContentManagementScreen> createState() =>
      _AdminContentManagementScreenState();
}

class _AdminContentManagementScreenState
    extends State<AdminContentManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  bool _isDeleting = false; // For delete operation loading state

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Stream<List<Book>> getBooksStream() {
    return _firestore.collection('books').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Book.fromDocument(doc)).toList());
  }

  Stream<List<CourseModel>> getCoursesStream() {
    return _firestore.collection('courses').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CourseModel.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> _deleteItem(String type, String id, String title) async {
    setState(() => _isDeleting = true);
    try {
      await _firestore.collection(type).doc(id).delete();
      final storageRef = _storage.ref('$type/$title');
      final ListResult result = await storageRef.listAll();
      for (var item in result.items) {
        await item.delete();
      }
      // Attempt to delete the directory itself if empty (Firebase Storage may not fully support empty directory deletion via API)
      try {
        await storageRef.delete();
      } catch (e) {
        print(
            'Note: Could not delete directory $type/$title, it might not be empty or another issue occurred: $e');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                '${type[0].toUpperCase()}${type.substring(1).toLowerCase()} deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting ${type.toLowerCase()}: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  void navigateToEditBook(Book book) {
    Get.toNamed('/admin/edit-book', arguments: book);
  }

  void navigateToEditCourse(CourseModel course) {
    Get.toNamed('/admin/edit-course', arguments: course);
  }

  Widget _buildListItem({
    required String imageUrl,
    required String title,
    required String priceText,
    required String? author,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
      ),
      elevation: 8,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: 120.w,
                height: 150.h,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 100.w,
                  height: 120.h,
                  color: Colors.grey[300],
                  child: Center(child: CustomLoadingIndicator(size: 25.w)),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 100.w,
                  height: 120.h,
                  color: Colors.grey[300],
                  child: Icon(Icons.broken_image,
                      color: Colors.grey[600], size: 40.w),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  //  SizedBox(height: 8.h),
                  author != null
                      ? Text(
                          '$author',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.black.withOpacity(0.7),
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      : SizedBox(),
                  SizedBox(height: 18.h),
                  Text(
                    priceText,
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: Colors.black.withOpacity(0.7),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      ElevatedButton.icon(
                        onPressed: onEdit,
                        icon:
                            Icon(Icons.edit, size: 16.sp, color: Colors.white),
                        label: Text('Edit',
                            style: TextStyle(
                                fontSize: 12.sp, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButtonColor,
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 8.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          minimumSize: Size(80.w, 30.h),
                        ),
                      ),
                      SizedBox(width: 20.w),
                      ElevatedButton.icon(
                        onPressed: onDelete,
                        icon: Icon(Icons.delete,
                            size: 16.sp, color: Colors.white),
                        label: Text('Delete',
                            style: TextStyle(
                                fontSize: 12.sp, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFDB5703),
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 8.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          minimumSize: Size(80.w, 30.h),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Content Management',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryButtonColor,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorWeight: 6.h,
          labelColor: AppColors.primaryButtonColor,
          unselectedLabelColor: Colors.grey[600],
          indicatorAnimation: TabIndicatorAnimation.elastic,
          labelStyle: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w500),
          unselectedLabelStyle: TextStyle(fontSize: 16.sp),
          tabs: const [
            Tab(text: 'Books'),
            Tab(text: 'Courses'),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              // Books Tab
              StreamBuilder<List<Book>>(
                stream: getBooksStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !_isDeleting) {
                    return Center(child: CustomLoadingIndicator(size: 25.w));
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final books = snapshot.data ?? [];
                  if (books.isEmpty) {
                    return const Center(
                        child: Text('No books found.',
                            style:
                                TextStyle(fontSize: 16, color: Colors.grey)));
                  }
                  return ListView.separated(
                    itemCount: books.length,
                    separatorBuilder: (context, index) => SizedBox(height: 2.h),
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: _buildListItem(
                          imageUrl: book.image,
                          title: book.name,
                          author: book.author,
                          priceText: book.price.startsWith('\$')
                              ? book.price
                              : '\$' + book.price,
                          onEdit: () => navigateToEditBook(book),
                          onDelete: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Book'),
                                content: Text(
                                  'Are you sure you want to delete "${book.name}"? This action cannot be undone.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _deleteItem(
                                          'books', book.bookId, book.name);
                                    },
                                    child: const Text('Delete',
                                        style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
              // Courses Tab
              StreamBuilder<List<CourseModel>>(
                stream: getCoursesStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !_isDeleting) {
                    return Center(child: CustomLoadingIndicator(size: 25.w));
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final courses = snapshot.data ?? [];
                  if (courses.isEmpty) {
                    return const Center(
                        child: Text('No courses found.',
                            style:
                                TextStyle(fontSize: 16, color: Colors.grey)));
                  }
                  return ListView.separated(
                    itemCount: courses.length,
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, indent: 16.w, endIndent: 16.w),
                    itemBuilder: (context, index) {
                      final course = courses[index];
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: _buildListItem(
                          imageUrl: course.thumbnailURL,
                          title: course.title,
                          priceText: 'N/A',
                          author: null,
                          onEdit: () => navigateToEditCourse(course),
                          onDelete: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Course'),
                                content: Text(
                                  'Are you sure you want to delete "${course.title}"? This action cannot be undone.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _deleteItem(
                                          'courses', course.id, course.title);
                                    },
                                    child: const Text('Delete',
                                        style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          if (_isDeleting)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: Center(
                  child:
                      CustomLoadingIndicator(size: 25.w, color: Colors.white)),
            ),
        ],
      ),
    );
  }
}
